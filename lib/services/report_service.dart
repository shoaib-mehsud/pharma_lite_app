import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/sale_model.dart';

/// Read-only Firestore stream service for immutable sales history & reports.
class ReportService {
  ReportService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Streams completed sales ordered newest-first.
  Stream<List<SaleModel>> watchSales() {
    return _firestore
        .collection('sales')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => SaleModel.fromMap(doc.data(), id: doc.id))
              .toList();
        });
  }
}
