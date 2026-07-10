# Project: KiotPro POS
Mobile POS (F&B/Retail) - Offline-first.

## Tech Stack
- **Frontend**: Flutter (Android/iOS/Tablet)
- **State Management**: Riverpod (`StateNotifierProvider`, `flutter_riverpod`)
- **Local Database**: Drift (SQLite) -> `AppDatabase`
- **Code Gen**: Freezed, json_serializable, riverpod_generator, drift_dev
- **Authentication**: Firebase Auth (Email/Password)
- **Backend Sync**: Firestore, Cloud Functions
- **Backup**: Supabase Storage (Encrypted file upload)

## Commands
- Run code generator:
  ```bash
  dart run build_runner build --delete-conflicting-outputs
  ```

## Folder Structure
- `lib/core/`: Utils, failures, encrypt helpers.
- `lib/data/`:
  - `datasources/local/`: Drift DB class (`database.dart`), provider, seed_data.
  - `repositories/`: Repository implementations (`*RepositoryImpl`).
  - `di/`: Dependency injection configs.
- `lib/domain/`:
  - `entities/`: Freezed models (Product, Material, Order, Recipe, etc.).
  - `repositories/`: Abstract repositories.
  - `usecases/`: Application business logic.
- `lib/presentation/`:
  - `auth/`: Login/Register UI & AuthNotifier/AuthState.
  - `pos/`: Order list, cart, payment UI. `order_detail_screen.dart` (new order), `past_order_detail_screen.dart` (history).
  - `printer/`: Receipt preview, label preview, print flow.
  - `product/`, `product_group/`, `material/`, `recipe/`, `profile/`.
- `lib/main.dart`: App entry point.

## UI Notes
- Order detail screens display product image (from `imagePaths`) and unit after price/quantity
- Receipt preview displays order note if present
