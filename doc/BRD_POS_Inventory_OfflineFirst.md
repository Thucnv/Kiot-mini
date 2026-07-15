# Business Requirements Document (BRD)
**Dự án:** POS Bán hàng & Quản lý tồn kho (Offline-first)  
**Phiên bản:** 1.0  
**Ngày lập:** 23/04/2026

---

## 1. Tổng quan sản phẩm
### 1.1 Tên sản phẩm
**KiotPro POS** (Offline-first Mobile Solution)

### 1.2 Mục tiêu
*   **Bán hàng nhanh:** Tối ưu hóa UI/UX để nhân viên/chủ quán hoàn tất đơn hàng dưới 30 giây.
*   **Quản lý tồn kho thông minh:** Tự động trừ kho nguyên liệu dựa trên công thức (Recipe) ngay khi bán hàng.
*   **Offline-first:** Đảm bảo quán vẫn hoạt động bình thường khi mất mạng, dữ liệu sẽ tự động đồng bộ khi có kết nối trở lại.
*   **Tính nhất quán:** Đồng bộ dữ liệu lên Firebase hàng ngày để chủ quán quản lý từ xa.

### 1.3 Đối tượng sử dụng
*   **Chủ quán:** Xem báo cáo, quản lý danh mục sản phẩm, công thức và dòng tiền.
*   **Nhân viên bán hàng:** Thực hiện order, thu tiền, in hóa đơn.

---

## 2. Phạm vi chức năng (Functional Scope)

### 2.1 Quản lý danh mục
*   **Nhóm sản phẩm:** Hỗ trợ phân loại (Nước uống, Đồ ăn, Topping...).
*   **Sản phẩm:** 
    *   CRUD sản phẩm, cấu hình "Yêu cầu công thức" (is_recipe_required).
    *   **Mã hàng (SKU):** Tự động sinh dựa trên tên sản phẩm khi mất focus. Chống trùng mã và tự động focus khi lỗi.
    *   **Trạng thái:** "Đang bán" hoặc "Ngừng bán".
    *   **Hiển thị:** Hiển thị tóm tắt công thức (Recipe Summary) ngay trong màn hình chi tiết sản phẩm.
    *   **Kiểm soát tồn kho:** Chặn chỉnh sửa trực tiếp tồn kho khi cập nhật sản phẩm (phải qua phiếu nhập/kiểm).
*   **Nguyên liệu (Materials):** Danh mục các vật tư đầu vào (Hạt cafe, sữa, đường, túi nilon...). Hỗ trợ CRUD và quản lý mã SKU riêng cho nguyên liệu.
*   **Dữ liệu khởi tạo:** Không seed sản phẩm/nguyên liệu mặc định. Sau khi cài mới hoặc đăng ký shop mới, catalog bắt đầu trống để người dùng tự tạo dữ liệu thật.
*   **Trải nghiệm nhập liệu:** Các field text chính đề xuất viết hoa chữ đầu tiên trên bàn phím hệ điều hành để tăng tốc nhập liệu và chuẩn hóa tên.

### 2.2 Quy trình tạo Bill bán hàng
*   **Thông tin khách hàng:** Tên (Tùy chọn, để trống = "Khách lẻ"), SĐT (Tùy chọn), Địa chỉ (Tùy chọn).
*   **Lọc sản phẩm:** Chỉ hiển thị các sản phẩm có trạng thái "Đang bán" và **Tồn kho > 0** tại giao diện chọn món.
*   **Line Item Logic:**
    *   Dropdown chọn sản phẩm nhanh hoặc Search theo tên/mã.
    *   Auto-calculate: `Thành tiền = Số lượng * Đơn giá`.
*   **Giảm giá (Discount):** Hỗ trợ giảm theo số tiền (VND) hoặc phần trăm (%).
*   **Trạng thái thanh toán:**
    *   `Paid`: Thu đủ tiền.
    *   `Partial`: Khách trả một phần, phần còn lại chuyển vào `Debt` (Công nợ).
    *   `Debt`: Ghi nợ 100%.
*   **Khách lẻ không được ghi nợ:** Nếu không nhập tên khách hàng (mặc định "Khách lẻ"), 2 nút "Tạm ứng" và "Nợ" bị disable (chỉ cho phép "Đã trả"). Nếu người dùng xóa tên khách sau khi đã chọn Nợ/Tạm ứng, hệ thống tự chuyển về `Paid`.
*   **Gợi ý khách hàng khi nhập:** Khi gõ tên, hệ thống gợi ý các khách hàng đã từng mua hàng có tên khớp (dựa trên lịch sử đơn hàng) để chọn nhanh. Khi gõ số điện thoại trùng với một khách đã có, hệ thống hiển thị tên khách đó để người dùng bấm chọn và tự động điền (autofill) cả tên và SĐT.
*   **Không bắt buộc SĐT:** Nếu người dùng không nhập số điện thoại nhưng nhập một tên khách mới (chưa từng có), hệ thống vẫn tạo đơn hàng/khách hàng mới với tên đó, không yêu cầu SĐT.

### 2.3 Quản lý Công thức (Recipe/BOM) ⚠️ Trọng tâm
Đây là tính năng cốt lõi để tự động hóa kho.
*   **Logic trừ kho:** Khi `Bill` được lưu thành công, hệ thống duyệt qua các `order_items`. Nếu sản phẩm có `Recipe`, hệ thống sẽ tính toán tổng nguyên liệu cần thiết và trừ vào bảng `inventory`.
*   **Validation:** Nếu bất kỳ nguyên liệu nào trong Recipe không đủ tồn kho, hệ thống phải **Block** hành động bán hàng và hiển thị lỗi chi tiết.

### 2.4 Quản lý Công nợ
*   Theo dõi nợ theo từng hóa đơn và từng khách hàng.
*   Hỗ trợ trả nợ nhiều lần cho một hóa đơn.
*   **Tổng hợp Công nợ:** Hiển thị danh sách khách hàng đang có nợ kèm theo tổng số tiền nợ và số lượng hóa đơn chưa thanh toán. **Quy tắc gộp nhóm:** gộp theo SĐT nếu khách có SĐT; nếu khách không có SĐT (Khách lẻ hoặc khách vãng lai), gộp theo **tên** để không ghép nhầm nhiều khách không-SĐT khác nhau vào cùng một dòng. Danh sách tự động refresh khi mở màn hình và ngay sau khi tạo đơn hàng mới từ POS (không cần restart app hay pull-to-refresh).
*   **Chi tiết Công nợ Khách hàng:** Xem chi tiết các hóa đơn chưa thanh toán của từng khách hàng và cung cấp lối vào để thanh toán nhanh (thu nợ) cho từng hóa đơn. Lọc hóa đơn theo SĐT nếu có, hoặc theo **SĐT rỗng + tên khớp** nếu khách không có SĐT, để tránh hiển thị lẫn hóa đơn của các khách không-SĐT khác. Khi click chọn trực tiếp vào hóa đơn nợ bất kỳ, hệ thống sẽ mở ra chi tiết hóa đơn gốc (`PastOrderDetailScreen`) để hiển thị chi tiết món hàng đã bán; nút "Thu nợ" vẫn giữ nguyên chức năng chuyển tới màn hình `DebtPaymentScreen`.
*   **Chỉnh sửa thông tin khách nợ (v2):** Trong màn hình Chi tiết Công nợ, có nút **Edit** (biểu tượng ✏️) trên AppBar cho phép:
    *   **Sửa tên khách hàng:** Cập nhật tên → hệ thống tự động cập nhật `customerName` trên toàn bộ đơn hàng liên quan (cùng `customerPhone` và `shopId`).
    *   **Sửa số điện thoại:** Cập nhật số điện thoại → hệ thống tự động cập nhật `customerPhone` trên toàn bộ đơn hàng. **Validation:** Chặn nếu số điện thoại mới đã thuộc về khách hàng khác trong cùng shop (hiển thị lỗi: "Số điện thoại XXX đã thuộc về một khách hàng khác. Vui lòng kiểm tra lại").
    *   **Thêm/sửa ghi chú riêng:** Ghi chú về khách hàng (địa chỉ, cách liên hệ, v.v.) được lưu độc lập trong bảng `Customers`, không phải ghi chú đơn hàng. Ghi chú này hiển thị trong card thông tin khách hàng dưới dạng badge màu vàng.
*   **Bảng Customers mới:** Bảng riêng để lưu thông tin khách hàng (`id`, `shopId`, `name`, `phone`, `note`, `createdAt`, `updatedAt`). Số điện thoại là **unique per shop**. Khi edit thông tin khách, hệ thống thực hiện **upsert** (insert nếu chưa có, update nếu đã có).

### 2.5 Đồng bộ dữ liệu (Sync)
*   Sử dụng SQLite/Room làm Primary DB.
*   Cơ chế Sync: Lấy `last_updated` làm mốc. Daily Sync hoặc Trigger khi có mạng.
*   Conflict Resolution: `Last Write Wins`.

### 2.5.1 Firebase Authentication & Encrypted Backup
*   **Authentication:** Sử dụng Firebase Authentication Email/Password cho đăng ký, đăng nhập và quản lý session user. Local DB không còn là nguồn xác thực user/password.
*   **Thông tin shop/user:** Firebase Auth chỉ quản lý identity (`uid`, email, session). Thông tin nghiệp vụ của shop vẫn lưu trong SQLite local và nằm trong file backup mã hóa.
*   **Backup database:** Hàng ngày backup nguyên database local của user lên Supabase Storage dưới dạng file đã mã hóa.
*   **Mã hóa dữ liệu:** Dữ liệu backup phải được mã hóa phía client trước khi upload. Key mã hóa được derive bằng cách ghép `tên đăng nhập` sau đó PBKDF2-HMAC-SHA256 với fixed salt để tạo encryption key 256-bit.
*   **Giới hạn bảo mật:** Không lưu plaintext password. Key derivation đã đơn giản hóa chỉ dùng username + fixed salt.
*   **Lịch backup:** Backup chỉ chạy tại 1 giờ cố định do user setup. Nếu app không mở đúng thời điểm đó, backup sẽ chạy ở lần mở app tiếp theo sau thời điểm đã cấu hình.
*   **Restore dữ liệu:** Từ lần đăng nhập thứ 2 trở đi, nếu local DB trống hoặc user chọn khôi phục, app tải file backup mới nhất từ Supabase Storage, derive lại key từ username, giải mã rồi thay thế/khôi phục DB local.
*   **Storage path:** Backup lưu theo user UID, ví dụ `users/{uid}/backups/kiotpro_pos_latest.enc`.

### 2.6 Quản lý Nhập kho
*   **Phiếu nhập kho:** Hỗ trợ tạo phiếu nhập cho cả `product` và `material` với nhà cung cấp, ghi chú, số lượng, đơn giá và tổng tiền.
*   **Nhà cung cấp:** Có thể chọn nhà cung cấp đã có hoặc tạo nhanh nhà cung cấp mới trong luồng tạo phiếu nhập.
*   **Cập nhật tồn kho:** Khi phiếu nhập được tạo thành công:
    *   Cộng số lượng vào bảng `inventory`.
    *   Đồng bộ field `stock` của `products` hoặc `materials` tương ứng để các màn hình danh sách/chỉnh sửa hiển thị đúng tồn kho.
*   **Refresh giao diện:** Sau khi tạo phiếu nhập, các màn hình liên quan cần reload dữ liệu để phản ánh tồn kho mới.

### 2.7 Hủy phiếu nhập / Hủy một phần
*   **Hủy một phần:** Cho phép chọn từng item trong phiếu nhập và nhập số lượng cần hủy.
*   **Cập nhật tồn kho khi hủy:** Khi hủy thành công:
    *   Trừ số lượng khỏi bảng `inventory`.
    *   Đồng bộ field `stock` của `products` hoặc `materials`.
    *   Cập nhật số lượng còn lại trên dòng item của phiếu nhập.
*   **Trạng thái phiếu nhập:**
    *   `partial_cancelled`: còn ít nhất một item có số lượng > 0.
    *   `cancelled`: toàn bộ item đã bị hủy về 0.
*   **Lịch sử hủy:** Mỗi lần hủy một phần phải ghi log vào ghi chú phiếu nhập với timestamp hiện tại. Nếu người dùng không nhập lý do, hiển thị lý do là `N/A`.

### 2.8 Quản lý Báo cáo
*   **Báo cáo Doanh thu:** Tổng hợp doanh thu bán hàng trong một khoảng thời gian (ngày, tuần, tháng, tùy chọn), loại trừ các hóa đơn thuộc loại thu nợ (`debt_collection`) để tránh tính trùng. Hiển thị danh sách top sản phẩm bán chạy nhất.
*   **Báo cáo Lợi nhuận:** Tính toán lợi nhuận dựa trên công thức `Lợi nhuận = Doanh thu bán hàng - Giá vốn tại thời điểm bán (costPriceAtSale)`. Hiển thị tổng lợi nhuận, biên lợi nhuận (%) và lợi nhuận theo từng sản phẩm.
*   **Báo cáo Công nợ:** Tổng số tiền nợ hiện tại trên toàn hệ thống và danh sách những khách hàng có dư nợ cao nhất.
*   **Báo cáo Tồn kho:** Tổng giá trị hàng tồn kho (tính theo số lượng hiện tại nhân với giá vốn hiện tại) của sản phẩm và nguyên liệu. Đồng thời đưa ra cảnh báo các mặt hàng sắp hết dưới mức tối thiểu (`min_stock_alert`).

---

## 3. Workflow Diagrams

### 3.1 Quy trình Bán hàng & Trừ kho (Sales & Recipe Logic)
```mermaid
graph TD
    A[Bắt đầu Order] --> B[Chọn Sản phẩm & Số lượng]
    B --> C{Kiểm tra Recipe?}
    C -- Có --> D[Tính tổng nguyên liệu cần thiết]
    D --> E{Tồn kho đủ?}
    E -- Không --> F[Hiện lỗi: Không đủ nguyên liệu X]
    E -- Có --> G[Cho phép lưu hóa đơn]
    C -- Không --> G
    G --> H[Lưu Local DB]
    H --> I[Trừ kho nguyên liệu/thành phẩm]
    I --> J[In hóa đơn]
    J --> K[Kết thúc]
```

### 3.2 Quy trình Thanh toán Công nợ
```mermaid
graph TD
    A[Chọn Bill Trạng thái Debt/Partial] --> B[Nhập số tiền thanh toán]
    B --> C[Tạo Payment Record]
    C --> D[Cập nhật số tiền đã trả vào Bill]
    D --> E{Còn nợ?}
    E -- Có --> F[Trạng thái: Partial]
    E -- Không --> G[Trạng thái: Paid]
    F --> H[Lưu & Kết thúc]
    G --> H
```

### 3.3 Quy trình Nhập kho
```mermaid
graph TD
    A[Chọn/Tạo nhà cung cấp] --> B[Chọn Nguyên liệu/Sản phẩm]
    B --> C[Nhập Số lượng & Đơn giá]
    C --> D[Lưu ImportReceipt + ImportReceiptItems]
    D --> E[Cộng Inventory.quantity]
    E --> F[Cập nhật Product/Material.stock]
    F --> G[Refresh màn hình liên quan]
```

### 3.4 Quy trình Hủy một phần phiếu nhập
```mermaid
graph TD
    A[Mở chi tiết phiếu nhập] --> B[Chọn Hủy một phần]
    B --> C[Chọn item và số lượng hủy]
    C --> D{Số lượng hủy hợp lệ?}
    D -- Không --> E[Hiển thị lỗi validation]
    D -- Có --> F[Trừ Inventory.quantity]
    F --> G[Cập nhật Product/Material.stock]
    G --> H[Cập nhật số lượng còn lại trên ImportReceiptItems]
    H --> I{Tất cả item = 0?}
    I -- Có --> J[Status = cancelled]
    I -- Không --> K[Status = partial_cancelled]
    J --> L[Ghi lịch sử hủy]
    K --> L
```

---

## 4. Thiết kế Form chi tiết

### 4.1 Form Tạo Bill (Order Form)
| Field | Type | Required | Validate | Description |
| :--- | :--- | :--- | :--- | :--- |
| Customer Name | Text | No | - | Tên khách để theo dõi nợ. Để trống = "Khách lẻ" (chỉ được "Đã trả") |
| Phone Number | Number | No | - | Số điện thoại khách hàng (tùy chọn). Dùng để gộp nhóm công nợ và gợi ý khách |
| Product Selection | Grid/Search | Yes | isActive = true | Chỉ hiện SP đang bán |
| Quantity | Number | Yes | > 0 | Mặc định là 1 |
| Unit Price | Number | Yes | >= 0 | Lấy từ giá bán mặc định |
| Discount Type | Select | Yes | VND / % | Loại giảm giá |
| Discount Value | Number | No | <= Total / 100% | Ràng buộc giá trị giảm |
| Payment Status | Select | Yes | Paid/Partial/Debt | Trạng thái thanh toán |
| Paid Amount | Number | Yes | >= 0 | Khách có thể trả dư (tiền thừa) |

### 4.2 Form Quản lý Công thức (Recipe Form)
| Field | Type | Required | Validate | Description |
| :--- | :--- | :--- | :--- | :--- |
| Target Product | Text | Yes | Read-only | Hiển thị thông tin sản phẩm đang cấu thực |
| Material List | Table | Yes | >= 1 item | Danh sách các nguyên liệu cấu thành |
| Search Material | Search | No | - | Tìm kiếm nhanh nguyên liệu theo tên/mã |
| Quantity per Unit| Number | Yes | > 0 | Lượng tiêu hao cho 1 đơn vị SP |
| Unit | Text | Yes | - | Lấy từ đơn vị gốc của nguyên liệu hoặc nhập mới |
| SKU Display | Text | No | - | Hiển thị SKU của nguyên liệu để đối soát |

---

## 5. Logic & Validation Chi tiết

### 5.1 Logic Trừ Kho (Pseudo-code cho Dev)
```javascript
function processOrder(orderItems) {
  db.transaction(() => {
    for (let item of orderItems) {
      const recipe = db.query("SELECT * FROM recipes WHERE product_id = ?", item.product_id);
      
      if (recipe) {
        const materials = db.query("SELECT * FROM recipe_items WHERE recipe_id = ?", recipe.id);
        for (let mat of materials) {
          const requiredQty = mat.quantity * item.qty;
          const currentStock = db.query("SELECT quantity FROM inventory WHERE material_id = ?", mat.material_id);
          
          if (currentStock < requiredQty) {
            throw new Error(`Không đủ nguyên liệu: ${mat.name}. Hiện có: ${currentStock}, Cần: ${requiredQty}`);
          }
          
          db.execute("UPDATE inventory SET quantity = quantity - ? WHERE material_id = ?", [requiredQty, mat.material_id]);
        }
      }
    }
    // Save Order logic here
  });
}
```

### 5.2 Thông báo (Success/Error)
*   **Error:** "Không đủ nguyên liệu [X] để chế biến [Y]. Vui lòng nhập kho thêm."
*   **Success:** "Hóa đơn #123 đã được tạo và trừ kho thành công."
*   **Validation:** 
    *   Nếu `Paid Amount` < `Total` và `Status` là `Paid` -> Hệ thống tự động chuyển sang `Partial`.
    *   Giảm giá không được vượt quá 100% hoặc tổng giá trị đơn hàng.

### 5.3 Logic Sinh Mã hàng (SKU) Tự động
*   **Mục tiêu:** Giảm thời gian nhập liệu và chuẩn hóa mã.
*   **Quy tắc:**
    *   Tên 1 từ: Lấy 2 ký tự đầu (vd: "Hũ" -> "HU").
    *   Tên >= 2 từ: Lấy ký tự đầu của 2 từ đầu tiên (vd: "Bánh mì" -> "BM").
    *   **Hậu tố:** Thêm số thứ tự tăng dần (01, 02...) để đảm bảo duy nhất.
*   **Trigger:** Tự động sinh khi người dùng nhập xong Tên (mất focus) và ô Mã hàng đang trống.

### 5.4 Kiểm soát Trùng mã (Duplicate SKU)
*   Hệ thống kiểm tra tính duy nhất của SKU trước khi lưu.
*   Nếu trùng: Hiển thị lỗi chi tiết và **tự động focus** vào ô nhập mã để người dùng sửa lại.

### 5.5 Logic Hiển thị & Bán hàng (Stock Control)
*   **Màn hình Bán hàng (POS):** 
    *   Chỉ hiển thị sản phẩm có `isActive = true` VÀ `stock > 0`.
    *   **Chặn bán quá tồn kho:** Không cho phép thêm vào giỏ hàng hoặc tăng số lượng vượt quá số lượng tồn kho thực tế.
    *   Hiển thị số lượng tồn kho ngay trên thẻ sản phẩm để người dùng theo dõi.
*   **Màn hình Quản lý:** Hiển thị tất cả sản phẩm (kể cả SP hết hàng hoặc ngừng bán).

### 5.6 Logic Báo cáo Doanh thu
*   Trong các báo cáo tổng hợp (Summary): Loại trừ các hóa đơn có `orderType = 'debt_collection'` (thu nợ) để tránh tính trùng doanh số. Doanh số chỉ tính trên hóa đơn bán lẻ thực tế.

### 5.7 Logic Đồng bộ tồn kho hiển thị
*   `inventory.quantity` là bảng nghiệp vụ chính cho tồn kho theo item.
*   `products.stock` và `materials.stock` là field denormalized để tối ưu hiển thị tại màn hình danh sách/chỉnh sửa.
*   Mọi thao tác tạo/hủy phiếu nhập phải cập nhật đồng thời `inventory.quantity` và field `stock` tương ứng.
*   Không cho chỉnh tồn kho trực tiếp khi edit sản phẩm; tồn kho phải đi qua luồng nhập kho/hủy nhập kho.

### 5.8 Logic Database Baseline & Self-Healing Migration
*   Trong giai đoạn dev hiện tại, schema DB được nâng cấp dần qua các phiên bản và áp dụng phiên bản `schemaVersion = 13` làm mốc mới nhất (thêm bảng `customers`).
*   Không giữ hoàn toàn các di trú incremental cũ, thay vào đó áp dụng cơ chế **Di trú tự vá lỗi (Self-Healing Migration)** sử dụng truy vấn `PRAGMA table_info` để kiểm tra động các cột nghiệp vụ mới (`cost_price` trên bảng `materials` và `cost_price_at_sale` trên bảng `order_items`). 
*   Nếu các cột này chưa tồn tại trong SQLite, hệ thống tự động thêm cột. Đồng thời, chạy câu lệnh SQL để cập nhật toàn bộ giá trị `NULL` thành `0` cho các nguyên liệu cũ, giải quyết triệt để lỗi `Null check operator` khi ứng dụng truy xuất dữ liệu từ các dòng cũ trên thiết bị/emulator đang cài đặt phiên bản trước.

### 5.9 Logic Tính Giá vốn bình quan gia quyền (Weighted Average Cost - WAC)
*   **Mục đích:** Đảm bảo số liệu lợi nhuận lịch sử luôn chính xác, không bị ảnh hưởng bởi việc thay đổi đơn giá nhập kho sau này.
*   **Công thức WAC khi Nhập kho:**
    ```
    newAvgCost = (currentStock * currentAvgCost + importQty * importCostPrice) / (currentStock + importQty)
    ```
    *   Trường `costPrice` của sản phẩm hoặc nguyên liệu tương ứng sẽ được cập nhật lại theo công thức này mỗi khi phiếu nhập kho được tạo thành công.
*   **Logic Snapshot khi bán hàng:**
    *   Khi hóa đơn được tạo, hệ thống sẽ lưu trữ giá vốn của từng mặt hàng bán ra tại thời điểm đó vào trường `costPriceAtSale` trong bảng chi tiết đơn hàng (`order_items`).
    *   Đối với sản phẩm không yêu cầu công thức (`isRecipeRequired = false`): `costPriceAtSale = product.costPrice`.
    *   Đối với sản phẩm có yêu cầu công thức (`isRecipeRequired = true`): `costPriceAtSale` được tính động tại thời điểm bán bằng tổng của `recipe_item.quantity * material.costPrice` đối với tất cả nguyên liệu trong công thức.

---

## 6. Data Model (Entity Relationship)

| Bảng | Field chính | Ghi chú |
| :--- | :--- | :--- |
| **users** | id, username, password_hash, role | Quản lý truy cập local |
| **products** | id, shopId, name, sku, price, costPrice, unit, description, isRecipeRequired, isActive, stock | Thêm mã SKU, trạng thái và tồn kho hiển thị |
| **materials** | id, shopId, name, sku, costPrice, unit, min_stock_alert, stock | Nguyên liệu đầu vào, thêm giá vốn và tồn kho hiển thị |
| **recipes** | id, product_id, description | Đầu bảng công thức |
| **recipe_items** | id, recipe_id, material_id, quantity | Chi tiết nguyên liệu trong công thức |
| **inventory** | id, item_id, type (material/product), quantity | Bảng tồn kho thực tế |
| **orders** | id, customer_name, customer_phone, total_amount, status, orderType | Thêm loại đơn (sale/debt_collection) |
| **order_items** | id, order_id, product_id, qty, price, subtotal, costPriceAtSale | Chi tiết món trong đơn, thêm giá vốn snapshot lúc bán |
| **customers** | id, shopId, name, phone, note, createdAt, updatedAt | Bảng thông tin khách hàng độc lập; dùng cho ghi chú khách và edit tên/SĐT trong công nợ; phone unique per shop |
| **payments** | id, order_id, amount_paid, payment_date | Lịch sử trả tiền (cho cả nợ) |
| **stock_in** | id, item_id, qty, cost_price, supplier, date | Nhật ký nhập kho |
| **import_receipts** | id, shopId, receiptCode, supplier, note, totalAmount, status, receiptDate | Phiếu nhập kho |
| **import_receipt_items** | id, receiptId, itemId, itemType, quantity, originalQuantity, costPrice, subtotal, unit | Chi tiết phiếu nhập |
| **suppliers** | id, shopId, name, phone, address | Nhà cung cấp |

---

## 7. In hóa đơn (Printing)
*   **Quy tắc mã/số hóa đơn**: Thống nhất dùng định dạng: `HD-` + Ngày tạo hóa đơn (`ddMMyy`) + `-` + ID hóa đơn (bù đủ 5 chữ số). Ví dụ: `HD-170626-00012`.
*   **Nội dung:**
    *   Header: Tên quán, Địa chỉ, Hotline.
    *   Body: Table gồm `Tên món x SL | Thành tiền`.
    *   Footer: Tổng cộng, Giảm giá, Trạng thái (Nợ/Đã trả), Ghi chú (nếu có), Lời cảm ơn.
*   **Ghi chú (Note):**
    *   `Order.note` được truyền vào `Receipt.note` khi build receipt.
    *   Hiển thị giữa phần thanh toán và lời cảm ơn, canh trái với định dạng "Ghi chú: nội dung".
    *   Áp dụng cho: ReceiptPreviewScreen, ReceiptPrintScreen (UI + PDF), LabelPreviewScreen.
*   **Kỹ thuật:** Hỗ trợ xuất file PDF lưu máy và kết nối Bluetooth với máy in nhiệt (khổ 58mm hoặc 80mm).

---

## 8. Non-functional & Tech Suggestion
*   **Offline-first:** Sử dụng **SQLite (Room/Sqflite)** làm database chính. Mọi UI phản hồi dựa trên Local DB.
*   **Performance:** Thời gian query tồn kho và validate recipe < 500ms để không gây lag khi bấm "Lưu".
*   **Security:** Toàn bộ dữ liệu nhạy cảm trên Firebase phải được phân quyền qua Security Rules.
*   **Tech Stack:** 
    *   **Frontend:** Flutter (để build nhanh cho cả Android/iOS/Tablet).
    *   **Backend:** Firebase Auth, Firestore (cho Sync), Cloud Functions (cho Daily Report).
