# PharmaLite — Product Specification

## 1. Problem Statement

Small and independent pharmacies frequently rely on manual paper stock registers, handwritten customer bills, and ad-hoc spreadsheet tallies. This leads to:
- **Missed batch expiries:** Selling newer stock while older batches expire on the shelf.
- **Billing errors & slow checkout:** Manual price lookups, mental math for discounts, and no standardized digital/printable receipt.
- **Opaque profitability:** Owners cannot easily see daily **Cost of Goods Sold (COGS)** or **Gross Profit** without manual invoice reconciliation.
- **Uncontrolled staff access:** Cashiers/staff either have no system or full access to sensitive purchase costs and inventory edits.

**PharmaLite** solves this with a mobile-first Flutter POS & Inventory app backed by Firebase Auth and Cloud Firestore, featuring **FEFO (First Expiry, First Out)** batch deduction, optional barcode scanning, role-based access control (**Owner** vs. **Staff**), and instant PDF/WhatsApp receipts.

---

## 2. User Roles & RBAC Matrix

PharmaLite enforces two strict uppercase roles stored in `users/{uid}.role`: `'OWNER'` and `'STAFF'`.

| Capability / Screen | `OWNER` | `STAFF` |
| :--- | :---: | :---: |
| Sign up & create pharmacy owner account | Yes | No |
| Create / deactivate Staff accounts (in-app) | Yes | No |
| View Dashboard KPIs (Sales, Alerts) | Yes | Yes |
| View Owner-only Dashboard KPIs (Gross Profit, COGS) | Yes | **No (Hidden)** |
| View Medicine Inventory & Stock Batches | Yes | Yes |
| View Batch `purchaseCost` (cost price) | Yes | **No (Hidden)** |
| Add / Edit / Delete Medicines | Yes | **No** |
| Receive Stock (add new Batch with expiry & cost) | Yes | **No** |
| Process New Sale / POS Checkout (FEFO) | Yes | Yes |
| Apply bill-level discount (% or Rs.) | Yes | Yes |
| Scan barcodes (New Sale) | Yes | Yes |
| Scan barcodes (Receive Stock) | Yes | **No** |
| View Digital Receipt, Export PDF, Share WhatsApp | Yes | Yes |
| View Sales History | Yes | Yes |
| View `totalCogs` & `grossProfit` in Reports | Yes | **No (Hidden)** |
| View Stock Alerts (Low Stock, Near Expiry, Expired) | Yes | Yes |

---

## 3. Product vs. Stock Batch Separation & FEFO Rules

### Why Separate `products` and `batches`?
A medicine (e.g., *Panadol 500mg*) has a stable catalog identity (name, generic name, barcode, selling price, low-stock threshold), while each restock shipment arrives with its own **expiry date**, **quantity**, and **purchase cost**.

### FEFO (First Expiry, First Out) Worked Example
Suppose **Panadol 500mg** (selling price **Rs. 200** / pack) has two active batches:
- **Batch A:** `remainingQty = 50`, `purchaseCost = Rs. 150`, `expiryDate = Jan 2027`
- **Batch B:** `remainingQty = 100`, `purchaseCost = Rs. 160`, `expiryDate = Jun 2027`

A customer buys **60 packs**:
1. Expired batches (`expiryDate <= now`) are **always excluded** from allocation.
2. Active batches are sorted by `expiryDate` ascending (earliest expiry first).
3. **Batch A** (Jan 2027) is consumed first: deduct **50** packs → `remainingQty = 0`, cost = `50 × 150 = Rs. 7,500`.
4. Remaining **10** packs are deducted from **Batch B** (Jun 2027): deduct **10** packs → `remainingQty = 90`, cost = `10 × 160 = Rs. 1,600`.
5. **Total COGS** for this line item = `7,500 + 1,600 = Rs. 9,100`.
6. **Product aggregates** updated atomically: `totalUsableStock` becomes `90` (`150 - 60`), `activeBatchCount` becomes `1`.

All batch deductions, product aggregate updates, and sale creation execute atomically inside a single Firestore `runTransaction()`.

---

## 4. Barcode Scanning

- **Optional & Non-Blocking:** Both **Receive Stock** (Owner) and **New Sale** (Owner/Staff) support camera barcode scanning via `mobile_scanner`.
- **Manual Fallback:** Users can always search medicines by name/generic name or enter/type a barcode manually if the label is damaged or unavailable.

---

## 5. Discounts, Price Immutability & Gross Profit

- **Bill-Level Discounts:** Cashiers can apply either a **Percentage (%)** or **Fixed Amount (Rs.)** discount at checkout.
- **Validation:** `0 <= discountAmount <= subtotal`. Net total (`totalAmount = subtotal - discountAmount`) can **never** be negative.
- **Historical Immutability:** Sales records (`sales/{saleId}`) freeze `unitSellingPrice`, `batchesConsumed[]` (each batch's `batchId`, `qtyDeducted`, and `purchaseCost`), `totalCogs`, and `grossProfit` at the moment of sale. Future price or batch cost changes never rewrite past reports, and `sales` documents are immutable (`allow update, delete: if false`).
- **Gross Profit Formula:**
  $$\text{Gross Profit} = \text{Net Sales Revenue} - \text{COGS}$$
  where $\text{Net Sales Revenue} = \text{Subtotal} - \text{Discount Amount}$.

---

## 6. Four Primary Modules

1. **Dashboard:** Greeting header, role badge, quick actions (New Sale, Inventory, Alerts), today's sales summary, Owner-only Gross Profit/COGS card, and alert count badges.
2. **Medicine Inventory:** Searchable medicine catalog, filter chips (All, Low Stock, Expiring Soon), Product Detail view with batch list (cost hidden for Staff), Add/Edit Medicine (Owner), and Receive Stock (Owner).
3. **New Sale / Billing:** Live cart, medicine search + barcode scanner sheet, quantity controls, bill-level `%` / `Rs.` discount input, atomic FEFO checkout, and Digital Receipt screen with PDF export (`pdf` + `printing`) and WhatsApp/system share (`share_plus`).
4. **Reports & Stock Alerts:**
   - **Sales History:** Filterable transaction list with receipt drill-down; Owner-only COGS & Gross Profit breakdown.
   - **Stock Alerts:** Three clear tabs/sections:
     - **Low Stock:** `totalUsableStock <= lowStockThreshold`
     - **Near Expiry:** Active batches with `expiryDate` within **30 days** (`now < expiryDate <= now + 30 days`)
     - **Expired:** Batches with `remainingQty > 0` and `expiryDate <= now`
