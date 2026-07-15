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
- **Customer details**: Name optional (empty = "Khách lẻ"), Phone optional, Address (optional). Phone is NOT required to create a new customer/order — a new name with no phone still creates a distinct debt customer.
- **Khách lẻ restriction**: If no customer name is entered ("Khách lẻ"), payment status buttons "Tạm ứng" and "Nợ" are disabled in POS (`pos_screen.dart`); only "Đã trả" is allowed. Clearing the name auto-resets `paymentStatus` back to `paid` (`pos_notifier.dart: setCustomerName`).
- **Customer suggestions in POS**: Customer dialog (`pos_screen.dart: _showCustomerDialog`) suggests matching customers by name as-you-type, and shows a matching existing customer's name when the entered phone matches a past order's phone, letting the user tap to auto-fill both fields. Suggestions are derived from order history (name/phone pairs), not the `customers` table (which only stores manually-edited profile notes).
- **Cart Limits**: Do not allow adding items exceeding available stock.
- **Payment Status**: `Paid`, `Partial`, `Debt`.
- **Auto-Partial**: If `paidAmount < totalAmount` and state is `Paid`, auto-set to `Partial`.
- **Debt Payments**: Supports multiple partial payments for one debt invoice.

## 4. Debt Management
- **Debt Overview grouping (`DebtOverviewScreen`)**: Group unpaid customers by `customerPhone` if a phone exists; if no phone ("Khách lẻ"), group by `customerName` so each unnamed customer remains a separate group. Auto-refreshes when the screen opens and immediately after a new order is created from POS (via `loadOrders()` in `OrderDetailScreen` success callback).
- **Debt Customer Detail filtering (`DebtCustomerDetailScreen`)**: Filter unpaid orders by `customerPhone` if present, or by `(customerPhone.isEmpty AND customerName == selectedName)` for customers without phones, to avoid mixing bills from different phone-less customers.
- **Edit customer info (v2)**: In the customer debt detail screen, the AppBar has an Edit button that opens a dialog with:
  - Customer name edit (batch-updates `customerName` on all matching orders)
  - Phone edit (batch-updates `customerPhone` on all matching orders; blocked if the new phone already belongs to another customer in the same shop)
  - Private note edit (address, contact preference, etc.) stored in a separate `Customers` table, not the order note
- **`Customers` table**: Stores manually-edited customer profiles (`id`, `shopId`, `name`, `phone`, `note`, `createdAt`, `updatedAt`). Phone is unique per shop. It is used only for profile notes from the debt detail screen; POS suggestions are driven from order history, not this table.

## 5. Inbound Inventory & Cancellation
- **Import Receipts**: Import products/materials from suppliers. Increments `inventory.quantity` & updates `products.stock`/`materials.stock`.
- **Cancellation**:
  - Full or partial cancellation of import receipt items.
  - Decrements `inventory.quantity` and `products.stock`/`materials.stock`.
  - Updates remaining quantity on receipt item.
  - Updates status to `partial_cancelled` or `cancelled` (if all quantities = 0).
  - Logs action inside receipt's `note` (default reason: "N/A" if empty).

## 6. Reporting
- **Revenue Summary**: Excludes orders with `orderType = 'debt_collection'` to avoid double-counting.
