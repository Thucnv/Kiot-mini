# Superpowers Review - Toàn bộ mã nguồn dự án

Đánh giá tổng thể cấu trúc và chất lượng mã nguồn dựa trên các file cốt lõi của ứng dụng Flutter/Drift.

## Blockers

### [B01] Khóa quyền quản trị Supabase (`service_role` key) bị để lộ trong mã nguồn ứng dụng
- **Tệp tin**: [main.dart](file:///Users/thucnguyen/Documents/Work/book/kiot/code/lib/main.dart#L16)
- **Chi tiết**: Trong lệnh khởi tạo `Supabase.initialize`, tham số `anonKey` thực chất đang sử dụng mã JWT tương ứng với quyền `service_role` thay vì quyền `anon`.
- **Hậu quả**: Khóa `service_role` có quyền lực tuyệt đối để vượt qua mọi quy tắc Row Level Security (RLS) trên cơ sở dữ liệu. Bất kỳ ai dịch ngược mã nguồn ứng dụng đều có thể trích xuất khóa này và thực hiện mọi hành vi đọc, sửa, xóa bất hợp pháp trên toàn bộ database của dự án.
- **Giải pháp đề xuất**: Thay thế khóa này bằng khóa công khai `anon` (public anon key) được cung cấp trong trang quản trị Supabase.

---

## Majors

### [M01] Cách xử lý di chuyển cơ sở dữ liệu (Database Migration) sử dụng PRAGMA động dễ xảy ra lỗi
- **Tệp tin**: [database.dart](file:///Users/thucnguyen/Documents/Work/book/kiot/code/lib/data/datasources/local/database.dart#L269-L279)
- **Chi tiết**: Trong phương thức `onUpgrade`, mã nguồn sử dụng lệnh truy vấn PRAGMA `customSelect("PRAGMA table_info(...)")` để kiểm tra sự tồn tại của cột trước khi thêm mới. Cách tiếp cận này có thể chạy chậm hoặc gặp lỗi bất đồng bộ/khóa DB nếu cấu trúc bảng thay đổi trong lúc chạy nhiều phiên bản nâng cấp tuần tự.
- **Giải pháp đề xuất**: Sử dụng cơ chế quản lý schema phiên bản nghiêm ngặt của Drift (`migrator.addColumn`) được phân chia rõ ràng theo từng phiên bản cụ thể thay vì kiểm tra động thời gian chạy.

---

## Minors

### [Min01] Giá trị mặc định được viết cứng (Hardcoded) bằng tiếng Việt trong cơ sở dữ liệu
- **Tệp tin**: [database.dart](file:///Users/thucnguyen/Documents/Work/book/kiot/code/lib/data/datasources/local/database.dart#L40)
- **Chi tiết**: Cột `paymentMethod` trong bảng `Orders` có giá trị mặc định được thiết lập trực tiếp là `'Tiền mặt'`.
- **Hậu quả**: Việc viết cứng ngôn ngữ trực tiếp vào schema DB sẽ gây khó khăn nếu ứng dụng mở rộng hỗ trợ đa ngôn ngữ (Localization) sau này.
- **Giải pháp đề xuất**: Sử dụng mã định danh phương thức thanh toán dạng enum hoặc chuỗi ASCII tiêu chuẩn (như `'cash'`, `'transfer'`) và thực hiện hiển thị ngôn ngữ ở tầng UI.

---

## Nits

### [N01] Cấu trúc tệp tin khởi chạy `main.dart` chứa quá nhiều logic cấu hình giao diện
- **Tệp tin**: [main.dart](file:///Users/thucnguyen/Documents/Work/book/kiot/code/lib/main.dart#L45-L78)
- **Chi tiết**: Tệp khởi chạy chính chứa cả các định nghĩa về theme giao diện (`ThemeData`) và logic phân luồng màn hình chính (`_getHomeScreen`).
- **Giải pháp đề xuất**: Tách phần cấu hình ThemeData sang một lớp chuyên biệt (ví dụ `app_theme.dart`) và chuyển đổi logic Router sử dụng một thư viện định tuyến (như `go_router` hoặc tách biệt phần điều hướng).

---

## Summary + Next Actions

### Tổng kết đánh giá:
- **1 Blocker**: Cực kỳ nghiêm trọng liên quan đến bảo mật (Rò rỉ khóa Supabase `service_role`). Cần được sửa chữa ngay lập tức trước khi phân phối ứng dụng.
- **1 Major**: Cần tối ưu hóa lại cơ chế Migration của SQLite/Drift để tránh lỗi phân mảnh cơ sở dữ liệu trên thiết bị người dùng.
- **1 Minor**: Chuẩn hóa lại các chuỗi hardcoded trong DB.
- **1 Nit**: Tái cấu trúc nhẹ tệp tin `main.dart`.

### Hành động tiếp theo đề xuất:
1. Tạo khóa `anon` mới trên Supabase và cập nhật lại tệp `main.dart`.
2. Kiểm tra lại và phân vùng lại mã di chuyển DB (Migration) trong `database.dart`.
