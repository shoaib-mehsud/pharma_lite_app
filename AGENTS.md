# PharmaLite — Agent & Project Guidelines

> **Project:** `pharma_lite_app` (PharmaLite POS & Inventory Management App)
> **Firebase Project:** `<YOUR_FIREBASE_PROJECT_ID>` (configure locally via `flutterfire configure`)

---

## 1. Source of Truth Paths

Always consult these documents before implementing features or modifying architecture:

- **Product & Business Logic:** [`docs/product.md`](docs/product.md) — RBAC matrix, Product vs. Stock Batch FEFO rules, Gross Profit formula, barcode & discount rules.
- **MVP Scope:** [`docs/mvp.md`](docs/mvp.md) — strict semester MVP boundaries (no custom backend, no suppliers, no customer credit/khata, no online payments, no Dark Mode).
- **Tech Stack & Schema:** [`docs/tech-stack.md`](docs/tech-stack.md) — 100% Firebase Auth + Cloud Firestore schema, Provider state management, installed packages, and `FefoCheckoutService` transaction spec.
- **Sprint Plan:** [`docs/plan.md`](docs/plan.md) — 4-member, 2-week phase-by-phase sprint plan.
- **Visual Design System:** [`docs/ui_reference/stitch_pharmalite_pos_inventory_app/pharmalite_design_system/DESIGN.md`](docs/ui_reference/stitch_pharmalite_pos_inventory_app/pharmalite_design_system/DESIGN.md) — Visual Source of Truth (Clinical Teal Light Mode, Poppins typography, radii, and elevation).

---

## 2. Essential Commands

Run `/home/shoaibi/development/flutter/bin/flutter` if `flutter` is not in `PATH` (see `flutter.sdk` in `android/local.properties`):

```bash
flutter pub get
flutter analyze          # Required after every edit — must report 0 issues
dart format lib/
flutter test
flutter build apk --release
```

---

## 3. Architecture & Coding Rules

1. **100% Firebase Spark Free Tier:** Use `firebase_auth` and `cloud_firestore` only. Never introduce a custom server, Node/Express, Prisma, PostgreSQL, or Cloud Functions.
2. **Strict Firestore Collections & Roles:**
   - Collections: `users/{uid}`, `products/{productId}`, `products/{productId}/batches/{batchId}`, `sales/{saleId}`.
   - Roles are uppercase strings: `'OWNER'` and `'STAFF'`.
3. **Atomic FEFO Checkout:**
   - All sales creation and batch stock deductions MUST run inside `FirebaseFirestore.instance.runTransaction()`.
   - Never deduct stock from UI widgets or providers directly.
   - Always exclude expired batches (`expiryDate <= now`) from usable stock and FEFO allocation.
4. **RBAC Data Protection:**
   - Never render `purchaseCost`, `totalCogs`, `grossProfit`, Add/Edit Medicine, Receive Stock, or Staff Management controls when `authProvider.isOwner == false`.
5. **State Management & Layering:**
   - Use `provider` (`ChangeNotifier`) only.
   - Keep all Firestore queries and transactions inside `lib/services/` and all UI/app state inside `lib/providers/`.
6. **Firebase Config Preservation:**
   - Do NOT modify `lib/firebase_options.dart`, `android/app/google-services.json`, or `applicationId` (`com.example.pharma_lite__app`) unless explicitly instructed.

---

## 4. UI Implementation Rules (Stitch Reference)

- Before building any screen, read **BOTH** its `code.html` **AND** `screen.png` inside `docs/ui_reference/stitch_pharmalite_pos_inventory_app/` alongside `pharmalite_design_system/DESIGN.md`.
- Map all colors, Poppins typography (`google_fonts`), radii, and spacing into `lib/core/theme/app_colors.dart` and `lib/core/theme/app_theme.dart` — **never** hardcode hex colors inside screen widgets.
- Wrap forms in `SingleChildScrollView` to prevent `RenderFlex` overflows on smaller viewports and when the soft keyboard opens.

---

## 5. MCP & Verification Rules

- **Configured MCP Servers:**
  - `dart` / `flutter_dart-mcp-server` — Dart/Flutter static analysis, package docs, and runtime inspection.
  - `firebase` — Firebase project, Firestore, and Security Rules verification.
  - `context7` — Up-to-date package API documentation lookup.
- Always verify package APIs against installed versions (`mobile_scanner: ^7.5.1`, `pdf: ^3.13.1`, `share_plus: ^13.3.1`, `firebase_auth: ^7.2.0`, `cloud_firestore: ^7.3.0`) before writing integration code.
- Always run `flutter analyze` after multi-file edits and confirm zero errors before finishing a task.
