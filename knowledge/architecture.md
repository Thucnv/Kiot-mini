# Architecture & Database Schema

## 1. Directory Layout
Clean Architecture: `core` -> `domain` -> `data` -> `presentation`.

## 2. State & Data Flow
- Presentation layer uses Riverpod Providers.
- Repositories abstract SQLite DB operations.
- AppDatabase (Drift) serves as the local primary source of truth.

## 3. Database Schema (Drift)
- **Shops**: Shop metadata, sync configuration.
- **Users**: Local credentials.
- **Products**: `id`, `shopId`, `name`, `sku`, `price`, `costPrice`, `unit`, `description`, `isActive`, `isRecipeRequired`, `groupId`, `stock`.
- **Materials**: `id`, `shopId`, `name`, `sku` (UNIQUE), `unit`, `minStockAlert`, `stock`.
- **Inventory**: `id`, `shopId`, `itemId`, `itemType` (`material`|`product`), `quantity`, `minStockAlert`.
- **Recipes**: `id`, `productId`, `description`.
- **RecipeItems**: `recipeId`, `materialId`, `quantity`, `unit`.
- **Orders**: `id`, `shopId`, `customerName`, `customerPhone`, `totalAmount`, `discount`, `discountType`, `paymentStatus`, `paidAmount`, `remainingAmount`, `orderType` (`sale`|`debt_collection`), `parentOrderId`, `paymentMethod`, `isSynced`.
- **OrderItems**: `orderId`, `productId`, `quantity`, `unitPrice`, `subtotal`.
- **ImportReceipts**: `id`, `shopId`, `receiptCode`, `supplier`, `note`, `totalAmount`, `status`, `receiptDate`.
- **ImportReceiptItems**: `id`, `receiptId`, `itemId`, `itemType`, `quantity`, `originalQuantity`, `costPrice`, `subtotal`, `unit`.
- **Suppliers**: `id`, `shopId`, `name`, `phone`, `address`.

## 4. Auth & Backup Flow
- **Firebase Auth**: Verifies identity (email/password). Shop data remains in local DB.
- **Encrypted Backups**:
  - Saved daily on Supabase Storage: `users/{safeUsername}_{uid}/backups/kiotpro_pos_latest.enc`.
  - Key derivation: `CryptoUtils.deriveKey(username)` -> lowercase + trim username, PBKDF2-HMAC-SHA256 with salt `kiotpro_pos_fixed_salt_v1` (256-bit key).
  - Database is encrypted client-side before upload.
- **First-login Sync**: If local DB is empty on login:
  1. Check Supabase for backup.
  2. If found, decrypt with key derived from user identifier (username/phone) and overwrite local database.
  3. If not found/fails, prompt to create a new shop.
