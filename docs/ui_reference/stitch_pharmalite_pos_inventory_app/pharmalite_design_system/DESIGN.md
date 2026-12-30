---
name: PharmaLite Design System
colors:
  surface: '#e8fff3'
  surface-dim: '#c9dfd4'
  surface-bright: '#e8fff3'
  surface-container-lowest: '#ffffff'
  surface-container-low: '#e2f9ee'
  surface-container: '#ddf3e8'
  surface-container-high: '#d7ede2'
  surface-container-highest: '#d1e8dd'
  on-surface: '#0c1f18'
  on-surface-variant: '#3e4942'
  inverse-surface: '#21342d'
  inverse-on-surface: '#dff6eb'
  outline: '#6e7a72'
  outline-variant: '#bdcac0'
  surface-tint: '#006c48'
  primary: '#006946'
  on-primary: '#ffffff'
  primary-container: '#16845b'
  on-primary-container: '#f2fff4'
  inverse-primary: '#78d9aa'
  secondary: '#56615c'
  on-secondary: '#ffffff'
  secondary-container: '#d9e5de'
  on-secondary-container: '#5c6762'
  tertiary: '#136848'
  on-tertiary: '#ffffff'
  tertiary-container: '#348260'
  on-tertiary-container: '#f4fff6'
  error: '#ba1a1a'
  on-error: '#ffffff'
  error-container: '#ffdad6'
  on-error-container: '#93000a'
  primary-fixed: '#94f6c4'
  primary-fixed-dim: '#78d9aa'
  on-primary-fixed: '#002113'
  on-primary-fixed-variant: '#005236'
  secondary-fixed: '#d9e5de'
  secondary-fixed-dim: '#bdc9c3'
  on-secondary-fixed: '#131e1a'
  on-secondary-fixed-variant: '#3e4944'
  tertiary-fixed: '#a4f3ca'
  tertiary-fixed-dim: '#88d6af'
  on-tertiary-fixed: '#002113'
  on-tertiary-fixed-variant: '#005236'
  background: '#e8fff3'
  on-background: '#0c1f18'
  surface-variant: '#d1e8dd'
typography:
  display-lg:
    fontFamily: Inter
    fontSize: 32px
    fontWeight: '700'
    lineHeight: 38px
    letterSpacing: -0.02em
  display-md:
    fontFamily: Inter
    fontSize: 26px
    fontWeight: '700'
    lineHeight: 32px
    letterSpacing: -0.01em
  headline-lg:
    fontFamily: Inter
    fontSize: 22px
    fontWeight: '600'
    lineHeight: 28px
  headline-sm:
    fontFamily: Inter
    fontSize: 18px
    fontWeight: '600'
    lineHeight: 24px
  title-md:
    fontFamily: Inter
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 22px
  title-sm:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
  body-lg:
    fontFamily: Inter
    fontSize: 15px
    fontWeight: '400'
    lineHeight: 22px
  body-md:
    fontFamily: Inter
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 18px
  body-sm:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 16px
  label-lg:
    fontFamily: Inter
    fontSize: 14px
    fontWeight: '600'
    lineHeight: 20px
  label-md:
    fontFamily: Inter
    fontSize: 12px
    fontWeight: '500'
    lineHeight: 16px
  label-sm:
    fontFamily: Inter
    fontSize: 10px
    fontWeight: '600'
    lineHeight: 12px
    letterSpacing: 0.04em
  num-metric:
    fontFamily: Inter
    fontSize: 20px
    fontWeight: '700'
    lineHeight: 24px
    letterSpacing: -0.01em
rounded:
  sm: 0.25rem
  DEFAULT: 0.5rem
  md: 0.75rem
  lg: 1rem
  xl: 1.5rem
  full: 9999px
spacing:
  gutter: 0.75rem
  margin: 1rem
  space-xs: 0.25rem
  space-sm: 0.5rem
  space-md: 0.75rem
  space-lg: 1rem
  space-xl: 1.5rem
---

## Brand & Style

The design system establishes a high-precision, clinical, and rapid-utility interface tailored specifically for mobile point-of-sale (POS) and inventory workflows in retail pharmacies. Operating on compact mobile viewports (baseline 390×844 dp for Android and Flutter deployment), the system minimizes cognitive load under fast-paced checkout environments while enforcing zero-error accuracy for regulated medical data, FEFO (First-Expired, First-Out) batch auditing, and transaction reconciliation.

The aesthetic fuses Material Design 3 ergonomics with clinical minimalism:
- **Tone:** Methodical, reliable, hygienic, and calm under high throughput.
- **Visual Style:** Structured utilitarianism utilizing soft M3 tonal surfaces, structural low-contrast borders (#E3EAE5) to prevent eye strain under clinical fluorescent lighting, and unambiguous semantic alerts for inventory safety.
- **Physical Metaphors:** Flat surface sheets elevated strictly through color-tinted containers rather than heavy shadows, preserving legibility during rapid scanning and one-handed thumb interaction.

## Colors

The palette balances pharmaceutical trust with mission-critical operational status visibility:

- **Primary Canvas & Surfaces:** Pure White (`#FFFFFF`) serves as the base layer for product tables, billing tickets, and high-density content cards. Canvas background transitions to `#F6F8F7` to cleanly differentiate elevated surfaces and interactive layers.
- **Brand & Action Tones:** Primary Green (`#16845B`) commands primary interaction vectors (e.g., "Charge / Complete Sale", active selection states). Dark Green (`#106747`) acts as the pressed/focused counterpart. Light Green (`#EAF6EF`) serves as the core M3 Surface Tint, utilized across container highlights, quantity selectors, and active navigation indicators.
- **Typography & Structural Lines:** Text is rendered in deep spruce Primary Text (`#182B24`) for optimal contrast without the harshness of pure black. Secondary metadata (SKUs, batch numbers, dosage units) is rendered in `#718078`. Structural segmentation is enforced by Outline/Border (`#E3EAE5`).
- **Semantic Safety System:**
  - **Success / In-Stock:** `#16845B` (Surface: `#EAF6EF`)
  - **Warning / Near Expiry / Low Stock:** `#E9A23B` (Surface: `#FDF6ED`)
  - **Critical / Expired / Stockout:** `#DC4545` (Surface: `#FCEEEE`)

## Typography

The type system is built on **Inter** to ensure maximum legibility for dense numerical data, currency values, and complex pharmaceutical terminology.

Key operational guidelines:
- **Numerical Alignment:** All numerical outputs (currency, quantities, batch codes, tax breakdowns) must utilize tabular figures (`tnum`) to maintain vertical alignment in POS receipts and inventory tables.
- **Medical Brand vs. Generic:** Drug brand titles use `title-sm` or `title-md` (weight 600) in `#182B24`, while active pharmaceutical ingredients (APIs/generics) and dosage strings use `body-sm` (weight 400) in `#718078`.
- **Badges and Status Flags:** Status chips employ `label-sm` with slight uppercase tracking (`0.04em`) to instantly distinguish operational states on scanning surfaces.

## Layout & Spacing

The layout model is anchored to a mobile-first, one-handed ergonomic standard optimized for Android/Flutter viewports (baseline 390×844 dp):

- **Grid & Margins:** 4-column layout on mobile with standard outer margins of `1rem` (16dp) and internal gutters of `0.75rem` (12dp).
- **Rhythm & Padding:** Based on a strict 4dp base scale. Internal card padding uses `0.75rem` (12dp) for high-density listing items and `1rem` (16dp) for summary sheets and checkout dialogs.
- **Safe Zone Architecture:** Bottom-anchored actions maintain a minimum 80dp clearance above the system navigation bar to ensure zero mis-clicks during continuous POS ringing.
- **Reflow & Responsive Adaptations:** On wider tablet viewports (768dp+), the layout converts into a split dual-pane view: the left 60% displays inventory browsing/search, while the right 40% remains pinned to the live billing line ticket.

## Elevation & Depth

Visual hierarchy is maintained through M3 tonal surface containment rather than heavy drop shadows:

- **Level 0 (Canvas):** Background canvas `#F6F8F7` without elevation.
- **Level 1 (Cards & Data Containers):** Pure `#FFFFFF` surface sheets bounded by a `1px` stroke in `#E3EAE5`. Shadows are omitted or rendered as a diffuse ambient veil: `box-shadow: 0px 1px 3px rgba(24, 43, 36, 0.04)`.
- **Level 2 (Pinned Bottom Bar & Floating Barcode Triggers):** `#FFFFFF` surface with an elevated ambient drop shadow: `box-shadow: 0px -4px 16px rgba(24, 43, 36, 0.06)` combined with a top border in `#E3EAE5`.
- **Level 3 (Modal Bottom Sheets & FEFO Batch Overlays):** `#FFFFFF` surfaces with `box-shadow: 0px 8px 24px rgba(24, 43, 36, 0.12)`, dimmed canvas overlay at 40% opacity in `#182B24`.
- **Active State Depths:** Pressed surfaces trigger a background shift to `#EAF6EF` rather than a depth drop, ensuring high-speed haptic feel.

## Shapes

The design system adopts a **Rounded (Level 2)** geometry:
- Standard interactive elements (input fields, buttons, and batch cards) use `0.5rem` (8dp) to `0.75rem` (12dp) corner radii.
- High-level containers, bottom navigation sheets, and modal cards scale to `rounded-lg` (16dp) to create friendly, ergonomic boundaries.
- Pills and chips strictly follow fully rounded borders (`9999px`) for touch indicators, quantity badges, and expiry alerts.

## Components

### 1. Buttons & Call to Actions
- **Primary Action (New Sale / Complete Billing):** Full-width or prominent height (48dp-52dp), background `#16845B`, text `#FFFFFF`, radius 12dp. Pressed state shifts to `#106747`.
- **Secondary Action (Add Batch / Hold Cart):** Surface tint `#EAF6EF`, text `#16845B`, zero border, radius 12dp.
- **Icon Actions (Scan Barcode, Search):** 44×44dp square with 10dp radius, outline `#E3EAE5`, background `#FFFFFF`.

### 2. Status Chips & Inventory Badges
- **Low Stock:** Background `#FDF6ED`, text and icon `#E9A23B`, border 1px solid `rgba(233, 162, 59, 0.25)`.
- **Near Expiry:** Background `#FDF6ED`, text `#E9A23B`, leading clock icon, radius 9999px, height 24dp.
- **Expired / Critical:** Background `#FCEEEE`, text and icon `#DC4545`, border 1px solid `rgba(220, 69, 69, 0.2)`.
- **In-Stock / Good:** Background `#EAF6EF`, text `#16845B`.

### 3. POS Billing Line Items & Quantity Steppers
- **Line Item Row:** Rendered on `#FFFFFF` card with 1px border `#E3EAE5`. Includes drug commercial title, dosage, unit price, applied tax rate, and FEFO batch tag.
- **Quantity Stepper:** Pill-shaped (`rounded-full`) or 8dp container in `#F6F8F7` border `#E3EAE5`. Minus/Plus controls are 32×32dp touch targets in `#FFFFFF` with primary `#16845B` icons. Numeric count displayed using `title-sm` (tabular figures).

### 4. Batch Cards (FEFO Logic)
- Dedicated card showing: Batch ID (e.g., `BTH-90821`), Expiry Date (`MM/YY`), Available Strip/Vial count, and Cost Price.
- **First Expiry Tag:** Highlighted with a `#16845B` miniature left accent-border (3dp) and `#EAF6EF` background tint indicating the system default pick-line.

### 5. Bill Summary Sheet (Checkout Dock)
- Pinned to screen bottom with dual breakdown: Subtotal, Discounts, Tax (GST/VAT), and Net Payable in `num-metric` (`20px`, bold, `#182B24`).
- Main action button anchored at the base with direct tender triggers: Cash, Card, UPI/QR.

### 6. Bottom Navigation Bar
- 4-destination bar (Inventory, POS/Billing, Orders, Reports).
- Active item uses an M3 pill-shaped indicator `#EAF6EF` housing an active `#16845B` icon.
- Center or primary tab integrates a elevated floating "New Sale" action button.

### 7. Form Controls & Search
- Inputs feature a persistent 1px border in `#E3EAE5`, expanding to 2px `#16845B` on focus with 0px shadow. Barcode scan shortcut icon embedded inside the right edge.