# KiotPro POS - Project Knowledge Base

> Offline-first Mobile POS for F&B/Retail. Tổng hợp từ BRD v1.0 và codebase hiện tại.

## 1. Business Overview

- **Sản phẩm:** KiotPro POS - Offline-first mobile POS & inventory management
- **Mục tiêu:**
  - Bán hàng nhanh (<30s/đơn)
  - Tự động trừ kho nguyên liệu theo công thức (Recipe/BOM)
  - Offline-first: hoạt động khi mất mạng, sync khi có mạng
  - Daily sync lên Firebase
- **Đối tượng:**
  - **Chủ quán:** xem báo cáo, quản lý catalog, recipe, dòng tiền
  - **Nhân viên bán hàng:** order, thu tiền, in hóa đơn

## 2. Core Functional Modules

### 2.1 Catalog Management
- **Product Groups:** Nước uống, Đồ ăn, Topping...
- **Products:** CRUD, `isRecipeRequired` flag, SKU tự sinh (2 ký tự + số thứ tự), trạng thái "Đang bán"/"Ngừng bán"
- **Materials:** Catalog riêng với SKU, đơn vị (g/ml/cái), cảnh báo tồn tối thiểu
- **Seed data:** Không tạo sản phẩm/nguyên liệu mặc định. App/shop mới bắt đầu với catalog trống.
- **Input UX:** Text fields chính dùng `TextCapitalization` để bàn phím đề xuất viết hoa chữ đầu.

### 2.2 POS / Order Creation
- Tên khách (Tùy chọn, để trống = "Khách lẻ"), SĐT (Tùy chọn), địa chỉ (optional)
- Chỉ hiển thị SP có `isActive=true` AND `stock>0`
- Chặn thêm số lượng vượt tồn kho
- Discount: VND hoặc %
- Payment status: `Paid` / `Partial` / `Debt`
- For "Khách lẻ" (no name), `Partial` and `Debt` payment buttons are disabled; only `Paid` is allowed. Clearing the name resets the payment status to `Paid`.
- POS customer dialog suggests matching names from order history and auto-fills name+phone when a matching phone is entered.

### 2.3 Recipe / BOM (⚠️ CRITICAL)
- Khi lưu order: duyệt order_items → nếu SP có recipe → tính tổng nguyên liệu cần → trừ kho
- Nếu thiếu nguyên liệu nào → **BLOCK** đơn với lỗi: `"Không đủ nguyên liệu [X]. Hiện có: A, Cần: B"`

### 2.4 Debt Management
- Theo dõi nợ theo bill và customer
- Hỗ trợ trả nợ nhiều lần (1 bill có nhiều payment record)
- **Tổng hợp Công nợ (DebtOverviewScreen):** Gộp theo `customerPhone` nếu có SĐT; nếu không có SĐT (Khách lẻ/khách vãng lai) thì gộp theo `customerName` để mỗi khách không-SĐT thành một nhóm riêng. Danh sách tự động refresh khi mở màn hình và ngay sau khi tạo đơn hàng từ POS (gọi `loadOrders()` trong `OrderDetailScreen` success callback).
- **Chi tiết Công nợ (DebtCustomerDetailScreen):** Lọc bill chưa thanh toán theo `customerPhone` nếu có; nếu không có SĐT thì lọc theo `(customerPhone.isEmpty && customerName == _displayName)` để tránh hiển thị lẫn bill của các khách không-SĐT khác.
- **Edit thông tin khách hàng:** Trong Chi tiết Công nợ, có nút Edit cho phép:
  - Sửa tên khách hàng → cập nhật toàn bộ đơn hàng liên quan
  - Sửa số điện thoại → cập nhật toàn bộ đơn hàng, chặn nếu SĐT mới đã thuộc về khách khác
  - Thêm/sửa ghi chú riêng (địa chỉ, cách liên hệ) → lưu vào bảng `Customers` độc lập
- **Bảng Customers:** Lưu thông tin riêng của khách hàng (name, phone, note), độc lập với Orders. Phone là unique per shop. Tuy nhiên, lưu ý: bảng này chỉ lưu khách được chỉnh sửa thủ công; gợi ý khách hàng trong POS lấy từ lịch sử đơn hàng (`Orders`), không phải từ bảng `Customers`.

### 2.5 Sync
- SQLite primary, daily sync lên Firebase
- Conflict resolution: **Last-Write-Wins** dựa trên `last_updated`

### 2.5.1 Firebase Auth & Encrypted Database Backup
- Auth chuyển sang **Firebase Authentication Email/Password**; local DB không lưu/verify password user nữa.
- Firebase Auth chỉ quản lý identity/session (`uid`, email). Dữ liệu nghiệp vụ shop vẫn nằm trong SQLite local.
- Backup DB dùng **Supabase Storage**, lưu file SQLite đã mã hóa tại path theo UID và username an toàn, ví dụ `users/{safeUsername}_{uid}/backups/kiotpro_pos_latest.enc`.
- Backup mã hóa client-side trước khi upload. Key derive bằng `CryptoUtils.deriveKey(username)`: trim + lowercase `username`, sau đó PBKDF2-HMAC-SHA256 với fixed salt `kiotpro_pos_fixed_salt_v1` để tạo key 256-bit.
- Backup chỉ chạy tại 1 giờ cố định do user setup. Nếu app không mở đúng giờ, chạy catch-up một lần khi app mở/resume sau thời điểm đó.
- **Login Flow mới:**
  1. User nhập phone + password → Login Firebase Auth
  2. Kiểm tra Local DB:
     - Nếu shop tồn tại → tiếp tục
     - Nếu shop không tồn tại:
       - Kiểm tra backup metadata từ Supabase Storage
       - Nếu có backup: restore với key derive từ phone
         - Nếu restore thành công → retry local DB login
         - Nếu restore thất bại → coi như không có backup
       - Nếu không có backup hoặc restore thất bại:
         - Hiển thị dialog confirm: "Không tìm thấy bản backup nào. Sẽ tạo cửa hàng mới. Đồng ý?"
         - Nếu user đồng ý → tạo shop mới với thông tin mặc định ("Cửa hàng mới", "Chủ cửa hàng") → redirect sang ProfileScreen để chỉnh sửa
         - Nếu user hủy → logout Firebase, báo lỗi
  3. Login Local SQLite DB
  4. Nếu shop tồn tại → update firebaseUid, set AuthState, lưu last login phone
  5. Navigation:
     - `isNewUser = true` → ProfileScreen (để user chỉnh sửa thông tin shop)
     - `isNewUser = false` → POSScreen

### 2.6 Printer Configuration
- **Cấu hình máy in (PrinterSettingsScreen):** Chỉ cấu hình máy in nhiệt ESC/POS (58/80mm)
  - Loại kết nối: Bluetooth hoặc WiFi (TCP/IP)
  - Ngôn ngữ lệnh: ESC/POS (hóa đơn) hoặc TSPL (tem nhãn)
  - Khổ giấy: 58mm, 80mm (ESC/POS) hoặc A5/A6/A7 (TSPL)
  - Cài đặt TSPL: Giấy liền hoặc Decal (có khe), khe hở (mm), chiều cao nhãn (mm)
- **Màn hình in hóa đơn (ReceiptPrintScreen):** Cho phép chọn loại máy in tại thời điểm in
  - "In nhiệt": Sử dụng cấu hình từ PrinterSettingsScreen (Bluetooth/WiFi)
  - "In thường" (máy in văn phòng): Luôn dùng hộp thoại in của hệ điều hành
- **Lý do không in trực tiếp qua TCP cho máy in văn phòng:**
  - Máy in văn phòng cần driver xử lý encoding tiếng Việt
  - Gửi PDF raw qua TCP gây lỗi font tiếng Việt
  - Hộp thoại hệ thống đảm bảo hiển thị đúng
- **Lưu ý:** Package `printing` có thể auto-discover máy in trên mạng (mDNS/Bonjour) gây delay khi lần đầu mở hộp thoại. Đây là behavior mặc định, không thể tắt.

## 3. Key Validation Rules

- **SKU auto-gen** khi name field blur (nếu SKU đang trống):
  - 1 từ → 2 ký tự đầu (vd: "Hũ" → "HU")
  - ≥2 từ → ký tự đầu của 2 từ đầu (vd: "Bánh mì" → "BM")
  - Append số thứ tự để unique
- **Duplicate SKU check** trước khi lưu → tự focus về ô SKU khi lỗi
- **Quy tắc định dạng số hóa đơn**: `HD-` + Ngày tạo hóa đơn (`ddMMyy`) + `-` + ID hóa đơn (bù đủ 5 chữ số). Ví dụ: `HD-170626-00012`. Được áp dụng thống nhất ở danh sách hóa đơn, chi tiết hóa đơn, xem trước hóa đơn, in PDF và in nhiệt.
- Discount ≤ total hoặc ≤ 100%
- Nếu `paidAmount < total` mà status=Paid → tự chuyển sang Partial
- Báo cáo doanh thu **EXCLUDE** `orderType='debt_collection'` (tránh tính trùng)
- Tồn kho không chỉnh trực tiếp khi edit sản phẩm; phải đi qua nhập kho/hủy nhập kho.
- `inventory.quantity` là nguồn nghiệp vụ chính; `products.stock` và `materials.stock` là field đồng bộ phục vụ hiển thị nhanh.

## 4. Tech Stack

| Layer | Tech |
|-------|------|
| Frontend | Flutter (Android/iOS/Tablet) |
| State Management | Riverpod (`StateNotifierProvider`, `flutter_riverpod`) |
| Local DB | Drift (SQLite) - `AppDatabase` |
| Code Generation | freezed, json_serializable, riverpod_generator, drift_dev |
| Backend | Firebase Auth + Firestore + Cloud Functions |
| Backup Storage | Supabase Storage |
| Backup Encryption | Client-side encrypted SQLite backup; key derived from username + fixed salt |

**Command quan trọng:**
```bash
dart run build_runner build --delete-conflicting-outputs
```
Chạy sau mỗi lần đổi entity, DB schema, hoặc freezed/riverpod annotation.

## 5. Project Structure (Clean Architecture)

```
lib/
├── core/              - failures, utils
├── data/
│   ├── datasources/local/   - Drift DB (database.dart, seed_data.dart, database_provider.dart)
│   ├── repositories/        - *RepositoryImpl
│   └── di/                  - dependency injection
├── domain/
│   ├── entities/      - freezed models (Product, Material, Order, Recipe...)
│   ├── repositories/  - abstract repos
│   └── usecases/      - GetProductsUseCase, ProcessOrderWithRecipeUseCase...
├── presentation/
│   ├── auth/          - login/register, AuthNotifier, AuthState (có currentShop)
│   ├── pos/           - main POS screen, cart, payment
│   ├── product/       - product CRUD
│   ├── product_group/ - group management
│   ├── material/      - material list/form
│   ├── recipe/        - recipe management
│   └── profile/
└── main.dart
```

## 6. Database Schema (Drift)

| Bảng | Field chính |
|------|-------------|
| `Shops`, `Users` | shop info & auth |
| `Products` | id, shopId, name, sku, price, costPrice, unit, description, isActive, isRecipeRequired, groupId, stock |
| `Materials` | id, shopId, name, **sku UNIQUE**, unit, minStockAlert, stock |
| `Inventory` | id, shopId, itemId, itemType=`material`\|`product`, quantity, minStockAlert |
| `Recipes` | id, productId, description |
| `RecipeItems` | recipeId, materialId, quantity, unit |
| `Orders` | id, shopId, customerName, customerPhone, totalAmount, discount, discountType, paymentStatus, paidAmount, remainingAmount, orderType=`sale`\|`debt_collection`, parentOrderId, paymentMethod, isSynced, note |
| `OrderItems` | orderId, productId, quantity, unitPrice, subtotal, unit |
| `Customers` | id, shopId, name, phone (unique per shop), note, createdAt, updatedAt |
| `ProductGroups`, `ProductImages` | catalog phụ trợ |
| `ImportReceipts` | id, shopId, receiptCode, supplier, note, totalAmount, status, receiptDate |
| `ImportReceiptItems` | id, receiptId, itemId, itemType, quantity, originalQuantity, costPrice, subtotal, unit |
| `Suppliers` | id, shopId, name, phone, address |

## 7. Coding Conventions

### Auth & DB Access
- ✅ `ref.watch(authNotifierProvider).currentShop?.id`
- ❌ `.shop?.id` (không có)
- ✅ `ref.watch(appDatabaseProvider)` để lấy DB
- ❌ Lấy DB từ AuthState (không có)
- Auth target: Firebase Auth Email/Password. Không query bảng `shops` local để verify password.
- Sau Firebase login, đảm bảo có local shop/session tương ứng trước khi vào POS screen.

### UI/UX
- **Màu chủ đạo:**
  - Primary: `#0070D2`
  - Header text: `#0058A7`
  - Neutral: `#475569` / `#64748B`
  - Danger: `#DC2626`
  - Success: `#1E7E34`
- **Error messages:** Bằng **tiếng Việt** ("Không thể tạo nguyên liệu...", "Mã SKU đã tồn tại")
- **Empty states:** Icon + message ("Chưa có ... nào, nhấn + để thêm mới")
- **Forms:**
  - Disable SKU khi edit (mã không sửa được)
  - Validate duplicate SKU
  - Save button enable khi đủ field bắt buộc, text trắng khi enable
  - Clear validation error khi field valid (onFieldSubmitted)
  - Text input chính nên bật `TextCapitalization.sentences` hoặc `TextCapitalization.words`; không áp dụng cho password, số điện thoại, số lượng, đơn giá, search.

### Code Style
- Không thêm comment trừ khi user yêu cầu
- Dùng `multi_edit` cho batch changes trong 1 file
- `Product` và `Material` entities cùng file `lib/domain/entities/product.dart` → import `as ent` để tránh xung đột với Flutter `Material` widget

## 8. Common Pitfalls

- Sau khi đổi schema Drift → **phải** chạy `build_runner`
- DB schema version hiện tại: `13` (Customers table added)
- Nếu thay đổi schema trong dev, user có thể xóa app/cài lại để tạo DB mới.
- Seed data đã được xóa → user bắt đầu với danh sách sản phẩm/nguyên liệu rỗng.
- Khi thêm/sửa luồng ảnh hưởng tồn kho, phải giữ đồng bộ `inventory.quantity` và `products.stock`/`materials.stock`.
- Khi triển khai backup, không upload DB plaintext; chỉ upload encrypted blob lên Supabase Storage.
- Không lưu plaintext password. Key backup không derive từ password mà derive từ username + fixed salt theo rule đã chuẩn hóa trong `CryptoUtils.deriveKey`.
- Tên class `Material` xung đột với widget Flutter → luôn dùng prefix `ent.Material`

## 9. Workflow Diagrams Chính

### Sales & Recipe Logic
```
Order → Check recipe → Tính tổng nguyên liệu → Check tồn kho
  ↓ đủ                                              ↓ không đủ
Lưu Local DB → Trừ kho → In hóa đơn              BLOCK + show lỗi
```

### Debt Payment
```
Chọn bill Debt/Partial → Nhập tiền trả → Create payment record
  → Update paid amount → Còn nợ? → Partial / Paid
```

### Import Receipt
```
Chọn/Tạo supplier → Chọn product/material → Nhập số lượng + đơn giá
  → Lưu ImportReceipt → Cộng Inventory.quantity → Cập nhật Product/Material.stock
```

### Partial Cancel Import Receipt
```
Mở phiếu nhập → Chọn item + số lượng hủy → Trừ Inventory.quantity
  → Trừ Product/Material.stock → Cập nhật item remaining quantity
  → Status partial_cancelled/cancelled → Ghi lịch sử hủy
```

---

**Last updated:** 2026-07-10. Updated customer/debt behavior: name and phone are optional for orders, "Khách lẻ" disables debt/partial payments, debt grouping falls back to name when phone is missing, debt overview auto-refreshes on open and after new order creation, POS customer dialog supports name suggestions and phone-based auto-fill.
