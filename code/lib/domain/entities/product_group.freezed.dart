// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_group.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

ProductGroup _$ProductGroupFromJson(Map<String, dynamic> json) {
  return _ProductGroup.fromJson(json);
}

/// @nodoc
mixin _$ProductGroup {
  int get id => throw _privateConstructorUsedError;
  String get name => throw _privateConstructorUsedError;
  int get shopId => throw _privateConstructorUsedError;
  int get productCount => throw _privateConstructorUsedError;
  DateTime get createdAt => throw _privateConstructorUsedError;
  DateTime get updatedAt => throw _privateConstructorUsedError;

  Map<String, dynamic> toJson() => throw _privateConstructorUsedError;
  @JsonKey(ignore: true)
  $ProductGroupCopyWith<ProductGroup> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProductGroupCopyWith<$Res> {
  factory $ProductGroupCopyWith(
          ProductGroup value, $Res Function(ProductGroup) then) =
      _$ProductGroupCopyWithImpl<$Res, ProductGroup>;
  @useResult
  $Res call(
      {int id,
      String name,
      int shopId,
      int productCount,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class _$ProductGroupCopyWithImpl<$Res, $Val extends ProductGroup>
    implements $ProductGroupCopyWith<$Res> {
  _$ProductGroupCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? shopId = null,
    Object? productCount = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_value.copyWith(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      shopId: null == shopId
          ? _value.shopId
          : shopId // ignore: cast_nullable_to_non_nullable
              as int,
      productCount: null == productCount
          ? _value.productCount
          : productCount // ignore: cast_nullable_to_non_nullable
              as int,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ProductGroupImplCopyWith<$Res>
    implements $ProductGroupCopyWith<$Res> {
  factory _$$ProductGroupImplCopyWith(
          _$ProductGroupImpl value, $Res Function(_$ProductGroupImpl) then) =
      __$$ProductGroupImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {int id,
      String name,
      int shopId,
      int productCount,
      DateTime createdAt,
      DateTime updatedAt});
}

/// @nodoc
class __$$ProductGroupImplCopyWithImpl<$Res>
    extends _$ProductGroupCopyWithImpl<$Res, _$ProductGroupImpl>
    implements _$$ProductGroupImplCopyWith<$Res> {
  __$$ProductGroupImplCopyWithImpl(
      _$ProductGroupImpl _value, $Res Function(_$ProductGroupImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? id = null,
    Object? name = null,
    Object? shopId = null,
    Object? productCount = null,
    Object? createdAt = null,
    Object? updatedAt = null,
  }) {
    return _then(_$ProductGroupImpl(
      id: null == id
          ? _value.id
          : id // ignore: cast_nullable_to_non_nullable
              as int,
      name: null == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String,
      shopId: null == shopId
          ? _value.shopId
          : shopId // ignore: cast_nullable_to_non_nullable
              as int,
      productCount: null == productCount
          ? _value.productCount
          : productCount // ignore: cast_nullable_to_non_nullable
              as int,
      createdAt: null == createdAt
          ? _value.createdAt
          : createdAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
      updatedAt: null == updatedAt
          ? _value.updatedAt
          : updatedAt // ignore: cast_nullable_to_non_nullable
              as DateTime,
    ));
  }
}

/// @nodoc
@JsonSerializable()
class _$ProductGroupImpl implements _ProductGroup {
  const _$ProductGroupImpl(
      {required this.id,
      required this.name,
      required this.shopId,
      this.productCount = 0,
      required this.createdAt,
      required this.updatedAt});

  factory _$ProductGroupImpl.fromJson(Map<String, dynamic> json) =>
      _$$ProductGroupImplFromJson(json);

  @override
  final int id;
  @override
  final String name;
  @override
  final int shopId;
  @override
  @JsonKey()
  final int productCount;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  @override
  String toString() {
    return 'ProductGroup(id: $id, name: $name, shopId: $shopId, productCount: $productCount, createdAt: $createdAt, updatedAt: $updatedAt)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProductGroupImpl &&
            (identical(other.id, id) || other.id == id) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.shopId, shopId) || other.shopId == shopId) &&
            (identical(other.productCount, productCount) ||
                other.productCount == productCount) &&
            (identical(other.createdAt, createdAt) ||
                other.createdAt == createdAt) &&
            (identical(other.updatedAt, updatedAt) ||
                other.updatedAt == updatedAt));
  }

  @JsonKey(ignore: true)
  @override
  int get hashCode => Object.hash(
      runtimeType, id, name, shopId, productCount, createdAt, updatedAt);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ProductGroupImplCopyWith<_$ProductGroupImpl> get copyWith =>
      __$$ProductGroupImplCopyWithImpl<_$ProductGroupImpl>(this, _$identity);

  @override
  Map<String, dynamic> toJson() {
    return _$$ProductGroupImplToJson(
      this,
    );
  }
}

abstract class _ProductGroup implements ProductGroup {
  const factory _ProductGroup(
      {required final int id,
      required final String name,
      required final int shopId,
      final int productCount,
      required final DateTime createdAt,
      required final DateTime updatedAt}) = _$ProductGroupImpl;

  factory _ProductGroup.fromJson(Map<String, dynamic> json) =
      _$ProductGroupImpl.fromJson;

  @override
  int get id;
  @override
  String get name;
  @override
  int get shopId;
  @override
  int get productCount;
  @override
  DateTime get createdAt;
  @override
  DateTime get updatedAt;
  @override
  @JsonKey(ignore: true)
  _$$ProductGroupImplCopyWith<_$ProductGroupImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
