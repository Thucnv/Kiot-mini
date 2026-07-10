# Business Logic & Rules

## 1. Catalog & Inventory
- **No Seed Data**: Databases start empty on fresh install/shop creation.
- **Product Groups**: Category grouping (e.g., Drinks, Foods, Toppings).
- **Products**:
  - `isRecipeRequired` flag: Determines if product consumes materials on order.
  - `stock` (view only): Cannot edit stock directly in product form; must go through Import Receipts.
  - Auto-generated SKU & duplicate SKU check.
- **Materials**: Ingredients (e.g., milk, sugar, cups) with SKU, units (g, ml, pcs), and `min_stock_alert`.
- **Display Stock**: `products.stock` and `materials.stock` are denormalized fields. The source of truth is `inventory.quantity`.

## 2. Recipe & BOM (Critical)
- **Order Flow**: Order checkout checks recipes.
- **Recipe Logic**:
  - If product has recipe: calculate required materials (`recipe_item.quantity * item.quantity`).
  - If *any* ingredient is insufficient: Block checkout and display error: `"Không đủ nguyên liệu [Name]. Hiện có: A, Cần: B"`.
  - If sufficient: Save order, subtract materials from inventory, and sync denormalized stocks.

## 3. Order & Payment
- **Customer details**: Name (required, min 2 chars), Phone (required, VN format), Address (optional).
- **Cart Limits**: Do not allow adding items exceeding available stock.
- **Payment Status**: `Paid`, `Partial`, `Debt`.
- **Auto-Partial**: If `paidAmount < totalAmount` and state is `Paid`, auto-set to `Partial`.
- **Debt Payments**: Supports multiple partial payments for one debt invoice.

## 4. Inbound Inventory & Cancellation
- **Import Receipts**: Import products/materials from suppliers. Increments `inventory.quantity` & updates `products.stock`/`materials.stock`.
- **Cancellation**:
  - Full or partial cancellation of import receipt items.
  - Decrements `inventory.quantity` and `products.stock`/`materials.stock`.
  - Updates remaining quantity on receipt item.
  - Updates status to `partial_cancelled` or `cancelled` (if all quantities = 0).
  - Logs action inside receipt's `note` (default reason: "N/A" if empty).

## 5. Reporting
- **Revenue Summary**: Excludes orders with `orderType = 'debt_collection'` to avoid double-counting.
