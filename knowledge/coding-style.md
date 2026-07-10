# Coding Style & Rules

## 1. General Rules
- Do not write comments in code unless explicitly requested.
- Maintain formatting. Always run `dart run build_runner build` after modifying entities or database models.

## 2. API & Riverpod Usage
- **Active Shop**: Fetch via `ref.watch(authNotifierProvider).currentShop?.id`.
- **Database Access**: Fetch via `ref.watch(appDatabaseProvider)`. Do not access via AuthState.
- **Local Authentication**: Never store or verify plaintext passwords in local DB. Defer to Firebase Auth.

## 3. Data & Class Handling
- **Entity Collision**: Use `import 'package:kiotpro_pos/domain/entities/product.dart' as ent` to avoid conflicts between Flutter's `Material` widgets and `ent.Material` entity.
- **Error Messages**: Write in Vietnamese (e.g., `"Mã SKU đã tồn tại"`, `"Không đủ nguyên liệu..."`).

## 4. SKU Auto-generation Logic
- **Rules**:
  - Name is 1 word -> First 2 characters. E.g., `"Hũ"` -> `"HU"`.
  - Name is >= 2 words -> First letter of the first 2 words. E.g., `"Bánh mì"` -> `"BM"`.
  - Append counter suffix (`01`, `02`, etc.) to resolve duplicates.
- **Trigger**: Automatically run when the name field loses focus (blur) and the SKU field is empty.
