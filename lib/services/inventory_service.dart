import 'package:cloud_firestore/cloud_firestore.dart';

import '../data/mock_pharmacy_data.dart';
import '../models/batch_model.dart';
import '../models/product_model.dart';

/// Firestore data access layer for `products` and `products/{id}/batches`.
class InventoryService {
  InventoryService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _productsRef =>
      _firestore.collection('products');

  CollectionReference<Map<String, dynamic>> _batchesRef(String productId) =>
      _productsRef.doc(productId).collection('batches');

  /// Streams all catalog products ordered by SKU.
  Stream<List<ProductModel>> watchProducts() {
    return _productsRef.orderBy('sku').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => ProductModel.fromMap(doc.data(), id: doc.id))
          .toList();
    });
  }

  /// Streams all batches for a single product ordered by earliest expiry first.
  Stream<List<BatchModel>> watchBatchesForProduct(String productId) {
    return _batchesRef(productId).orderBy('expiryDate').snapshots().map((
      snapshot,
    ) {
      return snapshot.docs
          .map(
            (doc) => BatchModel.fromMap({
              ...doc.data(),
              'productId': productId,
            }, id: doc.id),
          )
          .toList();
    });
  }

  /// Creates a new catalog product document.
  Future<void> addProduct(ProductModel product) async {
    await _productsRef.doc(product.id).set({
      'sku': product.sku,
      'name': product.name,
      'strength': product.strength,
      'dosageForm': product.dosageForm,
      'barcode': product.barcode,
      'sellingPrice': product.sellingPrice,
      'lowStockThreshold': product.lowStockThreshold,
      'totalUsableStock': product.totalUsableStock,
      'activeBatchCount': product.activeBatchCount,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Updates editable catalog fields for an existing product.
  Future<void> updateProduct(ProductModel product) async {
    await _productsRef.doc(product.id).update({
      'sku': product.sku,
      'name': product.name,
      'strength': product.strength,
      'dosageForm': product.dosageForm,
      'barcode': product.barcode,
      'sellingPrice': product.sellingPrice,
      'lowStockThreshold': product.lowStockThreshold,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Adds a new stock batch and atomically updates product stock aggregates.
  Future<void> receiveBatch({
    required String productId,
    required String batchNumber,
    required DateTime expiryDate,
    required int quantity,
    required double purchaseCost,
  }) async {
    final now = DateTime.now();
    final batchQuery = await _batchesRef(productId).get();
    final existingRefs = batchQuery.docs.map((d) => d.reference).toList();
    final productRef = _productsRef.doc(productId);
    final newBatchRef = _batchesRef(productId).doc();

    await _firestore.runTransaction((transaction) async {
      // Reads first
      final productSnap = await transaction.get(productRef);
      if (!productSnap.exists) {
        throw StateError('Product not found.');
      }

      var totalUsableStock = 0;
      var activeBatchCount = 0;
      for (final ref in existingRefs) {
        final snap = await transaction.get(ref);
        final data = snap.data();
        if (data == null) continue;
        final remaining = ((data['remainingQty'] as num?) ?? 0).toInt();
        final expiryRaw = data['expiryDate'];
        final expiry = expiryRaw is Timestamp
            ? expiryRaw.toDate()
            : DateTime.parse(expiryRaw.toString());
        if (remaining > 0 && expiry.isAfter(now)) {
          totalUsableStock += remaining;
          activeBatchCount += 1;
        }
      }

      // Include the newly received batch if it is strictly unexpired.
      if (quantity > 0 && expiryDate.isAfter(now)) {
        totalUsableStock += quantity;
        activeBatchCount += 1;
      }

      // Writes after all reads
      transaction.set(newBatchRef, {
        'productId': productId,
        'batchNumber': batchNumber.trim(),
        'expiryDate': Timestamp.fromDate(expiryDate),
        'initialQty': quantity,
        'remainingQty': quantity,
        'purchaseCost': purchaseCost,
        'receivedAt': FieldValue.serverTimestamp(),
      });

      transaction.update(productRef, {
        'totalUsableStock': totalUsableStock,
        'activeBatchCount': activeBatchCount,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  /// Owner-only convenience helper to seed sample Pakistani pharmacy data
  /// when Firestore is empty.
  Future<void> seedDemoData() async {
    final products = MockPharmacyData.initialProducts();
    final batches = MockPharmacyData.initialBatches();
    final writeBatch = _firestore.batch();

    for (final p in products) {
      writeBatch.set(_productsRef.doc(p.id), {
        'sku': p.sku,
        'name': p.name,
        'strength': p.strength,
        'dosageForm': p.dosageForm,
        'barcode': p.barcode,
        'sellingPrice': p.sellingPrice,
        'lowStockThreshold': p.lowStockThreshold,
        'totalUsableStock': p.totalUsableStock,
        'activeBatchCount': p.activeBatchCount,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    for (final b in batches) {
      writeBatch.set(_batchesRef(b.productId).doc(b.id), {
        'productId': b.productId,
        'batchNumber': b.batchNumber,
        'expiryDate': Timestamp.fromDate(b.expiryDate),
        'initialQty': b.initialQty,
        'remainingQty': b.remainingQty,
        'purchaseCost': b.purchaseCost,
        'receivedAt': Timestamp.fromDate(b.receivedAt),
      });
    }

    await writeBatch.commit();
  }
}
