// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'receipt.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

Receipt _$ReceiptFromJson(Map<String, dynamic> json) {
  return _Receipt.fromJson(json);
}

/// @nodoc
mixin _$Receipt {
  String get storeName => throw _privateConstructorUsedError;
  String? get address => throw _privateConstructorUsedError;
  String? get phone => throw _privateConstructorUsedError;
  String get receiptNumber => throw _privateConstructorUsedError;
  DateTime get dateTime => throw _privateConstructorUsedError;
  String? get customerName => throw _privateConstructorUsedError;
  String? get customerPhone => throw _privateConstructorUsedError;
  List<ReceiptItem> get items => throw _privateConstructorUsedError;
  int get discount => throw _privateConstructorUsedError;
  int get total => throw _privateConstructorUsedError;
  int get paidAmount => throw _privateConstructorUsedError;
  int get remainingDebt => throw _privateConstructorUsedError;
  String get footerMessage => throw _privateConstructorUsedError;
  String? get note => throw _privateConstructorUsedError;
  String? get title => throw _privateConstructorUsedError;
  String? get customerLabel => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ReceiptCopyWith<Receipt> get copyWith => throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReceiptCopyWith<$Res> {
  factory $ReceiptCopyWith(Receipt value, $Res Function(Receipt) then) =
      _$ReceiptCopyWithImpl<$Res, Receipt>;
  @useResult
  $Res call(
      {String storeName,
      String? address,
      String? phone,
      String receiptNumber,
      DateTime dateTime,
      String? customerName,
      String? customerPhone,
      List<ReceiptItem> items,
      int discount,
      int total,
      int paidAmount,
      int remainingDebt,
      String footerMessage,
      String? note,
      String? title,
      String? customerLabel});
}

/// @nodoc
class _$ReceiptCopyWithImpl<$Res, $Val extends Receipt>
    implements $ReceiptCopyWith<$Res> {
  _$ReceiptCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storeName = null,
    Object? address = freezed,
    Object? phone = freezed,
    Object? receiptNumber = null,
    Object? dateTime = null,
    Object? customerName = freezed,
    Object? customerPhone = freezed,
    Object? items = null,
    Object? discount = null,
    Object? total = null,
    Object? paidAmount = null,
    Object? remainingDebt = null,
    Object? footerMessage = null,
    Object? note = freezed,
    Object? title = freezed,
    Object? customerLabel = freezed,
  }) {
    return _then(_value.copyWith(
      storeName: null == storeName
          ? _value.storeName
          : storeName // ignore: cast_nullable_to_non_nullable
              as String,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      phone: freezed == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      receiptNumber: null == receiptNumber
          ? _value.receiptNumber
          : receiptNumber // ignore: cast_nullable_to_non_nullable
              as String,
      dateTime: null == dateTime
          ? _value.dateTime
          : dateTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      customerName: freezed == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String?,
      customerPhone: freezed == customerPhone
          ? _value.customerPhone
          : customerPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      items: null == items
          ? _value.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<ReceiptItem>,
      discount: null == discount
          ? _value.discount
          : discount // ignore: cast_nullable_to_non_nullable
              as int,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      paidAmount: null == paidAmount
          ? _value.paidAmount
          : paidAmount // ignore: cast_nullable_to_non_nullable
              as int,
      remainingDebt: null == remainingDebt
          ? _value.remainingDebt
          : remainingDebt // ignore: cast_nullable_to_non_nullable
              as int,
      footerMessage: null == footerMessage
          ? _value.footerMessage
          : footerMessage // ignore: cast_nullable_to_non_nullable
              as String,
      note: freezed == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      title: freezed == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String?,
      customerLabel: freezed == customerLabel
          ? _value.customerLabel
          : customerLabel // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ReceiptImplCopyWith<$Res> implements $ReceiptCopyWith<$Res> {
  factory _$$ReceiptImplCopyWith(
          _$ReceiptImpl value, $Res Function(_$ReceiptImpl) then) =
      __$$ReceiptImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String storeName,
      String? address,
      String? phone,
      String receiptNumber,
      DateTime dateTime,
      String? customerName,
      String? customerPhone,
      List<ReceiptItem> items,
      int discount,
      int total,
      int paidAmount,
      int remainingDebt,
      String footerMessage,
      String? note,
      String? title,
      String? customerLabel});
}

/// @nodoc
class __$$ReceiptImplCopyWithImpl<$Res>
    extends _$ReceiptCopyWithImpl<$Res, _$ReceiptImpl>
    implements _$$ReceiptImplCopyWith<$Res> {
  __$$ReceiptImplCopyWithImpl(
      _$ReceiptImpl _value, $Res Function(_$ReceiptImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? storeName = null,
    Object? address = freezed,
    Object? phone = freezed,
    Object? receiptNumber = null,
    Object? dateTime = null,
    Object? customerName = freezed,
    Object? customerPhone = freezed,
    Object? items = null,
    Object? discount = null,
    Object? total = null,
    Object? paidAmount = null,
    Object? remainingDebt = null,
    Object? footerMessage = null,
    Object? note = freezed,
    Object? title = freezed,
    Object? customerLabel = freezed,
  }) {
    return _then(_$ReceiptImpl(
      storeName: null == storeName
          ? _value.storeName
          : storeName // ignore: cast_nullable_to_non_nullable
              as String,
      address: freezed == address
          ? _value.address
          : address // ignore: cast_nullable_to_non_nullable
              as String?,
      phone: freezed == phone
          ? _value.phone
          : phone // ignore: cast_nullable_to_non_nullable
              as String?,
      receiptNumber: null == receiptNumber
          ? _value.receiptNumber
          : receiptNumber // ignore: cast_nullable_to_non_nullable
              as String,
      dateTime: null == dateTime
          ? _value.dateTime
          : dateTime // ignore: cast_nullable_to_non_nullable
              as DateTime,
      customerName: freezed == customerName
          ? _value.customerName
          : customerName // ignore: cast_nullable_to_non_nullable
              as String?,
      customerPhone: freezed == customerPhone
          ? _value.customerPhone
          : customerPhone // ignore: cast_nullable_to_non_nullable
              as String?,
      items: null == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<ReceiptItem>,
      discount: null == discount
          ? _value.discount
          : discount // ignore: cast_nullable_to_non_nullable
              as int,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      paidAmount: null == paidAmount
          ? _value.paidAmount
          : paidAmount // ignore: cast_nullable_to_non_nullable
              as int,
      remainingDebt: null == remainingDebt
          ? _value.remainingDebt
          : remainingDebt // ignore: cast_nullable_to_non_nullable
              as int,
      footerMessage: null == footerMessage
          ? _value.footerMessage
          : footerMessage // ignore: cast_nullable_to_non_nullable
              as String,
      note: freezed == note
          ? _value.note
          : note // ignore: cast_nullable_to_non_nullable
              as String?,
      title: freezed == title
          ? _value.title
          : title // ignore: cast_nullable_to_non_nullable
              as String?,
      customerLabel: freezed == customerLabel
          ? _value.customerLabel
          : customerLabel // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ReceiptImpl implements _Receipt {
  const _$ReceiptImpl(
      {required this.storeName,
      this.address,
      this.phone,
      required this.receiptNumber,
      required this.dateTime,
      this.customerName,
      this.customerPhone,
      final List<ReceiptItem> items = const <ReceiptItem>[],
      this.discount = 0,
      required this.total,
      this.paidAmount = 0,
      this.remainingDebt = 0,
      this.footerMessage = 'Cảm ơn quý khách. Hẹn gặp lại!',
      this.note,
      this.title,
      this.customerLabel})
      : _items = items;

  factory _$ReceiptImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReceiptImplFromJson(json);

  @override
  final String storeName;
  @override
  final String? address;
  @override
  final String? phone;
  @override
  final String receiptNumber;
  @override
  final DateTime dateTime;
  @override
  final String? customerName;
  @override
  final String? customerPhone;
  final List<ReceiptItem> _items;
  @override
  @JsonKey()
  List<ReceiptItem> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  @JsonKey()
  final int discount;
  @override
  final int total;
  @override
  @JsonKey()
  final int paidAmount;
  @override
  @JsonKey()
  final int remainingDebt;
  @override
  @JsonKey()
  final String footerMessage;
  @override
  final String? note;
  @override
  final String? title;
  @override
  final String? customerLabel;

  @override
  String toString() {
    return 'Receipt(storeName: $storeName, address: $address, phone: $phone, receiptNumber: $receiptNumber, dateTime: $dateTime, customerName: $customerName, customerPhone: $customerPhone, items: $items, discount: $discount, total: $total, paidAmount: $paidAmount, remainingDebt: $remainingDebt, footerMessage: $footerMessage, note: $note, title: $title, customerLabel: $customerLabel)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReceiptImpl &&
            (identical(other.storeName, storeName) ||
                other.storeName == storeName) &&
            (identical(other.address, address) || other.address == address) &&
            (identical(other.phone, phone) || other.phone == phone) &&
            (identical(other.receiptNumber, receiptNumber) ||
                other.receiptNumber == receiptNumber) &&
            (identical(other.dateTime, dateTime) ||
                other.dateTime == dateTime) &&
            (identical(other.customerName, customerName) ||
                other.customerName == customerName) &&
            (identical(other.customerPhone, customerPhone) ||
                other.customerPhone == customerPhone) &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.discount, discount) ||
                other.discount == discount) &&
            (identical(other.total, total) || other.total == total) &&
            (identical(other.paidAmount, paidAmount) ||
                other.paidAmount == paidAmount) &&
            (identical(other.remainingDebt, remainingDebt) ||
                other.remainingDebt == remainingDebt) &&
            (identical(other.footerMessage, footerMessage) ||
                other.footerMessage == footerMessage) &&
            (identical(other.note, note) || other.note == note) &&
            (identical(other.title, title) || other.title == title) &&
            (identical(other.customerLabel, customerLabel) ||
                other.customerLabel == customerLabel));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType,
      storeName,
      address,
      phone,
      receiptNumber,
      dateTime,
      customerName,
      customerPhone,
      const DeepCollectionEquality().hash(_items),
      discount,
      total,
      paidAmount,
      remainingDebt,
      footerMessage,
      note,
      title,
      customerLabel);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ReceiptImplCopyWith<_$ReceiptImpl> get copyWith =>
      __$$ReceiptImplCopyWithImpl<_$ReceiptImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReceiptImplToJson(
      this,
    );
  }
}

abstract class _Receipt implements Receipt {
  const factory _Receipt(
      {required final String storeName,
      final String? address,
      final String? phone,
      required final String receiptNumber,
      required final DateTime dateTime,
      final String? customerName,
      final String? customerPhone,
      final List<ReceiptItem> items,
      final int discount,
      required final int total,
      final int paidAmount,
      final int remainingDebt,
      final String footerMessage,
      final String? note,
      final String? title,
      final String? customerLabel}) = _$ReceiptImpl;

  factory _Receipt.fromJson(Map<String, dynamic> json) = _$ReceiptImpl.fromJson;

  @override
  String get storeName;
  @override
  String? get address;
  @override
  String? get phone;
  @override
  String get receiptNumber;
  @override
  DateTime get dateTime;
  @override
  String? get customerName;
  @override
  String? get customerPhone;
  @override
  List<ReceiptItem> get items;
  @override
  int get discount;
  @override
  int get total;
  @override
  int get paidAmount;
  @override
  int get remainingDebt;
  @override
  String get footerMessage;
  @override
  String? get note;
  @override
  String? get title;
  @override
  String? get customerLabel;
  @override
  @JsonKey(ignore: true)
  _$$ReceiptImplCopyWith<_$ReceiptImpl> get copyWith =>
      throw _privateConstructorUsedError;
}

ReceiptItem _$ReceiptItemFromJson(Map<String, dynamic> json) {
  return _ReceiptItem.fromJson(json);
}

/// @nodoc
mixin _$ReceiptItem {
  String get productName => throw _privateConstructorUsedError;
  int get quantity => throw _privateConstructorUsedError;
  int get unitPrice => throw _privateConstructorUsedError;
  int get total => throw _privateConstructorUsedError;
  String? get unit => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ReceiptItemCopyWith<ReceiptItem> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ReceiptItemCopyWith<$Res> {
  factory $ReceiptItemCopyWith(
          ReceiptItem value, $Res Function(ReceiptItem) then) =
      _$ReceiptItemCopyWithImpl<$Res, ReceiptItem>;
  @useResult
  $Res call(
      {String productName,
      int quantity,
      int unitPrice,
      int total,
      String? unit});
}

/// @nodoc
class _$ReceiptItemCopyWithImpl<$Res, $Val extends ReceiptItem>
    implements $ReceiptItemCopyWith<$Res> {
  _$ReceiptItemCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? productName = null,
    Object? quantity = null,
    Object? unitPrice = null,
    Object? total = null,
    Object? unit = freezed,
  }) {
    return _then(_value.copyWith(
      productName: null == productName
          ? _value.productName
          : productName // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      unitPrice: null == unitPrice
          ? _value.unitPrice
          : unitPrice // ignore: cast_nullable_to_non_nullable
              as int,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      unit: freezed == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ReceiptItemImplCopyWith<$Res>
    implements $ReceiptItemCopyWith<$Res> {
  factory _$$ReceiptItemImplCopyWith(
          _$ReceiptItemImpl value, $Res Function(_$ReceiptItemImpl) then) =
      __$$ReceiptItemImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {String productName,
      int quantity,
      int unitPrice,
      int total,
      String? unit});
}

/// @nodoc
class __$$ReceiptItemImplCopyWithImpl<$Res>
    extends _$ReceiptItemCopyWithImpl<$Res, _$ReceiptItemImpl>
    implements _$$ReceiptItemImplCopyWith<$Res> {
  __$$ReceiptItemImplCopyWithImpl(
      _$ReceiptItemImpl _value, $Res Function(_$ReceiptItemImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? productName = null,
    Object? quantity = null,
    Object? unitPrice = null,
    Object? total = null,
    Object? unit = freezed,
  }) {
    return _then(_$ReceiptItemImpl(
      productName: null == productName
          ? _value.productName
          : productName // ignore: cast_nullable_to_non_nullable
              as String,
      quantity: null == quantity
          ? _value.quantity
          : quantity // ignore: cast_nullable_to_non_nullable
              as int,
      unitPrice: null == unitPrice
          ? _value.unitPrice
          : unitPrice // ignore: cast_nullable_to_non_nullable
              as int,
      total: null == total
          ? _value.total
          : total // ignore: cast_nullable_to_non_nullable
              as int,
      unit: freezed == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ReceiptItemImpl implements _ReceiptItem {
  const _$ReceiptItemImpl(
      {required this.productName,
      required this.quantity,
      required this.unitPrice,
      required this.total,
      this.unit});

  factory _$ReceiptItemImpl.fromJson(Map<String, dynamic> json) =>
      _$$ReceiptItemImplFromJson(json);

  @override
  final String productName;
  @override
  final int quantity;
  @override
  final int unitPrice;
  @override
  final int total;
  @override
  final String? unit;

  @override
  String toString() {
    return 'ReceiptItem(productName: $productName, quantity: $quantity, unitPrice: $unitPrice, total: $total, unit: $unit)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ReceiptItemImpl &&
            (identical(other.productName, productName) ||
                other.productName == productName) &&
            (identical(other.quantity, quantity) ||
                other.quantity == quantity) &&
            (identical(other.unitPrice, unitPrice) ||
                other.unitPrice == unitPrice) &&
            (identical(other.total, total) || other.total == total) &&
            (identical(other.unit, unit) || other.unit == unit));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode =>
      Object.hash(runtimeType, productName, quantity, unitPrice, total, unit);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ReceiptItemImplCopyWith<_$ReceiptItemImpl> get copyWith =>
      __$$ReceiptItemImplCopyWithImpl<_$ReceiptItemImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ReceiptItemImplToJson(
      this,
    );
  }
}

abstract class _ReceiptItem implements ReceiptItem {
  const factory _ReceiptItem(
      {required final String productName,
      required final int quantity,
      required final int unitPrice,
      required final int total,
      final String? unit}) = _$ReceiptItemImpl;

  factory _ReceiptItem.fromJson(Map<String, dynamic> json) =
      _$ReceiptItemImpl.fromJson;

  @override
  String get productName;
  @override
  int get quantity;
  @override
  int get unitPrice;
  @override
  int get total;
  @override
  String? get unit;
  @override
  @JsonKey(ignore: true)
  _$$ReceiptItemImplCopyWith<_$ReceiptItemImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
