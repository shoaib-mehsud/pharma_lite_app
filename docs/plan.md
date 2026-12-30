# PharmaLite — 2-Week (14-Day) Sprint Plan

> **Team Size:** 4 Members
> **Goal:** Ship a verified, RBAC-enforced, FEFO-accurate PharmaLite POS & Inventory MVP on Firebase Spark Free Tier.

---

## Team Ownership & Feature Branches

| Member | Branch | Primary Ownership |
| :--- | :--- | :--- |
| **Member 1** | `feat/auth-dashboard` | Splash, Login, Owner Sign-Up, In-App Staff Creation (secondary `FirebaseApp`), `AuthProvider`, Dashboard Shell & Bottom Nav |
| **Member 2** | `feat/inventory` | Inventory List + Search/Filter chips, Product Detail + Batch list, Add/Edit Medicine (Owner), Receive Stock (Owner), `InventoryProvider` |
| **Member 3** | `feat/pos-billing` | New Sale POS Cart, `BarcodeScannerSheet`, `FefoCheckoutService` (`runTransaction`), Bill-level `%`/`Rs.` Discounts, Digital Receipt + PDF/WhatsApp Share |
| **Member 4** | `feat/reports-alerts` | Dashboard Live KPIs, Sales History + Owner-only COGS/Gross Profit breakdown, Stock Alerts (Low Stock, Near Expiry <= 30d, Expired), QA & Demo Seeding |

---

## Phase 1: Foundation (Days 1–2)

- **Shared Setup (All):**
  - Finalize `app_colors.dart` and `app_theme.dart` from `stitch_pharmalite_pos_inventory_app/pharmalite_design_system/DESIGN.md`.
  - Implement shared models (`UserModel`, `ProductModel`, `BatchModel`, `SaleModel`, `CartItemModel`) and currency/date formatters.
  - Deploy `firestore.rules` to `<YOUR_FIREBASE_PROJECT_ID>` and verify `flutter analyze` passes.

---

## Phase 2: Parallel Feature Sprints (Days 3–10)

### Sprint 2A (Days 3–5): Core Flows & Read Paths
- **Member 1:** Splash routing, Login, Owner Sign-Up, `AuthProvider` role gating (`isOwner`).
- **Member 2:** Inventory list with real-time `products` stream, search bar, and filter chips.
- **Member 3:** `CartProvider` + New Sale screen UI (cart items, quantity steppers, discount toggle `%` / `Rs.`).
- **Member 4:** `ReportService` queries for today's sales, Stock Alerts queries (Low Stock, Near Expiry, Expired).

### Sprint 2B (Days 6–8): Writes, Transactions & Native Features
- **Member 1:** In-App Staff Creation via secondary `FirebaseApp` + Staff active/inactive toggle + Dashboard shell.
- **Member 2:** Add/Edit Medicine form, Receive Stock form (with `mobile_scanner` barcode capture + batch creation).
- **Member 3:** `FefoCheckoutService` atomic `runTransaction()` + `BarcodeScannerSheet` on New Sale.
- **Member 4:** Reports screen (Sales History + Owner-only Gross Profit/COGS cards) + Stock Alerts screen.

### Sprint 2C (Days 9–10): Receipts, Integration & Polish
- **Member 3:** Digital Receipt screen, PDF generation (`pdf` + `printing`), and WhatsApp/system share (`share_plus`).
- **Member 4:** Wire live Dashboard KPIs & alert badges; build demo data seeder for realistic batches (including near-expiry and expired batches).
- **Members 1 & 2:** RBAC UI audit across all screens (verify Staff sees zero `purchaseCost`, `totalCogs`, `grossProfit`, or Owner-only buttons).

---

## Phase 3: Testing & Verification (Days 11–12)

- **FEFO & Transaction Tests:** Verify multi-batch deduction (e.g., 50 from Batch A + 10 from Batch B), expired batch exclusion, and negative-discount rejection.
- **RBAC Verification:** Test both `OWNER` and `STAFF` logins against `firestore.rules` and UI controls.
- **Physical Device Testing:** Test `mobile_scanner` camera permission & scanning, PDF export, and WhatsApp share on a physical Android device.
- **Static Analysis:** Run `flutter analyze` and `flutter test` with zero errors.

---

## Phase 4: Documentation, Release & Viva Prep (Days 13–14)

- Build release APK (`flutter build apk --release`) and verify clean install.
- Prepare demo script covering: Owner Sign-Up → Staff Creation → Receive Multi-Batch Stock → FEFO Sale with Barcode & Discount → PDF/WhatsApp Receipt → Owner Gross Profit Report vs. Staff Restricted View.
- Finalize presentation slides and Viva Q&A walkthrough.
