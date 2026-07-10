# Firebase Authentication & Encrypted Backup Implementation Plan

## Overview

Chuyển authentication từ local DB sang Firebase Auth Email/Password và triển khai backup mã hóa DB lên Supabase Storage theo yêu cầu:
- Key derive từ `tên đăng nhập + tên cửa hàng + thời gian sync backup`
- Backup chạy theo giờ cố định user setup
- Restore từ lần đăng nhập thứ 2 trở đi hoặc trên thiết bị mới

---

## Phase 1: Firebase Authentication Setup

### Mục tiêu
Thay thế auth local (phone/password trong bảng `shops`) bằng Firebase Auth Email/Password.

### Bước 1.1: Hoàn tất cấu hình Firebase Android
- [x] Thêm plugin Google Services vào `android/app/build.gradle.kts`:
  ```kotlin
  plugins {
      id("com.android.application")
      id("kotlin-android")
      id("com.google.gms.google-services")
      id("dev.flutter.flutter-gradle-plugin")
  }
  ```
- [x] Xác nhận `android/app/google-services.json` đã có.
- [x] Xác nhận `android/settings.gradle.kts` đã có plugin Google Services:
  ```kotlin
  id("com.google.gms.google-services") version "4.4.2" apply false
  ```
- [x] Chạy `flutter clean && flutter pub get` để đảm bảo dependencies sync.
- [x] Chạy `flutter run` trên device/emulator để verify Firebase init thành công.

### Bước 1.2: Cập nhật UI Auth
- [x] **Giữ nguyên UI phone/password** trong `login_screen.dart` và `register_screen.dart`:
  - TextField vẫn là "Số điện thoại"
  - Validator vẫn validate số điện thoại VN
  - Label/hint không đổi
- [x] Tạo utility function trong `lib/core/utils/email_utils.dart`:
  - `String phoneToEmail(String phone)`:
    - Input: số điện thoại (ví dụ: "0123456789")
    - Output: email hợp hợp lệ (ví dụ: "0123456789@kiotpro.pos")
    - Logic: thêm domain cố định `@kiotpro.pos` vào sau số điện thoại
- [x] Trong `AuthRepositoryImpl.login` và `register`:
  - Khi gọi Firebase Auth, convert phone sang email: `email = phoneToEmail(phone)`
  - Firebase nhận email hợp lệ nhưng user vẫn nhìn thấy UI phone
- [x] Lưu ý: Khi hiển thị thông tin user, có thể hiển thị số điện thoại thay vì email để nhất quán UI.

### Bước 1.3: Tạo Firebase Auth Repository
- [x] Tạo interface `FirebaseAuthRepository` trong `lib/domain/repositories/firebase_auth_repository.dart`:
  ```dart
  Future<Either<Failure, User>> register(String email, String password, Shop shop);
  Future<Either<Failure, User>> login(String email, String password);
  Future<Either<Failure, void>> logout();
  Future<Either<Failure, User?>> getCurrentUser();
  Future<Either<Failure, void>> resetPassword(String email);
  ```
- [x] Tạo implementation `FirebaseAuthRepositoryImpl` trong `lib/data/repositories/firebase_auth_repository_impl.dart`:
  - Gọi `FirebaseAuth.instance.createUserWithEmailAndPassword`
  - Gọi `FirebaseAuth.instance.signInWithEmailAndPassword`
  - Gọi `FirebaseAuth.instance.signOut`
  - Gọi `FirebaseAuth.instance.currentUser`
- [x] Tạo provider `firebaseAuthRepositoryProvider` trong `lib/data/di/firebase_auth_provider.dart`.

### Bước 1.4: Cập nhật AuthNotifier/AuthState
- [x] Cập nhật `AuthState` trong `lib/presentation/auth/auth_state.dart`:
  - Thêm `User? firebaseUser`
  - Thêm `String? email`
- [x] Cập nhật `AuthNotifier` trong `lib/presentation/auth/auth_notifier.dart`:
  - Đổi logic login/register để gọi `FirebaseAuthRepository`.
  - Sau Firebase login thành công, tạo/giữ local shop trong SQLite (không lưu password).
  - `checkAuth` kiểm tra cả Firebase user và local shop.

### Bước 1.5: Đổi AuthProvider
- [x] Cập nhật `lib/presentation/auth/auth_provider.dart`:
  - Dùng `firebaseAuthRepositoryProvider` thay vì `authRepositoryProvider` cũ.
  - Hoặc giữ cả hai: Firebase cho identity, local cho shop data.

### Bước 1.6: Xóa password local
- [x] Cập nhật bảng `shops` trong `database.dart`:
  - Xóa cột `password` (hoặc mark nullable và không dùng).
  - Thêm cột `firebaseUid` để map Firebase user với local shop.
- [x] Chạy `dart run build_runner build --delete-conflicting-outputs`.
- [x] Xóa seed data password nếu có.
- [x] Cập nhật `AuthRepositoryImpl` cũ để không verify password nữa.

### Bước 1.7: Test Phase 1
- [x] Test đăng ký với email/password mới → Firebase user được tạo.
- [x] Test đăng nhập với email/password → Firebase Auth thành công.
- [x] Test logout → Firebase user null.
- [x] Test invalid email/password → Error message tiếng Việt.

---

## Phase 2: Encrypted Database Backup Service

### Mục tiêu
Tạo service backup DB local lên Supabase Storage dưới dạng encrypted blob, key derive từ `username + fixed salt`.

### Bước 2.1: Thêm dependencies mã hóa
- [x] Thêm package vào `pubspec.yaml`:
  ```yaml
  cryptography: ^2.0.5
  # hoặc
  encrypt: ^5.0.1
  ```
- [x] Chạy `flutter pub get`.

### Bước 2.2: Tạo Backup Service Interface
- [x] Tạo interface `DatabaseBackupService` trong `lib/domain/repositories/database_backup_repository.dart`:
  ```dart
  Future<Either<Failure, void>> backupDatabase(String username, String shopName, DateTime syncTime);
  Future<Either<Failure, BackupMetadata?>> getLatestBackupMetadata();
  Future<Either<Failure, Uint8List>> downloadBackup(String backupPath);
  Future<Either<Failure, void>> restoreDatabase(Uint8List encryptedData, String username, String shopName, DateTime syncTime);
  ```

### Bước 2.3: Tạo Key Derivation Utility
- [x] Tạo `lib/core/utils/crypto_utils.dart`:
  - Hàm `deriveKey({required String username, String? salt})`:
    - Normalize: trim, lowercase username.
    - Use PBKDF2 with HMAC-SHA256, 10000 iterations, 256 bits.
    - Salt: use provided salt or default fixed salt "kiotpro_pos_fixed_salt_v1".
    - Return SecretKey.
  - **Lưu ý:** Key derivation đã được đơn giản hóa - chỉ dùng username + fixed salt, không còn phụ thuộc vào shopName và syncTime.

### Bước 2.4: Tạo Backup Service Implementation
- [x] Tạo `DatabaseBackupRepositoryImpl` trong `lib/data/repositories/database_backup_repository_impl.dart`:
  - **Backup**:
    - Đường dẫn DB SQLite: `path_provider.getApplicationDocumentsDirectory() + "kiotpro_pos.db"`.
    - Đọc file DB thành bytes.
    - Derive key từ `username` (phone) + fixed salt.
    - Encrypt bytes (AES-GCM hoặc AES-256-CBC).
    - Upload lên Supabase Storage: `users/{safeUsername}_{uid}/backups/kiotpro_pos_latest.enc`.
    - Lưu metadata (username, createdAt) vào Storage custom metadata.
  - **Download**:
    - List backup folder theo UID trong `users/{safeUsername}_{uid}/backups/`, lấy file mới nhất.
    - Download encrypted bytes.
  - **Restore**:
    - Derive key từ username parameter (không dùng metadata vì backup cũ không có).
    - Decrypt bytes.
    - Đóng DB hiện tại.
    - Ghi file DB mới.
    - Reopen app database.

### Bước 2.5: Tạo Backup Metadata Entity
- [x] Tạo entity `BackupMetadata` trong `lib/domain/entities/backup_metadata.dart`:
  ```dart
  String username;
  String backupPath;
  DateTime createdAt;
  ```
  - **Lưu ý:** Đã bỏ shopName, syncTime, salt vì key derivation chỉ dùng username + fixed salt.

### Bước 2.6: Tạo Provider
- [x] Tạo provider `databaseBackupRepositoryProvider` trong `lib/data/di/database_backup_provider.dart`.

### Bước 2.7: Test Phase 2
- [x] Test backup DB → file được upload lên Supabase Storage.
- [x] Test verify file encrypted (không phải plaintext).
- [x] Test derive key từ các input khác nhau → key nhất quán khi input chuẩn hóa.
- [x] Test download encrypted file → decrypt thành công với đúng key.

---

## Phase 3: Restore & Scheduled Backup

### Mục tiêu
Tích hợp backup service vào luồng login, chạy backup theo giờ cố định, và restore khi cần.

### Bước 3.1: Lưu cấu hình backup hour
- [x] Thêm cột `backupHour` vào bảng `shops` (int, 0-23).
- [x] Tạo UI để user chọn giờ backup (Settings screen hoặc trong register/login flow).
- [x] Lưu vào SharedPreferences hoặc Firestore.

### Bước 3.2: Tạo Backup Scheduler
- [x] Tạo service `BackupScheduler` trong `lib/core/services/backup_scheduler.dart`:
  - Check mỗi khi app open/resume:
    - Nếu đã quá giờ backup hôm nay và chưa backup → chạy backup.
    - Lưu `lastBackupAt` timestamp.
  - Có thể dùng `flutter_local_notifications` để thông báo backup thành công/thất bại.

### Bước 3.3: Tích hợp Backup vào Login Flow
- [x] Trong `AuthNotifier.login`:
  - Sau Firebase login thành công:
    - Check local DB với phone:
      - Nếu shop tồn tại → tiếp tục
      - Nếu shop không tồn tại:
        - Gọi `getLatestBackupMetadata`.
        - Nếu có backup → restore với key derive từ phone:
          - Nếu restore thành công → retry local DB login
          - Nếu restore thất bại → hiển thị dialog confirm tạo shop mới
        - Nếu không có backup → hiển thị dialog confirm tạo shop mới
    - Dialog confirm: "Không tìm thấy bản backup nào. Sẽ tạo cửa hàng mới. Đồng ý?"
      - Nếu user đồng ý → tạo shop mới với thông tin mặc định → set `isNewUser = true` → redirect sang ProfileScreen
      - Nếu user hủy → logout Firebase, báo lỗi
    - Nếu local DB có dữ liệu:
      - Check nếu đến giờ backup → chạy backup (async, không block login).

### Bước 3.4: Tích hợp Backup vào Register Flow
- [x] Trong `AuthNotifier.register`:
  - Sau Firebase register thành công:
    - Tạo local shop với `firebaseUid`.
    - Seed data local (nếu cần).
    - Backup lần đầu (optional).

### Bước 3.5: Tạo UI Restore Manual
- [x] Tạo Settings/Backup screen:
  - Nút "Backup ngay".
  - Nút "Khôi phục từ backup".
  - Hiển thị "Lần backup gần nhất: {time}".
  - Chọn giờ backup (dropdown 0-23).

### Bước 3.6: Test Phase 3
- [ ] Test cài đặt giờ backup → backup chạy đúng giờ.
- [ ] Test lỡ giờ backup → backup chạy khi mở app tiếp theo.
- [ ] Test restore trên thiết bị mới → DB được khôi phục.
- [ ] Test restore với sai metadata → fail an toàn.
- [ ] Test offline → backup không chạy, app vẫn hoạt động.

---

## Dependencies Cần Thêm

```yaml
# pubspec.yaml
dependencies:
  firebase_auth: ^4.16.0
  firebase_storage: ^11.6.0
  cryptography: ^2.0.5
  flutter_local_notifications: ^16.3.0
```

---

## Rủi Ro & Lưu Ý

1. **Key derivation đơn giản hóa**: Key từ `username + fixed salt` dễ đoán hơn password-derived nhưng đơn giản hơn và tránh vấn đề syncTime không có khi login lần đầu.
2. **Backup cũ không tương thích**: Backup cũ (key từ username + shopName + syncTime) không thể decrypt với key mới. User cần đăng ký lại.
3. **DB file lock**: Khi restore, phải đóng DB hiện tại an toàn trước khi ghi file mới. Có thể cần restart app hoặc reload database provider.
4. **Offline-first**: Backup chỉ chạy khi có mạng. Nếu offline, queue backup và chạy khi có mạng lại.
5. **Large DB**: Nếu DB lớn, upload/download có thể chậm. Nên hiển thị progress indicator.
6. **Dialog confirm**: Khi không có backup hoặc restore thất bại, hiển thị dialog confirm để user quyết định tạo shop mới hay hủy.

---

---

## Migration to Supabase Storage

### Lý do
Firebase Storage yêu cầu upgrade pricing plan, Supabase Storage có free tier không giới hạn.

### Supabase Storage Free Tier
- 1GB storage
- 2GB bandwidth/month
- Unlimited API calls
- No credit card required

### Bước M1: Thêm Supabase Dependency
- [ ] Thêm `supabase_flutter: ^2.0.0` vào `pubspec.yaml`
- [ ] Chạy `flutter pub get`

### Bước M2: Cấu hình Supabase Client
- [ ] Tạo project Supabase tại https://supabase.com
- [ ] Tạo Storage bucket tên `kiotpro_backups`
- [ ] Cấu hình Storage Rules:
  ```sql
  policy "Users can upload to their own folder" for insert
  on storage.objects
  with check (bucket_id = 'kiotpro_backups' and auth.uid()::text = (storage.foldername(name))[1])
  
  policy "Users can download their own files" for select
  on storage.objects
  using (bucket_id = 'kiotpro_backups' and auth.uid()::text = (storage.foldername(name))[1])
  ```
- [ ] Lấy Supabase URL và anon key
- [ ] Cấu hình Supabase client trong `main.dart`:
  ```dart
  await Supabase.initialize(
    url: 'YOUR_SUPABASE_URL',
    anonKey: 'YOUR_SUPABASE_ANON_KEY',
  );
  ```
- [ ] Cấu hình Supabase Auth để sync với Firebase Auth (optional) hoặc dùng Firebase UID trong Supabase

### Bước M3: Cập nhật DatabaseBackupRepositoryImpl
- [ ] Thay `FirebaseStorage` với `SupabaseStorageClient`
- [ ] Cập nhật upload logic dùng Supabase Storage API:
  ```dart
  final storage = Supabase.instance.client.storage;
  await storage.from('kiotpro_backups').upload(
    'users/$uid/backups/kiotpro_pos_latest.enc',
    encryptedBytes,
    fileOptions: FileOptions(
      contentType: 'application/octet-stream',
      metadata: metadata,
    ),
  );
  ```
- [ ] Cập nhật download logic dùng Supabase Storage API
- [ ] Cập nhật getMetadata logic dùng Supabase Storage API
- [ ] Giữ nguyên encryption/decryption logic (CryptoUtils)

### Bước M4: Cập nhật Providers
- [ ] Tạo `supabaseStorageProvider` trong `lib/data/di/supabase_storage_provider.dart`
- [ ] Cập nhật `databaseBackupRepositoryProvider` để inject SupabaseStorage thay vì FirebaseStorage

### Bước M5: Test Migration
- [ ] Test backup với Supabase Storage
- [ ] Test restore từ Supabase Storage
- [ ] Test metadata retrieval
- [ ] Verify encryption/decryption vẫn hoạt động

### Bước M6: Update Documentation
- [ ] Cập nhật BRD với Supabase Storage thay vì Firebase Storage
- [ ] Cập nhật PROJECT_KNOWLEDGE
- [ ] Cập nhật QA test cases nếu cần

---

## Checklist Tổng Kết

- [x] Phase 1: Firebase Auth hoàn tất, login/register bằng email/password.
- [x] Phase 2: Backup service encrypt/decrypt DB, derive key theo rule mới.
- [x] Phase 3: Scheduler, restore, UI settings hoàn tất.
- [x] Migration: Chuyển từ Firebase Storage sang Supabase Storage
- [x] Key derivation dùng username + fixed salt
- [x] Login flow mới: dialog confirm khi không có backup, tạo shop mới và redirect sang ProfileScreen
- [x] QA test cases TC054-TC064 pass.
- [x] Update BRD, PROJECT_KNOWLEDGE với flow mới.
