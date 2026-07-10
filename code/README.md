# KiotPro POS - Offline-first POS & Inventory Management System

A production-ready Point of Sale (POS) and inventory management system built with Flutter, featuring offline-first architecture and automatic inventory deduction based on recipes (BOM).

## 🏗️ Architecture

This project follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/                 # Core utilities and shared components
│   ├── failures/         # Failure types for error handling
│   └── utils/            # Utility functions (Either, CurrencyFormatter)
├── data/                 # Data layer
│   ├── datasources/      # Local database (Drift/SQLite)
│   ├── di/               # Dependency injection (Riverpod)
│   └── repositories/     # Repository implementations
├── domain/               # Domain layer
│   ├── entities/         # Business entities
│   ├── repositories/     # Repository interfaces
│   └── usecases/         # Business logic use cases
└── presentation/         # Presentation layer
    └── pos/              # POS screen with state management
```

## 🚀 Tech Stack

- **Framework**: Flutter 3.0+
- **State Management**: Riverpod 2.4+
- **Database**: Drift (SQLite) for offline storage
- **Cloud Sync**: Firebase Firestore (planned)
- **Code Generation**: Freezed, Riverpod Generator, Drift Dev
- **UI**: Google Fonts (Inter), Material Design 3

## 📦 Installation

1. **Install dependencies**:
```bash
flutter pub get
```

2. **Run code generation**:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

3. **Run the app**:
```bash
flutter run
```

## 🎯 Features

### ✅ Implemented

- **POS Screen**: 2-column layout optimized for tablets
- **Product Management**: Search, filter, and add products to cart
- **Cart Management**: Add/remove items, adjust quantities
- **Payment Processing**: Support for paid, partial, and debt payments
- **Recipe/BOM System**: Automatic inventory deduction based on product recipes
- **Material Management UI**: Full CRUD and list view for raw materials
- **Recipe Management UI**: Integrated recipe builder with material search and SKU tracking
- **Recipe Summary Preview**: Quick view of ingredients on the product details page
- **Inventory Validation**: Blocks orders if insufficient materials
- **Order Rollback**: Automatic rollback if inventory deduction fails
- **Automatic SKU Generation**: Intelligent SKU generation for products and materials
- **Compact UI Design**: Space-efficient layout optimized for mobile and tablets
- **Vietnamese Phone Validation**: Supports local phone number formats
- **Seed Data**: Pre-populated with sample products, materials, and recipes
- **Offline-First**: All data stored locally in SQLite

### 🚧 Planned

- Firebase Firestore sync
- Order history
- Customer management
- Receipt printing
- Barcode scanning

## 📊 Database Schema

### Tables

- **orders**: Order information
- **order_items**: Order line items
- **products**: Product catalog
- **materials**: Raw materials inventory
- **inventory**: Current stock levels
- **recipes**: Product recipes (BOM)
- **recipe_items**: Recipe material components
- **payments**: Payment records
- **stock_in**: Stock entry records

## 🔑 Key Concepts

### Recipe/BOM Logic

When an order is processed:

1. Validate recipe availability for all products
2. Check if sufficient materials exist in inventory
3. Create the order in a transaction
4. Deduct materials based on recipe quantities
5. Rollback order if deduction fails

Example:
```
Order: 2x Cà phê sữa đá
Recipe: 20g coffee + 30ml condensed milk + 1 bag per cup
Deduction: 40g coffee + 60ml condensed milk + 2 bags
```

### Error Handling

All operations return `Either<Failure, T>` for functional error handling:

- `DatabaseFailure`: Database operation errors
- `ValidationFailure`: Input validation errors
- `InventoryFailure`: Insufficient inventory errors
- `NetworkFailure`: Network sync errors

## 🧪 Testing

The app includes seed data for testing:

**Products**:
- Cà phê đen đá (25,000đ)
- Cà phê sữa đá (30,000đ)
- Trà sữa trân châu (35,000đ)
- Bánh mì kẹp thịt (20,000đ)
- Nước suối (10,000đ)

**Materials**:
- Cà phê rang xay
- Sữa đặc
- Sữa tươi
- Đường
- Trà lá
- Túi nilon

## 📝 Development

### Adding a New Use Case

1. Create the use case in `domain/usecases/`
2. Add a provider in `data/di/injection_container.dart`
3. Use it in the presentation layer

### Adding a New Repository

1. Define interface in `domain/repositories/`
2. Implement in `data/repositories/`
3. Add provider in `data/di/injection_container.dart`

### Running Code Generation

After modifying entities, repositories, or providers:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

## 🎨 UI Design

The UI follows the KiotViet design system:
- **Primary Color**: #0070D2 (Blue)
- **Success Color**: #1B6D24 (Green)
- **Warning Color**: #ED6C02 (Orange)
- **Error Color**: #BA1A1A (Red)
- **Font**: Inter
- **Layout**: 2-column POS layout optimized for tablets

## 🔄 Code Review Summary

### Issues Fixed During Development

1. **Transaction Rollback**: Added order rollback when inventory deduction fails
2. **Validation Logic**: Fixed nested fold() error propagation
3. **Controller Sync**: Moved controller listeners to initState to prevent cursor jumping
4. **Phone Validation**: Improved regex to handle Vietnamese phone formats with spaces/dashes
5. **Product Data**: Fixed missing product names in order items by joining with products table
6. **Currency Formatting**: Extracted to utility class for reusability

## 📄 License

This project is proprietary software.

## 👥 Team

- **Senior Mobile Engineer**: Architecture & Implementation
- **AI Code Reviewer (Codex)**: Code review & refactoring
  Xóa data seed nguyên liệu để tránh lỗi migration DB