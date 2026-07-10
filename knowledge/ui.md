# UI/UX Specifications

## 1. Colors & Branding
- **Primary**: `#0070D2` (Blue)
- **Header Text**: `#0058A7` (Deep Blue)
- **Neutral Text**: `#475569` / `#64748B` (Slate Grays)
- **Danger/Alert**: `#DC2626` (Red)
- **Success**: `#1E7E34` (Green)

## 2. Input Behavior
- **Text Capitalization**: Enable `TextCapitalization.sentences` or `TextCapitalization.words` for main text inputs.
- **Exclusions**: Disable auto-capitalization for passwords, phones, quantities, prices, and search fields.
- **Validation UX**:
  - On error (e.g., duplicate SKU), highlight the field and automatically focus the keyboard onto it.
  - Clear validation errors immediately on field submission (`onFieldSubmitted`).
- **Form Controls**:
  - Read-only SKU field when editing products/materials.
  - Save button: Active only when required fields are valid. Text must be white when active.

## 3. Screen Requirements
- **POS / Cart screen**: Only show items with `isActive = true` and `stock > 0`. Disable the increment button if quantity exceeds available stock.
- **Empty States**: Display an icon + message (e.g., `"Chưa có sản phẩm nào, nhấn + để thêm mới"`).

## 4. Invoice & Label Print Layout (ESC/POS & TSPL)
- **Customer & Supplier Information**:
  - Both Customer Name (`customerName`) and Customer Phone (`customerPhone`) must be printed and previewed on invoices (screen preview, ESC/POS receipt, office PDF) and labels (screen preview, TSPL label) if they are present (not empty).
  - The `Receipt` entity supports dynamic `title` (defaults to "Hóa đơn") and `customerLabel` (defaults to "Khách") to format alternative receipts like "HÓA ĐƠN NHẬP HÀNG" or "HÓA ĐƠN HỦY NHẬP HÀNG" and display custom labels like "Nhà cung cấp" instead of "Khách".
- **ESC/POS (58mm / 80mm)**:
  - **Header**: Shop Name, Address, Hotline.
  - **Body**: Table with columns: `[Tên món] x [SL] | [Thành tiền]`. Includes a "Total Quantity" row.
  - **Footer**: Subtotal, Discount, Paid Amount, Remaining Debt, status note, and thank you message.
- **TSPL (Label/Continuous - A5 / A6 / A7 / A8)**:
  - **Header**: Shop Name is printed in Font 3 (scale 2x2), while Shop Address and Phone Number are printed in Font 2 (`font: '2'`) to fit narrow paper sizes neatly.
  - **Giấy liền (Continuous)**: Page height is calculated dynamically based on content + `80 dots` of feed margin (to prevent bottom cutting).
  - **Margins & Wrapping**: Left margin = `12 dots`, Right margin = `16 dots` to prevent physical clipping on paper edges. Monospace columns are calculated using: `(printableWidthDots - leftMarginDots - rightMarginDots) ~/ 16` so that word-wrapping ngắt dòng early.
  - **Ghi chú (Note)**: Title "Ghi chú:" is printed in Font 3 (standard), content is printed in Font 2 (small) on subsequent lines.
  - **Preview & Quantity**: The preview screen dynamically calculates its height based on the content. The selected quantity from the POS screen is passed down and printed in a loop.
