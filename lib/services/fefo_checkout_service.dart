import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/cart_item_model.dart';
import '../models/sale_model.dart';
import '../models/user_model.dart';

/// Thrown when a product lacks sufficient unexpired stock during checkout.
class InsufficientStockException implements Exception {
  const InsufficientStockException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Atomic FEFO checkout service executing strictly inside Firestore transactions.
class FefoCheckoutService {
  FefoCheckoutService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Deducts earliest-expiring non-expired batches atomically and writes an
  /// immutable `sales/{saleId}` record with frozen FEFO COGS audit trail.
  Future<SaleModel> checkout({
    required List<CartItemModel> cartItems,
    required String discountType,
    required double discountValue,
    required UserModel cashier,
  }) async {
    if (cartItems.isEmpty) {
      throw StateError('Cannot checkout an empty cart.');
    }

    final now = DateTime.now();

    // 1. Pre-query candidate batch references outside the transaction.
    final batchRefsByProduct =
        <String, List<DocumentReference<Map<String, dynamic>>>>{};
    for (final item in cartItems) {
      final snap = await _firestore
          .collection('products')
          .doc(item.product.id)
          .collection('batches')
          .get();
      batchRefsByProduct[item.product.id] = snap.docs
          .map((d) => d.reference)
          .toList();
    }

    final saleRef = _firestore.collection('sales').doc();
    final invoiceNumber =
        'INV-${now.year}-${(now.millisecondsSinceEpoch % 10000).toString().padLeft(4, '0')}';

    // 2. Run atomic transaction (all reads before any writes).
    return _firestore.runTransaction<SaleModel>((transaction) async {
      final productRefs = <String, DocumentReference<Map<String, dynamic>>>{};
      final productSnaps = <String, DocumentSnapshot<Map<String, dynamic>>>{};
      final batchSnapsByProduct =
          <String, List<DocumentSnapshot<Map<String, dynamic>>>>{};

      for (final item in cartItems) {
        final pid = item.product.id;
        final pRef = _firestore.collection('products').doc(pid);
        productRefs[pid] = pRef;
        productSnaps[pid] = await transaction.get(pRef);

        final snaps = <DocumentSnapshot<Map<String, dynamic>>>[];
        for (final bRef in batchRefsByProduct[pid] ?? const []) {
          snaps.add(await transaction.get(bRef));
        }
        batchSnapsByProduct[pid] = snaps;
      }

      final batchUpdates = <DocumentReference<Map<String, dynamic>>, int>{};
      final productAggregates = <String, ({int stock, int activeCount})>{};
      final saleItems = <SaleItem>[];
      var subtotal = 0.0;
      var totalCogs = 0.0;

      for (final item in cartItems) {
        final pid = item.product.id;
        final pData = productSnaps[pid]?.data();
        if (pData == null) {
          throw InsufficientStockException(
            '${item.product.displayTitle} no longer exists.',
          );
        }

        final unitSellingPrice =
            ((pData['sellingPrice'] as num?) ?? item.product.sellingPrice)
                .toDouble();
        final lineTotal = unitSellingPrice * item.quantity;
        subtotal += lineTotal;

        // Filter non-expired batches with remainingQty > 0, sorted earliest expiry first.
        final activeBatches = <_BatchSnapshotEntry>[];
        for (final bSnap in batchSnapsByProduct[pid] ?? const []) {
          final bData = bSnap.data();
          if (bData == null) continue;
          final remaining = ((bData['remainingQty'] as num?) ?? 0).toInt();
          final expiryRaw = bData['expiryDate'];
          final expiry = expiryRaw is Timestamp
              ? expiryRaw.toDate()
              : DateTime.parse(expiryRaw.toString());
          if (remaining > 0 && expiry.isAfter(now)) {
            activeBatches.add(
              _BatchSnapshotEntry(
                ref: bSnap.reference,
                batchId: bSnap.id,
                batchNumber: (bData['batchNumber'] as String?) ?? '',
                expiryDate: expiry,
                remainingQty: remaining,
                purchaseCost: ((bData['purchaseCost'] as num?) ?? 0).toDouble(),
              ),
            );
          }
        }
        activeBatches.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));

        var remainingToFulfill = item.quantity;
        var lineCogs = 0.0;
        final consumed = <BatchConsumption>[];
        var newTotalUsableStock = 0;
        var newActiveBatchCount = 0;

        for (final batch in activeBatches) {
          var afterQty = batch.remainingQty;
          if (remainingToFulfill > 0) {
            final take = remainingToFulfill < batch.remainingQty
                ? remainingToFulfill
                : batch.remainingQty;
            if (take > 0) {
              afterQty -= take;
              batchUpdates[batch.ref] = afterQty;
              consumed.add(
                BatchConsumption(
                  batchId: batch.batchId,
                  batchNumber: batch.batchNumber,
                  qtyDeducted: take,
                  purchaseCost: batch.purchaseCost,
                ),
              );
              lineCogs += take * batch.purchaseCost;
              remainingToFulfill -= take;
            }
          }
          if (afterQty > 0) {
            newTotalUsableStock += afterQty;
            newActiveBatchCount += 1;
          }
        }

        if (remainingToFulfill > 0) {
          throw InsufficientStockException(
            'Insufficient non-expired stock for ${item.product.displayTitle}.',
          );
        }

        productAggregates[pid] = (
          stock: newTotalUsableStock,
          activeCount: newActiveBatchCount,
        );
        totalCogs += lineCogs;
        saleItems.add(
          SaleItem(
            productId: pid,
            productName: item.product.displayTitle,
            quantity: item.quantity,
            unitSellingPrice: unitSellingPrice,
            lineTotal: lineTotal,
            lineCogs: lineCogs,
            batchesConsumed: consumed,
          ),
        );
      }

      // Compute & clamp bill-level discount.
      final rawDiscount = discountValue <= 0
          ? 0.0
          : (discountType == 'PERCENT'
                ? subtotal * (discountValue / 100.0)
                : discountValue);
      final discountAmount = rawDiscount.clamp(0.0, subtotal);
      final netTotal = (subtotal - discountAmount).clamp(0.0, double.infinity);
      final grossProfit = netTotal - totalCogs;

      // 3. Writes (strictly matching Staff permissions in `firestore.rules`).
      for (final entry in batchUpdates.entries) {
        transaction.update(entry.key, {'remainingQty': entry.value});
      }

      for (final entry in productAggregates.entries) {
        transaction.update(productRefs[entry.key]!, {
          'totalUsableStock': entry.value.stock,
          'activeBatchCount': entry.value.activeCount,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }

      transaction.set(saleRef, {
        'invoiceNumber': invoiceNumber,
        'cashierUid': cashier.uid,
        'cashierName': cashier.name,
        'subtotal': subtotal,
        'discountType': discountType,
        'discountValue': discountValue,
        'discountAmount': discountAmount,
        'netTotal': netTotal,
        'totalAmount': netTotal,
        'totalCogs': totalCogs,
        'grossProfit': grossProfit,
        'createdAt': FieldValue.serverTimestamp(),
        'items': saleItems.map((i) => i.toMap()).toList(),
      });

      return SaleModel(
        id: saleRef.id,
        invoiceNumber: invoiceNumber,
        cashierUid: cashier.uid,
        cashierName: cashier.name,
        subtotal: subtotal,
        discountType: discountType,
        discountValue: discountValue,
        discountAmount: discountAmount,
        netTotal: netTotal,
        totalCogs: totalCogs,
        grossProfit: grossProfit,
        createdAt: now,
        items: saleItems,
      );
    });
  }
}

class _BatchSnapshotEntry {
  const _BatchSnapshotEntry({
    required this.ref,
    required this.batchId,
    required this.batchNumber,
    required this.expiryDate,
    required this.remainingQty,
    required this.purchaseCost,
  });

  final DocumentReference<Map<String, dynamic>> ref;
  final String batchId;
  final String batchNumber;
  final DateTime expiryDate;
  final int remainingQty;
  final double purchaseCost;
}
