# PharmaLite — Technical Stack & Architecture

> **Architecture:** 100% Serverless Flutter + Firebase Spark Free Tier (`firebase_auth` + `cloud_firestore`). No custom backend or Cloud Functions.

---

## 1. Installed Packages (`pubspec.yaml`)

| Package | Version | Purpose |
| :--- | :--- | :--- |
| `firebase_core` | `^5.2.0` | Firebase initialization (`DefaultFirebaseOptions.currentPlatform`) |
| `firebase_auth` | `^7.2.0` | Email/password authentication & secondary app Staff creation |
| `cloud_firestore` | `^7.3.0` | NoSQL database, real-time streams, and atomic `runTransaction()` |
| `provider` | `^6.1.6` | State management (`ChangeNotifier` providers) |
| `google_fonts` | `^8.2.1` | Poppins typography matching `DESIGN.md` |
| `mobile_scanner` | `^7.5.1` | Camera barcode scanning (New Sale & Receive Stock) |
| `pdf` | `^3.13.1` | Thermal/A4 digital receipt PDF generation |
| `printing` | `^5.15.1` | Print preview & native print dialog |
| `share_plus` | `^13.3.1` | Share PDF receipts via WhatsApp or system share sheet |
| `path_provider` | `^2.1.6` | Temporary file storage for generated PDF receipts |
| `intl` | `^0.20.3` | Currency (`Rs.`) and date/expiry formatting |

---

## 2. Cloud Firestore Schema

### `users/{uid}`
```json
{
  "uid": "string",
  "name": "string",
  "email": "string",
  "role": "OWNER | STAFF",
  "isActive": true,
  "createdAt": "Timestamp"
}
```

### `products/{productId}`
```json
{
  "name": "Panadol 500mg",
  "genericName": "Paracetamol",
  "category": "Tablets",
  "barcode": "8964000123456",
  "sellingPrice": 200.0,
  "lowStockThreshold": 20,
  "totalUsableStock": 140,
  "activeBatchCount": 2,
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp"
}
```

### `products/{productId}/batches/{batchId}`
```json
{
  "batchNumber": "BN-2026-01",
  "expiryDate": "Timestamp",
  "initialQty": 50,
  "remainingQty": 50,
  "purchaseCost": 150.0,
  "receivedAt": "Timestamp"
}
```

### `sales/{saleId}` (Immutable)
```json
{
  "invoiceNumber": "INV-20261214-0001",
  "cashierUid": "string",
  "cashierName": "string",
  "subtotal": 12000.0,
  "discountType": "PERCENT | FIXED",
  "discountValue": 5.0,
  "discountAmount": 600.0,
  "totalAmount": 11400.0,
  "totalCogs": 9100.0,
  "grossProfit": 2300.0,
  "createdAt": "Timestamp",
  "items": [
    {
      "productId": "string",
      "productName": "Panadol 500mg",
      "quantity": 60,
      "unitSellingPrice": 200.0,
      "lineTotal": 12000.0,
      "lineCogs": 9100.0,
      "batchesConsumed": [
        {
          "batchId": "batchA_id",
          "batchNumber": "BN-2026-01",
          "qtyDeducted": 50,
          "purchaseCost": 150.0
        },
        {
          "batchId": "batchB_id",
          "batchNumber": "BN-2026-02",
          "qtyDeducted": 10,
          "purchaseCost": 160.0
        }
      ]
    }
  ]
}
```

---

## 3. Secondary `FirebaseApp` Pattern (In-App Staff Creation)

Because `FirebaseAuth.instance.createUserWithEmailAndPassword()` signs in the newly created user on the primary instance, the Owner creates Staff accounts using a secondary `FirebaseApp`:

```dart
final secondaryApp = await Firebase.initializeApp(
  name: 'StaffCreator',
  options: DefaultFirebaseOptions.currentPlatform,
);
try {
  final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
  final cred = await secondaryAuth.createUserWithEmailAndPassword(
    email: email,
    password: password,
  );
  // Primary Owner session writes users/{cred.user!.uid} with role: 'STAFF'
  await FirebaseFirestore.instance.collection('users').doc(cred.user!.uid).set({
    'uid': cred.user!.uid,
    'name': name,
    'email': email,
    'role': 'STAFF',
    'isActive': true,
    'createdAt': FieldValue.serverTimestamp(),
  });
  await secondaryAuth.signOut();
} finally {
  await secondaryApp.delete();
}
```

---

## 4. `FefoCheckoutService` Atomic `runTransaction()` Algorithm

1. **Validate Cart & Discount:** Ensure cart is non-empty and `0 <= discountAmount <= subtotal`.
2. **Pre-Query Active Batches:** For each cart item, query `products/{productId}/batches` where `remainingQty > 0` and `expiryDate > now`, ordered by `expiryDate` ascending.
3. **Run Firestore Transaction (`runTransaction`):**
   - **Reads first:** Read each `products/{productId}` document and every candidate `batch` document via `transaction.get(...)`.
   - **Filter & Allocate:** Re-verify `remainingQty > 0` and `expiryDate.toDate().isAfter(now)` inside the transaction. Allocate `qtyNeeded` across batches in ascending `expiryDate` order. If total available `< qtyNeeded`, throw an `InsufficientStockException` to abort the transaction cleanly.
   - **Compute Financials:** Sum `lineCogs` from each `qtyDeducted * batch.purchaseCost`, compute `totalCogs`, `totalAmount = subtotal - discountAmount`, and `grossProfit = totalAmount - totalCogs`.
   - **Writes:**
     - `transaction.update` each consumed batch's `remainingQty`.
     - `transaction.update` each product's `totalUsableStock`, `activeBatchCount`, and `updatedAt`.
     - `transaction.set` the new immutable `sales/{saleId}` document with `batchesConsumed[]` frozen.
4. **Return:** The created `SaleModel` for immediate display on the Digital Receipt screen.

---

## 5. Project Folder Structure (`lib/`)

```text
lib/
├── core/
│   ├── theme/          # app_colors.dart, app_theme.dart
│   └── utils/          # formatters, validators, receipt_pdf_generator
├── models/             # user_model.dart, product_model.dart, batch_model.dart, sale_model.dart
├── services/           # auth_service.dart, inventory_service.dart, fefo_checkout_service.dart, report_service.dart
├── providers/          # auth_provider.dart, inventory_provider.dart, cart_provider.dart, report_provider.dart
├── widgets/            # shared cards, badges, barcode_scanner_sheet.dart
├── screens/
│   ├── auth/           # splash_screen.dart, login_screen.dart, owner_signup_screen.dart, staff_management_screen.dart
│   ├── dashboard/      # dashboard_screen.dart
│   ├── inventory/      # inventory_screen.dart, product_detail_screen.dart, add_edit_product_screen.dart, receive_stock_screen.dart
│   ├── billing/        # new_sale_screen.dart, receipt_screen.dart
│   └── reports/        # reports_screen.dart, stock_alerts_screen.dart
├── firebase_options.dart
└── main.dart
```

---

## 6. Firestore Security Rules

See [`firestore.rules`](../firestore.rules) at the project root:
- `users/{userId}`: Self or Owner can read; Owner can create/update/delete; new users may self-create only with `role == 'OWNER'` and `isActive == true`.
- `products/{productId}`: Active users can read; Owner can create/delete/full-update; active Staff/Owner checkout transactions can update only `['totalUsableStock', 'activeBatchCount', 'updatedAt']`.
- `products/{productId}/batches/{batchId}`: Active users can read; Owner can create/delete/full-update; active checkout transactions can update only `['remainingQty']`.
- `sales/{saleId}`: Active users can read and create; `update` and `delete` are denied (`if false`) so sales history is immutable.
