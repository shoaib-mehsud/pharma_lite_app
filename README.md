# PharmaLite POS & Inventory Management App

**PharmaLite POS** is a serverless, role-based **Flutter + Firebase (Spark Free Tier)** point-of-sale and pharmacy inventory app featuring atomic **FEFO (First-Expired, First-Out)** batch stock deduction, barcode scanning, real-time expiry/low-stock alerts, profit & COGS analytics, and shareable PDF thermal receipts.

> **Security Notice:** No real Firebase API keys, `google-services.json`, `firebase_options.dart`, `.firebaserc`, `firebase.json`, or signing keystores are committed to this repository. Use the included `*.example.*` templates or run `flutterfire configure` locally.

---

## Key Features

- **12-Screen Cohesive Material 3 UI:** Deep Emerald & Slate design system (`Plus Jakarta Sans` + `Inter`, tabular figures for prices/stock/invoices, dosage-form avatars, floating toasts).
- **Authentication & RBAC (`OWNER` vs. `STAFF`):**
  - Owner registration & login (`firebase_auth` + `users/{uid}`).
  - In-app **Staff Management** using a secondary `FirebaseApp` (`StaffCreator`) so Owners create Staff accounts without losing their own session.
  - Server-side access control enforced in [`firestore.rules`](firestore.rules).
- **Batch-Aware Inventory & Search:**
  - Separates catalog products (`products/{productId}`) from physical stock batches (`products/{productId}/batches/{batchId}`).
  - Searchable Medicine Picker & camera barcode scanning (`mobile_scanner`) across Inventory, New Sale, Add Medicine, and Receive Stock.
- **Atomic FEFO Checkout (`FefoCheckoutService`):**
  - Executes entirely inside `FirebaseFirestore.instance.runTransaction()`.
  - Excludes expired batches (`expiryDate <= now`), deducts earliest-expiring stock first, and writes an immutable `sales/{saleId}` invoice with a frozen COGS & batch-consumption trail.
- **Digital Receipts & Reports:**
  - Thermal/A4 PDF generation, print preview, and WhatsApp/system sharing (`pdf`, `printing`, `share_plus`).
  - Sales History with date-range filters (`Today`, `7 Days`, `30 Days`, `All Time`) and Stock Alerts (`Low Stock`, `Near Expiry ≤ 30 days`, `Expired`).
- **Offline Local Demo Mode:**
  - Safely falls back to local mock pharmacy data (`MockPharmacyData`) if Firebase isn't configured yet.

### Role-Based Access Control (RBAC)

| Capability | `OWNER` | `STAFF` |
| :--- | :---: | :---: |
| Sign in, New Sale POS, barcode scan & PDF receipts | Yes | Yes |
| View inventory catalog & expiry/low-stock alerts | Yes | Yes |
| View `purchaseCost`, `totalCogs`, and `grossProfit` | Yes | Hidden |
| Add/Edit medicines & receive stock batches | Yes | Blocked |
| Create/toggle Staff accounts | Yes | Blocked |
| Edit/delete completed sales | Immutable | Immutable |

---

## Architecture & Project Structure

**3-Tier Layered Architecture** (Presentation → State/`ChangeNotifier` Provider → Service/Data → Firebase):

```text
lib/
├── main.dart                          # Firebase init (with offline fallback) & MultiProvider
├── firebase_options.example.dart      # Safe placeholder template (copy or run flutterfire)
├── core/
│   ├── theme/                         # app_tokens.dart, app_theme.dart, app_colors.dart
│   ├── utils/                         # currency_formatter.dart, formatters.dart, pdf_receipt_service.dart
│   └── widgets/                       # PharmaBrandLogo, PharmaCard, PharmaTextField, etc.
├── data/mock_pharmacy_data.dart       # Sample dataset for offline demo & seed helper
├── models/                            # UserModel, ProductModel, BatchModel, CartItemModel, SaleModel
├── providers/                         # AuthProvider, InventoryProvider, CartProvider, ReportsProvider
├── services/                          # AuthService, InventoryService, FefoCheckoutService, ReportService
├── screens/                           # auth/, dashboard/, inventory/, billing/, reports/, main_shell_screen.dart
└── widgets/                           # BarcodeScannerSheet, MedicineCard, EmptyStateView, etc.
firestore.rules                        # Server-side RBAC & immutable sales rules
test/widget_test.dart                  # Form validation & FEFO split unit/widget tests
```

---

## Prerequisites

Install these tools before setting up the project:

1. **Git** — [git-scm.com](https://git-scm.com/downloads)
2. **Flutter SDK** (`^3.12.2` Dart constraint; see [`pubspec.yaml`](pubspec.yaml)) — [docs.flutter.dev](https://docs.flutter.dev/get-started/install)
3. **Android Studio + Android SDK** (for Android emulator or building APKs) and/or **Google Chrome** (for Flutter Web)
4. *(Only needed for Path B — Live Firebase):* **Node.js (LTS)**, **Firebase CLI** (`npm install -g firebase-tools`), and **FlutterFire CLI** (`dart pub global activate flutterfire_cli`)

Verify your environment:
```bash
flutter doctor
```

---

## A-to-Z Setup Guide (For Anyone Cloning This Repo)

### Step 1 — Clone the Repository & Install Packages
```bash
git clone https://github.com/shoaib-mehsud/pharma_lite_app.git
cd pharma_lite__app
flutter pub get
```

Now choose **Path A** (instant offline testing, no Firebase account needed) or **Path B** (full live Firebase backend).

---

### Path A — Quick Offline Local Demo Mode (Fastest, 1 Minute)

1. Copy the placeholder Firebase options file so Dart compiles cleanly:
   - **macOS / Linux:**
     ```bash
     cp lib/firebase_options.example.dart lib/firebase_options.dart
     ```
   - **Windows (PowerShell):**
     ```powershell
     Copy-Item lib\firebase_options.example.dart lib\firebase_options.dart
     ```
2. Run the app:
   ```bash
   flutter run
   ```
   *(Because the placeholder config won't connect to Firebase, `lib/main.dart` automatically falls back to local mock mode. Android Gradle also skips the `google-services` plugin automatically when `android/app/google-services.json` is absent.)*
3. On the Login screen, tap **Demo Owner** or **Demo Staff** under `QUICK DEMO FILL` and tap **Sign In**.

---

### Path B — Full Live Firebase Backend (Spark Free Tier)

#### 1. Create a Firebase Project
1. Go to [console.firebase.google.com](https://console.firebase.google.com/) and click **Add project**.
2. Name it (e.g., `my-pharmalite-pos`) and finish creation on the free **Spark** plan.

#### 2. Enable Authentication (Email/Password)
1. In Firebase Console, open **Build → Authentication → Get started**.
2. Under **Sign-in method**, enable **Email/Password** and click **Save**.

#### 3. Create Cloud Firestore Database
1. Open **Build → Firestore Database → Create database**.
2. Choose a nearby region and start in **production mode** (you will deploy `firestore.rules` in step 5).

#### 4. Connect Your Flutter App with FlutterFire CLI
1. Install the CLIs (once per machine):
   ```bash
   npm install -g firebase-tools
   dart pub global activate flutterfire_cli
   ```
2. Sign in to Firebase:
   ```bash
   firebase login
   ```
3. Run `flutterfire configure` from the project root and select your project + platforms (**android** and **web**):
   ```bash
   flutterfire configure
   ```
   This automatically generates your private (gitignored) files:
   - `lib/firebase_options.dart`
   - `android/app/google-services.json`
   - `firebase.json`
   *(Make sure your Android app package name in Firebase matches `applicationId = "com.example.pharma_lite__app"` in `android/app/build.gradle.kts`, or update both to match.)*

#### 5. Deploy Firestore Security Rules
1. Copy the Firebase alias template and replace `<YOUR_FIREBASE_PROJECT_ID>` with your actual project ID:
   ```bash
   cp .firebaserc.example .firebaserc
   ```
   *(On Windows PowerShell: `Copy-Item .firebaserc.example .firebaserc`)*
2. Deploy [`firestore.rules`](firestore.rules):
   ```bash
   firebase deploy --only firestore:rules
   ```
   *(Or copy the contents of `firestore.rules` directly into **Firebase Console → Firestore Database → Rules → Publish**.)*

#### 6. Run the App & Initialize Your First Account
1. Start the app on an Android emulator, connected phone, or Chrome:
   ```bash
   flutter run                # Default connected device/emulator
   flutter run -d chrome      # Flutter Web in Chrome
   ```
2. Tap **Create Account** on the Login screen to register your first **`OWNER`** account (writes `users/{uid}` with `role: 'OWNER'`).
3. Open the **Inventory** tab and tap **Seed Demo Data** (optional — adds sample Pakistani pharmacy products and FEFO batches into Firestore).
4. Tap the **Staff Management** icon on the Dashboard to create **`STAFF`** logins without signing out the Owner.

---

## Testing & Building

```bash
# Static analysis (should report 0 issues)
flutter analyze

# Unit & widget tests (Login validation, Add Medicine validation, FEFO split logic)
flutter test

# Release APK (standard)
flutter build apk --release

# Low-RAM Release APK (arm64 phones only — recommended on <= 8 GB RAM machines)
flutter build apk --release --target-platform android-arm64

# Flutter Web release build
flutter build web --release
```

Generated Android APKs are output to `build/app/outputs/flutter-apk/app-release.apk`.

---

## Troubleshooting

| Problem | Fix |
| :--- | :--- |
| `Target of URI doesn't exist: 'firebase_options.dart'` | Run `flutterfire configure` (Path B) or copy `lib/firebase_options.example.dart` to `lib/firebase_options.dart` (Path A). |
| `File google-services.json is missing` | Only happens if the plugin is forced on; run `flutterfire configure` or verify the conditional block in `android/app/build.gradle.kts`. |
| `permission-denied` in Firestore | Verify Email/Password Auth is enabled, `users/{uid}` exists with `isActive: true` and uppercase `role` (`'OWNER'` or `'STAFF'`), and `firestore.rules` is deployed. |
| Camera barcode scanner blocked | Ensure `android.permission.CAMERA` is allowed in Android app settings; on Web, test on `localhost` or `https://`. |
| Gradle runs out of memory (OOM) | `android/gradle.properties` is already tuned for 8 GB RAM (`-Xmx1536m`, `daemon=false`). Prefer `--target-platform android-arm64` or run from a standalone terminal. |
| Hot reload says `Const class cannot remove fields` | Perform a **hot restart** (`R` in terminal) instead of hot reload (`r`). |

---

## Docs & Design References

- [`docs/product.md`](docs/product.md) — RBAC matrix, Product vs. Batch FEFO rules, Gross Profit formula.
- [`docs/mvp.md`](docs/mvp.md) — MVP boundaries and semester scope.
- [`docs/tech-stack.md`](docs/tech-stack.md) — Firestore schema & secondary `FirebaseApp` pattern.
- [`docs/plan.md`](docs/plan.md) — Phase-by-phase sprint plan.
- [`docs/ui_reference/`](docs/ui_reference/) — Stitch visual design references.

---

## For Repo Maintainer — Pushing This Clean Repo to GitHub

1. Create a **new empty repository** on [github.com/new](https://github.com/new) (do **not** initialize with README, `.gitignore`, or license).
2. Connect and push:
   ```bash
   git remote add origin https://github.com/<your-username>/<your-repo-name>.git
   git branch -M main
   git push -u origin main
   ```
3. Before sharing the link, open the repo on GitHub and confirm none of these appear:
   - `lib/firebase_options.dart`, `android/app/google-services.json`, `firebase.json`, `.firebaserc`, `*.zip`, `*.apk`, `Lab_Task_14_Submission/`.
