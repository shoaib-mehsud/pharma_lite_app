import '../models/batch_model.dart';
import '../models/product_model.dart';
import '../models/sale_model.dart';
import '../models/user_model.dart';

/// Sample Pakistani pharmacy dataset for Lab 12/13 local UI & FEFO testing.
class MockPharmacyData {
  MockPharmacyData._();

  static const UserModel ownerUser = UserModel(
    uid: 'user-owner-01',
    name: 'Dr. Ahmed Tariq',
    email: 'owner@pharmalite.pk',
    role: 'OWNER',
    isActive: true,
  );

  static const UserModel staffUser = UserModel(
    uid: 'user-staff-01',
    name: 'Bilal Khan',
    email: 'staff@pharmalite.pk',
    role: 'STAFF',
    isActive: true,
  );

  static List<UserModel> initialUsers() => [
    ownerUser,
    staffUser,
    const UserModel(
      uid: 'user-staff-02',
      name: 'Sana Mirza',
      email: 'sana@pharmalite.pk',
      role: 'STAFF',
      isActive: true,
    ),
  ];

  static List<ProductModel> initialProducts() => [
    ProductModel(
      id: 'prod-panadol',
      sku: 'MED-001',
      name: 'Panadol',
      strength: '500mg',
      dosageForm: 'Tablet',
      barcode: '8961001234567',
      sellingPrice: 200,
      lowStockThreshold: 25,
      totalUsableStock: 150,
      activeBatchCount: 2,
    ),
    ProductModel(
      id: 'prod-augmentin',
      sku: 'MED-002',
      name: 'Augmentin',
      strength: '625mg',
      dosageForm: 'Tablet',
      barcode: '8961001234574',
      sellingPrice: 680,
      lowStockThreshold: 15,
      totalUsableStock: 8,
      activeBatchCount: 1,
    ),
    ProductModel(
      id: 'prod-brufen',
      sku: 'MED-003',
      name: 'Brufen',
      strength: '400mg',
      dosageForm: 'Tablet',
      barcode: '8961001234581',
      sellingPrice: 140,
      lowStockThreshold: 20,
      totalUsableStock: 35,
      activeBatchCount: 1,
    ),
    ProductModel(
      id: 'prod-flagyl',
      sku: 'MED-004',
      name: 'Flagyl',
      strength: '400mg',
      dosageForm: 'Tablet',
      barcode: '8961001234598',
      sellingPrice: 110,
      lowStockThreshold: 20,
      totalUsableStock: 42,
      activeBatchCount: 1,
    ),
    ProductModel(
      id: 'prod-risek',
      sku: 'MED-005',
      name: 'Risek',
      strength: '40mg',
      dosageForm: 'Capsule',
      barcode: '8961001234604',
      sellingPrice: 390,
      lowStockThreshold: 15,
      totalUsableStock: 48,
      activeBatchCount: 1,
    ),
    ProductModel(
      id: 'prod-calpol',
      sku: 'MED-006',
      name: 'Calpol',
      strength: '120mg/5ml',
      dosageForm: 'Syrup',
      barcode: '8961001234611',
      sellingPrice: 175,
      lowStockThreshold: 12,
      totalUsableStock: 24,
      activeBatchCount: 1,
    ),
    ProductModel(
      id: 'prod-disprin',
      sku: 'MED-007',
      name: 'Disprin',
      strength: '300mg',
      dosageForm: 'Tablet',
      barcode: '8961001234628',
      sellingPrice: 60,
      lowStockThreshold: 30,
      totalUsableStock: 90,
      activeBatchCount: 1,
    ),
  ];

  static List<BatchModel> initialBatches({DateTime? referenceNow}) {
    final now = referenceNow ?? DateTime.now();
    return [
      // Panadol 500mg — FEFO worked example batches
      BatchModel(
        id: 'batch-pnd-101',
        productId: 'prod-panadol',
        batchNumber: 'PND-101',
        expiryDate: DateTime(2027, 1, 28),
        initialQty: 50,
        remainingQty: 50,
        purchaseCost: 150,
        receivedAt: now.subtract(const Duration(days: 45)),
      ),
      BatchModel(
        id: 'batch-pnd-205',
        productId: 'prod-panadol',
        batchNumber: 'PND-205',
        expiryDate: DateTime(2027, 6, 30),
        initialQty: 100,
        remainingQty: 100,
        purchaseCost: 160,
        receivedAt: now.subtract(const Duration(days: 12)),
      ),
      // Augmentin 625mg — Low Stock (8 units)
      BatchModel(
        id: 'batch-aug-01',
        productId: 'prod-augmentin',
        batchNumber: 'AUG-884',
        expiryDate: now.add(const Duration(days: 220)),
        initialQty: 20,
        remainingQty: 8,
        purchaseCost: 540,
        receivedAt: now.subtract(const Duration(days: 30)),
      ),
      // Brufen 400mg — Near Expiry (18 days remaining)
      BatchModel(
        id: 'batch-bru-01',
        productId: 'prod-brufen',
        batchNumber: 'BRF-312',
        expiryDate: now.add(const Duration(days: 18)),
        initialQty: 60,
        remainingQty: 35,
        purchaseCost: 105,
        receivedAt: now.subtract(const Duration(days: 160)),
      ),
      // Flagyl 400mg — 1 Expired batch + 1 active batch
      BatchModel(
        id: 'batch-flg-exp',
        productId: 'prod-flagyl',
        batchNumber: 'FLG-090',
        expiryDate: now.subtract(const Duration(days: 14)),
        initialQty: 30,
        remainingQty: 12,
        purchaseCost: 82,
        receivedAt: now.subtract(const Duration(days: 380)),
      ),
      BatchModel(
        id: 'batch-flg-act',
        productId: 'prod-flagyl',
        batchNumber: 'FLG-410',
        expiryDate: now.add(const Duration(days: 290)),
        initialQty: 50,
        remainingQty: 42,
        purchaseCost: 85,
        receivedAt: now.subtract(const Duration(days: 20)),
      ),
      // Risek 40mg Capsule
      BatchModel(
        id: 'batch-rsk-01',
        productId: 'prod-risek',
        batchNumber: 'RSK-518',
        expiryDate: now.add(const Duration(days: 340)),
        initialQty: 60,
        remainingQty: 48,
        purchaseCost: 310,
        receivedAt: now.subtract(const Duration(days: 15)),
      ),
      // Calpol 120mg Syrup
      BatchModel(
        id: 'batch-cpl-01',
        productId: 'prod-calpol',
        batchNumber: 'CPL-209',
        expiryDate: now.add(const Duration(days: 195)),
        initialQty: 30,
        remainingQty: 24,
        purchaseCost: 135,
        receivedAt: now.subtract(const Duration(days: 25)),
      ),
      // Disprin 300mg Tablet
      BatchModel(
        id: 'batch-dsp-01',
        productId: 'prod-disprin',
        batchNumber: 'DSP-771',
        expiryDate: now.add(const Duration(days: 400)),
        initialQty: 120,
        remainingQty: 90,
        purchaseCost: 42,
        receivedAt: now.subtract(const Duration(days: 18)),
      ),
    ];
  }

  static List<SaleModel> initialSales({DateTime? referenceNow}) {
    final now = referenceNow ?? DateTime.now();
    return [
      SaleModel(
        id: 'sale-1004',
        invoiceNumber: 'INV-2026-1004',
        cashierUid: staffUser.uid,
        cashierName: staffUser.name,
        subtotal: 1540,
        discountType: 'FIXED',
        discountValue: 40,
        discountAmount: 40,
        netTotal: 1500,
        totalCogs: 1185,
        grossProfit: 315,
        createdAt: now.subtract(const Duration(hours: 1, minutes: 20)),
        items: const [
          SaleItem(
            productId: 'prod-augmentin',
            productName: 'Augmentin 625mg',
            quantity: 2,
            unitSellingPrice: 680,
            lineTotal: 1360,
            lineCogs: 1080,
            batchesConsumed: [
              BatchConsumption(
                batchId: 'batch-aug-01',
                batchNumber: 'AUG-884',
                qtyDeducted: 2,
                purchaseCost: 540,
              ),
            ],
          ),
          SaleItem(
            productId: 'prod-disprin',
            productName: 'Disprin 300mg',
            quantity: 3,
            unitSellingPrice: 60,
            lineTotal: 180,
            lineCogs: 105,
            batchesConsumed: [
              BatchConsumption(
                batchId: 'batch-dsp-01',
                batchNumber: 'DSP-771',
                qtyDeducted: 3,
                purchaseCost: 35,
              ),
            ],
          ),
        ],
      ),
      SaleModel(
        id: 'sale-1003',
        invoiceNumber: 'INV-2026-1003',
        cashierUid: ownerUser.uid,
        cashierName: ownerUser.name,
        subtotal: 1180,
        discountType: 'PERCENT',
        discountValue: 5,
        discountAmount: 59,
        netTotal: 1121,
        totalCogs: 920,
        grossProfit: 201,
        createdAt: now.subtract(const Duration(hours: 3, minutes: 45)),
        items: const [
          SaleItem(
            productId: 'prod-risek',
            productName: 'Risek 40mg',
            quantity: 2,
            unitSellingPrice: 390,
            lineTotal: 780,
            lineCogs: 620,
            batchesConsumed: [
              BatchConsumption(
                batchId: 'batch-rsk-01',
                batchNumber: 'RSK-518',
                qtyDeducted: 2,
                purchaseCost: 310,
              ),
            ],
          ),
          SaleItem(
            productId: 'prod-panadol',
            productName: 'Panadol 500mg',
            quantity: 2,
            unitSellingPrice: 200,
            lineTotal: 400,
            lineCogs: 300,
            batchesConsumed: [
              BatchConsumption(
                batchId: 'batch-pnd-101',
                batchNumber: 'PND-101',
                qtyDeducted: 2,
                purchaseCost: 150,
              ),
            ],
          ),
        ],
      ),
      SaleModel(
        id: 'sale-1002',
        invoiceNumber: 'INV-2026-1002',
        cashierUid: staffUser.uid,
        cashierName: staffUser.name,
        subtotal: 525,
        discountType: 'FIXED',
        discountValue: 0,
        discountAmount: 0,
        netTotal: 525,
        totalCogs: 405,
        grossProfit: 120,
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        items: const [
          SaleItem(
            productId: 'prod-calpol',
            productName: 'Calpol 120mg/5ml',
            quantity: 3,
            unitSellingPrice: 175,
            lineTotal: 525,
            lineCogs: 405,
            batchesConsumed: [
              BatchConsumption(
                batchId: 'batch-cpl-01',
                batchNumber: 'CPL-209',
                qtyDeducted: 3,
                purchaseCost: 135,
              ),
            ],
          ),
        ],
      ),
      SaleModel(
        id: 'sale-1001',
        invoiceNumber: 'INV-2026-1001',
        cashierUid: ownerUser.uid,
        cashierName: ownerUser.name,
        subtotal: 650,
        discountType: 'FIXED',
        discountValue: 20,
        discountAmount: 20,
        netTotal: 630,
        totalCogs: 480,
        grossProfit: 150,
        createdAt: now.subtract(const Duration(days: 2, hours: 4)),
        items: const [
          SaleItem(
            productId: 'prod-brufen',
            productName: 'Brufen 400mg',
            quantity: 3,
            unitSellingPrice: 140,
            lineTotal: 420,
            lineCogs: 315,
            batchesConsumed: [
              BatchConsumption(
                batchId: 'batch-bru-01',
                batchNumber: 'BRF-312',
                qtyDeducted: 3,
                purchaseCost: 105,
              ),
            ],
          ),
          SaleItem(
            productId: 'prod-flagyl',
            productName: 'Flagyl 400mg',
            quantity: 2,
            unitSellingPrice: 110,
            lineTotal: 220,
            lineCogs: 165,
            batchesConsumed: [
              BatchConsumption(
                batchId: 'batch-flg-act',
                batchNumber: 'FLG-410',
                qtyDeducted: 2,
                purchaseCost: 82.5,
              ),
            ],
          ),
        ],
      ),
    ];
  }
}
