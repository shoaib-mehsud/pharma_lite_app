# PharmaLite — MVP Scope

This document defines the strict boundaries for the 2-week semester MVP. Any feature not listed under **In-Scope** is deferred.

---

## In-Scope MVP Checklist

- [ ] **Authentication & RBAC**
  - Email/Password sign-in via Firebase Auth.
  - Owner self-signup creating `users/{uid}` with `role: 'OWNER'`.
  - In-app Staff account creation by Owner using a secondary `FirebaseApp` instance (Owner stays signed in).
  - Active/inactive status enforcement (`isActive: true`).
- [ ] **Medicine Inventory & Multi-Batch Stock**
  - Medicine CRUD (Add, Edit, Delete — Owner only).
  - Search by medicine name, generic name, or barcode.
  - Barcode scanning on Receive Stock and New Sale with manual search fallback.
  - Receive Stock (Owner only) creating `products/{productId}/batches/{batchId}` with batch number, expiry date, quantity, and purchase cost.
  - Product Detail view showing active/expired batches (purchase cost hidden for Staff).
- [ ] **Atomic FEFO POS Checkout**
  - Cart management (add, increment, decrement, remove, stock cap validation).
  - Atomic `FirebaseFirestore.instance.runTransaction()` excluding expired batches (`expiryDate <= now`), deducting earliest-expiring batches first, and freezing `batchesConsumed[]` + `totalCogs` + `grossProfit`.
  - Bill-level discount in `%` or `Rs.` (`0 <= discountAmount <= subtotal`).
- [ ] **Digital Receipt, PDF & Share**
  - On-screen digital receipt immediately after checkout.
  - PDF receipt generation (`pdf` + `printing`) and sharing (`share_plus` / WhatsApp).
- [ ] **Reports & Stock Alerts**
  - Sales History list with receipt detail view.
  - Owner-only Gross Profit & COGS summary (`Gross Profit = Net Sales Revenue - COGS`).
  - Stock Alerts: Low Stock, Near Expiry (`<= 30 days`), and Expired batches.
- [ ] **UI & Design System**
  - Clinical Teal Light Mode matching the Stitch UI reference (`DESIGN.md`, `code.html`, `screen.png`) with Poppins typography (`google_fonts`).

---

## Strictly Out-of-Scope (Do Not Build)

- Custom backend server (Node.js/Express, Python, Prisma, PostgreSQL, or Cloud Functions).
- Supplier / vendor management or purchase order workflows.
- Customer accounts, loyalty points, or credit/khata ledgers.
- Online payment gateways (card, JazzCash, EasyPaisa, Stripe).
- Multi-branch / multi-store switching.
- Operating expenses, payroll, or Net Profit accounting (Gross Profit only).
- Dark Mode theme toggle.
- Advanced offline-first conflict resolution or background sync queues beyond Firestore's default local cache.
