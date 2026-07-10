# Kế hoạch triển khai: Quản lý Công nợ, Thanh toán Công nợ, Báo cáo

**Ngày lập:** 03/07/2026
**Trạng thái:** Chờ review

---

## 1. Vị trí trong Navigation (đã chốt)

Giữ nguyên 4 tab hiện tại của bottom nav (`pos_screen.dart` → `_buildProductsBottomNavigation()`), thêm **tab thứ 5 "Thêm"**:

```
Bán hàng | Hóa đơn | Sản phẩm | Kho | Thêm
```

Tab **"Thêm"** là màn hình menu (list tile) dẫn tới:
- **Công nợ** (`DebtOverviewScreen` - mới)
- **Báo cáo** (`ReportScreen` - mới, có sub-tab: Doanh thu / Lợi nhuận / Công nợ / Tồn kho)
- (placeholder tương lai: Nhà cung cấp, Cài đặt in...)

`DebtPaymentScreen` hiện tại (theo từng hoá đơn) giữ nguyên, chỉ bổ sung entry point từ `DebtOverviewScreen` (theo khách hàng) → trỏ tới danh sách hoá đơn nợ của khách đó → tái sử dụng `DebtPaymentScreen`.

---

## 2. ⚠️ Root-cause quan trọng nhất cho Báo cáo Lợi nhuận

Đã kiểm tra code, phát hiện lỗ hổng dữ liệu bắt buộc phải xử lý **trước khi** làm report lợi nhuận:

- `Product.costPrice` (`lib/domain/entities/product.dart`) là field **tĩnh, nhập tay** ở `add_product_screen.dart`, KHÔNG được cập nhật tự động khi nhập kho.
- `import_receipt_repository_impl.dart` (dòng ~102-126) khi tạo phiếu nhập chỉ cộng `stock`, **không update `costPrice`**, dù mỗi phiếu nhập có giá nhập khác nhau (giá được phép đổi theo BRD).
- `OrderItem` (`lib/domain/entities/order.dart`, dòng 48-60) chỉ lưu `unitPrice`/`subtotal` (giá bán), **không lưu giá vốn tại thời điểm bán**.

**Hệ quả:** nếu tính lợi nhuận bằng `giá bán - product.costPrice hiện tại`, số liệu sai hoàn toàn cho các đơn hàng quá khứ khi giá vốn đã thay đổi qua nhiều lần nhập kho.

### Giải pháp: Weighted Average Cost (giá vốn bình quân gia quyền - WAC)

Vì nhiều lô nhập với giá khác nhau trộn lẫn trong cùng 1 kho (không tách lô), WAC là phương pháp phù hợp nhất, đơn giản để triển khai (không cần FIFO/theo lô xuất kho):

```
newAvgCost = (currentStock * currentAvgCost + importQty * importCostPrice) / (currentStock + importQty)
```

- Cập nhật `products.costPrice` / `materials.costPrice` mỗi khi tạo phiếu nhập.
- Khi bán hàng, snapshot `costPriceAtSale` vào `OrderItem` ngay tại thời điểm trừ kho → đảm bảo lợi nhuận lịch sử không đổi ngược khi giá vốn sau này thay đổi.
- Khi hủy phiếu nhập một phần: **không** revert avg cost (best-effort, tránh phức tạp hoá — ghi rõ giới hạn này trong BRD).

---

## 3. Phase Plan (đánh dấu tick khi hoàn thành)

### Phase 0 — Data foundation (bắt buộc làm trước, không có UI)
- [ ] Xác nhận/thêm field `costPrice` vào `Material` entity + Drift table `Materials`.
- [ ] Thêm field `costPriceAtSale` (int, nullable) vào `OrderItem` entity + `OrderItems` Drift table.
- [ ] Viết hàm dùng chung `updateWeightedAverageCost()` trong `import_receipt_repository_impl.dart`, gọi khi tạo phiếu nhập (cả product & material).
- [ ] Sửa flow tạo Order (nơi xử lý trừ kho khi lưu đơn) để snapshot `product.costPrice` hiện tại vào `OrderItem.costPriceAtSale`.
- [ ] Với sản phẩm có `isRecipeRequired = true`: giá vốn tại thời điểm bán = tổng (`recipe_item.quantity * material.costPrice hiện tại`), tính runtime lúc bán (không dùng `product.costPrice` tĩnh).
- [ ] Cập nhật `schemaVersion` theo baseline dev (bump thẳng, không cần migration incremental) — có thể xóa app/cài lại để tạo DB mới, không cần xử lý dữ liệu cũ.
- [ ] Unit test: 2 phiếu nhập giá khác nhau → verify avg cost đúng công thức; verify order snapshot đúng costPrice tại thời điểm bán.

### Phase 1 — Công nợ tổng hợp (Debt Management)
- [ ] Tạo `DebtOverviewScreen`: list khách hàng có nợ (group theo `customerName + customerPhone`), hiển thị tổng nợ, số hóa đơn nợ.
- [ ] Query: `orders` where `remainingAmount > 0` and `orderType = 'sale'` (loại `debt_collection`), group theo khách hàng.
- [ ] Tạo `DebtCustomerDetailScreen`: danh sách hoá đơn nợ của 1 khách + nút "Thu nợ" → tái dùng `DebtPaymentScreen`.
- [ ] Filter/sort: theo tên khách, theo mức nợ, theo ngày phát sinh nợ cũ nhất.
- [ ] Thêm route entry trong tab "Thêm".
- [ ] Test: tạo đơn debt/partial → xuất hiện đúng trong overview; thu nợ hết → biến mất khỏi list.

### Phase 2 — Thanh toán công nợ (cải tiến, không xây mới)
- [ ] Bổ sung entry point từ `DebtCustomerDetailScreen` vào `DebtPaymentScreen`.
- [ ] Áp dụng thiết kế Stitch mới cho `DebtPaymentScreen` (nếu design khác UI hiện tại).
- [ ] (Optional) Implement nút "Xem tất cả" lịch sử thu nợ toàn hệ thống (hiện đang là no-op tại `debt_payment_screen.dart` dòng ~262-265).
- [ ] Test: thu nợ một phần nhiều lần cùng 1 hoá đơn, verify `paidAmount` cộng dồn đúng, trạng thái chuyển `partial → fully_collected`.

### Phase 3 — Báo cáo Doanh thu (không phụ thuộc Phase 0)
- [ ] `ReportScreen` với filter khoảng ngày (hôm nay/tuần/tháng/tùy chọn).
- [ ] Tổng doanh thu = sum(`totalAmount`) where `orderType='sale'` (loại debt_collection theo BRD 5.6).
- [ ] Biểu đồ doanh thu theo ngày/tuần (kiểm tra package chart sẵn có trong `pubspec.yaml` trước khi thêm dependency mới).
- [ ] Top sản phẩm bán chạy (group theo `productId`, sum `quantity`).
- [ ] Test: verify tổng khớp với danh sách hoá đơn trong `order_history_screen`.

### Phase 4 — Báo cáo Lợi nhuận (phụ thuộc Phase 0)
- [ ] Công thức mỗi `OrderItem`: `profit = subtotal - (quantity * costPriceAtSale)`.
- [ ] Tổng lợi nhuận kỳ báo cáo = sum(profit) các order `orderType='sale'`.
- [ ] Biên lợi nhuận (%) = tổng lợi nhuận / tổng doanh thu.
- [ ] Lợi nhuận theo từng sản phẩm.
- [ ] Test trọng tâm: bán sản phẩm ở 2 thời điểm với WAC khác nhau (do nhập kho ở giữa) → verify lợi nhuận từng đơn dùng đúng giá vốn tại thời điểm bán, không bị ảnh hưởng bởi giá vốn nhập kho sau đó.

### Phase 5 — Báo cáo Công nợ & Tồn kho (bổ sung trong tab Báo cáo)
- [ ] Báo cáo công nợ: tổng nợ toàn hệ thống, top khách nợ nhiều.
- [ ] Báo cáo tồn kho: giá trị tồn kho = sum(`stock * costPrice`) theo sản phẩm/nguyên liệu, cảnh báo sắp hết hàng (`min_stock_alert`).

### Phase 6 — Cập nhật tài liệu
- [ ] Cập nhật `doc/BRD_POS_Inventory_OfflineFirst.md` mục 2.4 (Công nợ) và thêm mục mới 2.8 (Báo cáo), bổ sung logic WAC vào mục 5.
- [ ] Cập nhật `code/QA_TEST_CASES.md` với test case mới.
- [ ] Cập nhật `doc/PROJECT_KNOWLEDGE.md`.

---

## 4. Câu hỏi đã chốt

1. **Material chưa có `costPrice`** — xác nhận qua code: entity `Material` (`lib/domain/entities/product.dart` dòng 32-46) và Drift table `Materials` (`lib/data/datasources/local/database.dart` dòng 52-62) không có field này. → Cần thêm mới ở Phase 0.
2. **Không cần hạn nợ (due date)** — chỉ theo dõi số tiền còn nợ.
3. **Không quan tâm dữ liệu lịch sử** — app đang trong giai đoạn phát triển, các đơn hàng hiện tại chỉ là dữ liệu test. Baseline schema có thể bump thẳng (theo BRD 5.8), không cần xử lý backfill/migration cho đơn cũ, không cần đánh dấu "dữ liệu trước nâng cấp" trong báo cáo.
