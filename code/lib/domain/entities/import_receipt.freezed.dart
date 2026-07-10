// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'import_receipt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ImportReceipt _$ImportReceiptFromJson(Map<String, dynamic> json) {
  return _ImportReceipt.fromJson(json);
}

/// @nodoc
mixin _$ImportReceipt {
  int get id => throw _privateConstructorUsedError;
  int? get shopId => throw _privateConstructorUsedError;
  String get receiptCode => throw _privateConstructorUsedError;
  String? get supplier => throw _privateConstructorUsedError;
  String? get note => throw _privateConstructorUsedError;
  int get totalAmount => throw _privateConstructorUsedError;
  String get status => throw _privateConstructorUsedError;
  DateTime get receiptDate => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;
  List<ImportReceiptItem> get items => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ImportReceiptCopyWith<ImportReceipt> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ImportReceiptCopyWith<$Res> {
  factory $ImportReceiptCopyWith(
          ImportReceipt value, $Res Function(ImportReceipt) then) =
      _$ImportReceiptCopyWithImpl<$Res, ImportReceipt>;
  @useResult
  $Res call(
      {int id,
      int? shopId,
      String receiptCode,
      String? supplier,
      String? note,
      int totalAmount,
      String status,
      DateTime receiptDate,
      DateTime createdAt,
      DateTime updatedAt,
      List<ImportReceiptItem> items});
}

/// @nodoc
class _$ImportReceiptCopyWithImpl<$Res, $Val extends ImportReceipt>
    implements $ImportReceiptCopyWith<$Res> {
  _$ImportReceiptCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? shopId = freezed,
    Object? receiptCode = null,
    Object? supplier = freezed,
    Object? note = freezed,
    Object? totalAmount = null,
    Object? status = null,
    Object? receiptDate = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? items = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      shopId: freezed == shopId
          ? _value.shopId
          : shopId // ignore: cast_nullable_to_non_nullable
              as int?,
      receiptCode: null == receiptCode
          ? _value.receiptCode
          : receiptCode // ignore: cast_nullable_to_non_nullable
              as String,
      supplier: freezed == supplier
          ? _value.supplier
          : supplier // ignore: cast_nullable_to_non_nullable
              as String?,
      note: freezed == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      totalAmount: null == totalAmount
          ? _value.totalAmount
          : totalAmount // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      receiptDate: null == receiptDate
          ? _value.receiptDate
          : receiptDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      items: null == items
          ? _value.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<ImportReceiptItem>,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ImportReceiptImplCopyWith<$Res>
    implements $ImportReceiptCopyWith<$Res> {
  factory _$$ImportReceiptImplCopyWith(
          _$ImportReceiptImpl value, $Res Function(_$ImportReceiptImpl) then) =
      __$$ImportReceiptImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      int? shopId,
      String receiptCode,
      String? supplier,
      String? note,
      int totalAmount,
      String status,
      DateTime receiptDate,
      DateTime createdAt,
      DateTime updatedAt,
      List<ImportReceiptItem> items});
}

/// @nodoc
class __$$ImportReceiptImplCopyWithImpl<$Res>
    extends _$ImportReceiptCopyWithImpl<$Res, _$ImportReceiptImpl>
    implements _$$ImportReceiptImplCopyWith<$Res> {
  __$$ImportReceiptImplCopyWithImpl(
      _$ImportReceiptImpl _value, $Res Function(_$ImportReceiptImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? shopId = freezed,
    Object? receiptCode = null,
    Object? supplier = freezed,
    Object? note = freezed,
    Object? totalAmount = null,
    Object? status = null,
    Object? receiptDate = null,
    Object? createdAt = null,
    Object? updatedAt = null,
    Object? items = null,
  }) {
    return _then(_$ImportReceiptImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      shopId: freezed == shopId
          ? _value.shopId
          : shopId // ignore: cast_nullable_to_non_nullable
              as int?,
      receiptCode: null == receiptCode
          ? _value.receiptCode
          : receiptCode // ignore: cast_nullable_to_non_nullable
              as String,
      supplier: freezed == supplier
          ? _value.supplier
          : supplier // ignore: cast_nullable_to_non_nullable
              as String?,
      note: freezed == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      totalAmount: null == totalAmount
          ? _value.totalAmount
          : totalAmount // ignore: cast_nullable_to_non_nullable
              as int,
      status: null == status
          ? _value.status
          : status // ignore: cast_nullable_to_non_nullable
              as String,
      receiptDate: null == receiptDate
          ? _value.receiptDate
          : receiptDate // ignore: cast_nullable_to_non_nullable
              as DateTime,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      items: null == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<ImportReceiptItem>,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ImportReceiptImpl implements _ImportReceipt {
  const _$ImportReceiptImpl(
      {required this.id,
      this.shopId,
      required this.receiptCode,
      this.supplier,
      this.note,
      this.totalAmount = 0,
      this.status = 'completed',
      required this.receiptDate,
      required this.createdAt,
      required this.updatedAt,
      final List<ImportReceiptItem> items = const []})
      : _items = items;

  factory _$ImportReceiptImpl.fromJson(Map<String, dynamic> json) =>
      _$$ImportReceiptImplFromJson(json);

  @override
  final int id;
  @override
  final int? shopId;
  @override
  final String receiptCode;
  @override
  final String? supplier;
  @override
  final String? note;
  @override
  @JsonKey()
  final int totalAmount;
  @override
  @JsonKey()
  final String status;
  @override
  final DateTime receiptDate;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;
  final List<ImportReceiptItem> _items;
  @override
  @JsonKey()
  List<ImportReceiptItem> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  String toString() {
    return 'ImportReceipt(id: $id, shopId: $shopId, receiptCode: $receiptCode, supplier: $supplier, note: $note, totalAmount: $totalAmount, status: $status, receiptDate: $receiptDate, createdAt: $createdAt, updatedAt: $updatedAt, items: $items)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ImportReceiptImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.shopId, shopId) || other.shopId == shopId) &&
            (identical(other.receiptCode, receiptCode) ||
                other.receiptCode == receiptCode) &&
            (identical(other.supplier, supplier) ||
                other.supplier == supplier) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.totalAmount, totalAmount) ||
                other.totalAmount == totalAmount) &&
            (identical(other.status, status) || other.status == status) &&
            (identical(other.receiptDate, receiptDate) ||
                other.receiptDate == receiptDate) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt) &&
            const DeepCollectionEquality().equals(other._items, _items));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      shopId,
      receiptCode,
      supplier,
      note,
      totalAmount,
      status,
      receiptDate,
      createdAt,
      updatedAt,
      const DeepCollectionEquality().hash(_items));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ImportReceiptImplCopyWith<_$ImportReceiptImpl> get copyWith =>
      __$$ImportReceiptImplCopyWithImpl<_$ImportReceiptImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ImportReceiptImplToJson(
      this,
    );
  }
}

abstract class _ImportReceipt implements ImportReceipt {
  const factory _ImportReceipt(
      {required final int id,
      final int? shopId,
      required final String receiptCode,
      final String? supplier,
      final String? note,
      final int totalAmount,
      final String status,
      required final DateTime receiptDate,
      required final DateTime createdAt,
      required final DateTime updatedAt,
      final List<ImportReceiptItem> items}) = _$ImportReceiptImpl;

  factory _ImportReceipt.fromJson(Map<String, dynamic> json) =
      _$ImportReceiptImpl.fromJson;

  @override
  int get id;
  @override
  int? get shopId;
  @override
  String get receiptCode;
  @override
  String? get supplier;
  @override
  String? get note;
  @override
  int get totalAmount;
  @override
  String get status;
  @override
  DateTime get receiptDate;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  List<ImportReceiptItem> get items;
  @override
  @JsonKey(ignore: true)
  _$$ImportReceiptImplCopyWith<_$ImportReceiptImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ImportReceiptItem _$ImportReceiptItemFromJson(Map<String, dynamic> json) {
  return _ImportReceiptItem.fromJson(json);
}

/// @nodoc
mixin _$ImportReceiptItem {
  int get id => throw _privateConstructorUsedError;
  int get receiptId => throw _privateConstructorUsedError;
  int get itemId => throw _privateConstructorUsedError;
  String get itemType => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  int get originalQuantity => throw _privateConstructorUsedError;
  int get costPrice => throw _privateConstructorUsedError;
  int get subtotal => throw _privateConstructorUsedError;
  String get unit => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  String? get itemName => throw _privateConstructorUsedError;
  String? get itemSku => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ImportReceiptItemCopyWith<ImportReceiptItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ImportReceiptItemCopyWith<$Res> {
  factory $ImportReceiptItemCopyWith(
          ImportReceiptItem value, $Res Function(ImportReceiptItem) then) =
      _$ImportReceiptItemCopyWithImpl<$Res, ImportReceiptItem>;
  @useResult
  $Res call(
      {int id,
      int receiptId,
      int itemId,
      String itemType,
      int quantity,
      int originalQuantity,
      int costPrice,
      int subtotal,
      String unit,
      DateTime createdAt,
      String? itemName,
      String? itemSku});
}

/// @nodoc
class _$ImportReceiptItemCopyWithImpl<$Res, $Val extends ImportReceiptItem>
    implements $ImportReceiptItemCopyWith<$Res> {
  _$ImportReceiptItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? receiptId = null,
    Object? itemId = null,
    Object? itemType = null,
    Object? quantity = null,
    Object? originalQuantity = null,
    Object? costPrice = null,
    Object? subtotal = null,
    Object? unit = null,
    Object? createdAt = null,
    Object? itemName = freezed,
    Object? itemSku = freezed,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      receiptId: null == receiptId
          ? _value.receiptId
          : receiptId // ignore: cast_nullable_to_non_nullable
              as int,
      itemId: null == itemId
          ? _value.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as int,
      itemType: null == itemType
          ? _value.itemType
          : itemType // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      originalQuantity: null == originalQuantity
          ? _value.originalQuantity
          : originalQuantity // ignore: cast_nullable_to_non_nullable
              as int,
      costPrice: null == costPrice
          ? _value.costPrice
          : costPrice // ignore: cast_nullable_to_non_nullable
              as int,
      subtotal: null == subtotal
          ? _value.subtotal
          : subtotal // ignore: cast_nullable_to_non_nullable
              as int,
      unit: null == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      itemName: freezed == itemName
          ? _value.itemName
          : itemName // ignore: cast_nullable_to_non_nullable
              as String?,
      itemSku: freezed == itemSku
          ? _value.itemSku
          : itemSku // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ImportReceiptItemImplCopyWith<$Res>
    implements $ImportReceiptItemCopyWith<$Res> {
  factory _$$ImportReceiptItemImplCopyWith(_$ImportReceiptItemImpl value,
          $Res Function(_$ImportReceiptItemImpl) then) =
      __$$ImportReceiptItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      int receiptId,
      int itemId,
      String itemType,
      int quantity,
      int originalQuantity,
      int costPrice,
      int subtotal,
      String unit,
      DateTime createdAt,
      String? itemName,
      String? itemSku});
}

/// @nodoc
class __$$ImportReceiptItemImplCopyWithImpl<$Res>
    extends _$ImportReceiptItemCopyWithImpl<$Res, _$ImportReceiptItemImpl>
    implements _$$ImportReceiptItemImplCopyWith<$Res> {
  __$$ImportReceiptItemImplCopyWithImpl(_$ImportReceiptItemImpl _value,
      $Res Function(_$ImportReceiptItemImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? receiptId = null,
    Object? itemId = null,
    Object? itemType = null,
    Object? quantity = null,
    Object? originalQuantity = null,
    Object? costPrice = null,
    Object? subtotal = null,
    Object? unit = null,
    Object? createdAt = null,
    Object? itemName = freezed,
    Object? itemSku = freezed,
  }) {
    return _then(_$ImportReceiptItemImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      receiptId: null == receiptId
          ? _value.receiptId
          : receiptId // ignore: cast_nullable_to_non_nullable
              as int,
      itemId: null == itemId
          ? _value.itemId
          : itemId // ignore: cast_nullable_to_non_nullable
              as int,
      itemType: null == itemType
          ? _value.itemType
          : itemType // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      originalQuantity: null == originalQuantity
          ? _value.originalQuantity
          : originalQuantity // ignore: cast_nullable_to_non_nullable
              as int,
      costPrice: null == costPrice
          ? _value.costPrice
          : costPrice // ignore: cast_nullable_to_non_nullable
              as int,
      subtotal: null == subtotal
          ? _value.subtotal
          : subtotal // ignore: cast_nullable_to_non_nullable
              as int,
      unit: null == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      itemName: freezed == itemName
          ? _value.itemName
          : itemName // ignore: cast_nullable_to_non_nullable
              as String?,
      itemSku: freezed == itemSku
          ? _value.itemSku
          : itemSku // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ImportReceiptItemImpl implements _ImportReceiptItem {
  const _$ImportReceiptItemImpl(
      {required this.id,
      required this.receiptId,
      required this.itemId,
      required this.itemType,
      required this.quantity,
      required this.originalQuantity,
      required this.costPrice,
      required this.subtotal,
      required this.unit,
      required this.createdAt,
      this.itemName,
      this.itemSku});

  factory _$ImportReceiptItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$ImportReceiptItemImplFromJson(json);

  @override
  final int id;
  @override
  final int receiptId;
  @override
  final int itemId;
  @override
  final String itemType;
  @override
  final int quantity;
  @override
  final int originalQuantity;
  @override
  final int costPrice;
  @override
  final int subtotal;
  @override
  final String unit;
  @override
  final DateTime createdAt;
  @override
  final String? itemName;
  @override
  final String? itemSku;

  @override
  String toString() {
    return 'ImportReceiptItem(id: $id, receiptId: $receiptId, itemId: $itemId, itemType: $itemType, quantity: $quantity, originalQuantity: $originalQuantity, costPrice: $costPrice, subtotal: $subtotal, unit: $unit, createdAt: $createdAt, itemName: $itemName, itemSku: $itemSku)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ImportReceiptItemImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.receiptId, receiptId) ||
                other.receiptId == receiptId) &&
            (identical(other.itemId, itemId) || other.itemId == itemId) &&
            (identical(other.itemType, itemType) ||
                other.itemType == itemType) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.originalQuantity, originalQuantity) ||
                other.originalQuantity == originalQuantity) &&
            (identical(other.costPrice, costPrice) ||
                other.costPrice == costPrice) &&
            (identical(other.subtotal, subtotal) ||
                other.subtotal == subtotal) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.itemName, itemName) ||
                other.itemName == itemName) &&
            (identical(other.itemSku, itemSku) || other.itemSku == itemSku));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      id,
      receiptId,
      itemId,
      itemType,
      quantity,
      originalQuantity,
      costPrice,
      subtotal,
      unit,
      createdAt,
      itemName,
      itemSku);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ImportReceiptItemImplCopyWith<_$ImportReceiptItemImpl> get copyWith =>
      __$$ImportReceiptItemImplCopyWithImpl<_$ImportReceiptItemImpl>(
          this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ImportReceiptItemImplToJson(
      this,
    );
  }
}

abstract class _ImportReceiptItem implements ImportReceiptItem {
  const factory _ImportReceiptItem(
      {required final int id,
      required final int receiptId,
      required final int itemId,
      required final String itemType,
      required final int quantity,
      required final int originalQuantity,
      required final int costPrice,
      required final int subtotal,
      required final String unit,
      required final DateTime createdAt,
      final String? itemName,
      final String? itemSku}) = _$ImportReceiptItemImpl;

  factory _ImportReceiptItem.fromJson(Map<String, dynamic> json) =
      _$ImportReceiptItemImpl.fromJson;

  @override
  int get id;
  @override
  int get receiptId;
  @override
  int get itemId;
  @override
  String get itemType;
  @override
  int get quantity;
  @override
  int get originalQuantity;
  @override
  int get costPrice;
  @override
  int get subtotal;
  @override
  String get unit;
  @override
  DateTime get createdAt;
  @override
  String? get itemName;
  @override
  String? get itemSku;
  @override
  @JsonKey(ignore: true)
  _$$ImportReceiptItemImplCopyWith<_$ImportReceiptItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
