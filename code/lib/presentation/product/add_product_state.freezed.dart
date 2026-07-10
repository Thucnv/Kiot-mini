// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'add_product_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$AddProductState {
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isSaving => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;
  int? get editingProductId => throw _privateConstructorUsedError;
  String? get originalSku => throw _privateConstructorUsedError;
  String? get name => throw _privateConstructorUsedError;
  String? get sku => throw _privateConstructorUsedError;
  int? get groupId => throw _privateConstructorUsedError;
  int? get price => throw _privateConstructorUsedError;
  int? get costPrice => throw _privateConstructorUsedError;
  int? get stock => throw _privateConstructorUsedError;
  String? get unit => throw _privateConstructorUsedError;
  bool get isRecipeRequired => throw _privateConstructorUsedError;
  bool get isActive => throw _privateConstructorUsedError;
  String? get description => throw _privateConstructorUsedError;
  List<String> get imagePaths => throw _privateConstructorUsedError;
  Recipe? get pendingRecipe => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $AddProductStateCopyWith<AddProductState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $AddProductStateCopyWith<$Res> {
  factory $AddProductStateCopyWith(
          AddProductState value, $Res Function(AddProductState) then) =
      _$AddProductStateCopyWithImpl<$Res, AddProductState>;
  @useResult
  $Res call(
      {bool isLoading,
      bool isSaving,
      String? errorMessage,
      int? editingProductId,
      String? originalSku,
      String? name,
      String? sku,
      int? groupId,
      int? price,
      int? costPrice,
      int? stock,
      String? unit,
      bool isRecipeRequired,
      bool isActive,
      String? description,
      List<String> imagePaths,
      Recipe? pendingRecipe});

  $RecipeCopyWith<$Res>? get pendingRecipe;
}

/// @nodoc
class _$AddProductStateCopyWithImpl<$Res, $Val extends AddProductState>
    implements $AddProductStateCopyWith<$Res> {
  _$AddProductStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isSaving = null,
    Object? errorMessage = freezed,
    Object? editingProductId = freezed,
    Object? originalSku = freezed,
    Object? name = freezed,
    Object? sku = freezed,
    Object? groupId = freezed,
    Object? price = freezed,
    Object? costPrice = freezed,
    Object? stock = freezed,
    Object? unit = freezed,
    Object? isRecipeRequired = null,
    Object? isActive = null,
    Object? description = freezed,
    Object? imagePaths = null,
    Object? pendingRecipe = freezed,
  }) {
    return _then(_value.copyWith(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSaving: null == isSaving
          ? _value.isSaving
          : isSaving // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      editingProductId: freezed == editingProductId
          ? _value.editingProductId
          : editingProductId // ignore: cast_nullable_to_non_nullable
              as int?,
      originalSku: freezed == originalSku
          ? _value.originalSku
          : originalSku // ignore: cast_nullable_to_non_nullable
              as String?,
      name: freezed == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      sku: freezed == sku
          ? _value.sku
          : sku // ignore: cast_nullable_to_non_nullable
              as String?,
      groupId: freezed == groupId
          ? _value.groupId
          : groupId // ignore: cast_nullable_to_non_nullable
              as int?,
      price: freezed == price
          ? _value.price
          : price // ignore: cast_nullable_to_non_nullable
              as int?,
      costPrice: freezed == costPrice
          ? _value.costPrice
          : costPrice // ignore: cast_nullable_to_non_nullable
              as int?,
      stock: freezed == stock
          ? _value.stock
          : stock // ignore: cast_nullable_to_non_nullable
              as int?,
      unit: freezed == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String?,
      isRecipeRequired: null == isRecipeRequired
          ? _value.isRecipeRequired
          : isRecipeRequired // ignore: cast_nullable_to_non_nullable
              as bool,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      imagePaths: null == imagePaths
          ? _value.imagePaths
          : imagePaths // ignore: cast_nullable_to_non_nullable
              as List<String>,
      pendingRecipe: freezed == pendingRecipe
          ? _value.pendingRecipe
          : pendingRecipe // ignore: cast_nullable_to_non_nullable
              as Recipe?,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $RecipeCopyWith<$Res>? get pendingRecipe {
    if (_value.pendingRecipe == null) {
      return null;
    }

    return $RecipeCopyWith<$Res>(_value.pendingRecipe!, (value) {
      return _then(_value.copyWith(pendingRecipe: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$AddProductStateImplCopyWith<$Res>
    implements $AddProductStateCopyWith<$Res> {
  factory _$$AddProductStateImplCopyWith(_$AddProductStateImpl value,
          $Res Function(_$AddProductStateImpl) then) =
      __$$AddProductStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isSaving,
      String? errorMessage,
      int? editingProductId,
      String? originalSku,
      String? name,
      String? sku,
      int? groupId,
      int? price,
      int? costPrice,
      int? stock,
      String? unit,
      bool isRecipeRequired,
      bool isActive,
      String? description,
      List<String> imagePaths,
      Recipe? pendingRecipe});

  @override
  $RecipeCopyWith<$Res>? get pendingRecipe;
}

/// @nodoc
class __$$AddProductStateImplCopyWithImpl<$Res>
    extends _$AddProductStateCopyWithImpl<$Res, _$AddProductStateImpl>
    implements _$$AddProductStateImplCopyWith<$Res> {
  __$$AddProductStateImplCopyWithImpl(
      _$AddProductStateImpl _value, $Res Function(_$AddProductStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isSaving = null,
    Object? errorMessage = freezed,
    Object? editingProductId = freezed,
    Object? originalSku = freezed,
    Object? name = freezed,
    Object? sku = freezed,
    Object? groupId = freezed,
    Object? price = freezed,
    Object? costPrice = freezed,
    Object? stock = freezed,
    Object? unit = freezed,
    Object? isRecipeRequired = null,
    Object? isActive = null,
    Object? description = freezed,
    Object? imagePaths = null,
    Object? pendingRecipe = freezed,
  }) {
    return _then(_$AddProductStateImpl(
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isSaving: null == isSaving
          ? _value.isSaving
          : isSaving // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      editingProductId: freezed == editingProductId
          ? _value.editingProductId
          : editingProductId // ignore: cast_nullable_to_non_nullable
              as int?,
      originalSku: freezed == originalSku
          ? _value.originalSku
          : originalSku // ignore: cast_nullable_to_non_nullable
              as String?,
      name: freezed == name
          ? _value.name
          : name // ignore: cast_nullable_to_non_nullable
              as String?,
      sku: freezed == sku
          ? _value.sku
          : sku // ignore: cast_nullable_to_non_nullable
              as String?,
      groupId: freezed == groupId
          ? _value.groupId
          : groupId // ignore: cast_nullable_to_non_nullable
              as int?,
      price: freezed == price
          ? _value.price
          : price // ignore: cast_nullable_to_non_nullable
              as int?,
      costPrice: freezed == costPrice
          ? _value.costPrice
          : costPrice // ignore: cast_nullable_to_non_nullable
              as int?,
      stock: freezed == stock
          ? _value.stock
          : stock // ignore: cast_nullable_to_non_nullable
              as int?,
      unit: freezed == unit
          ? _value.unit
          : unit // ignore: cast_nullable_to_non_nullable
              as String?,
      isRecipeRequired: null == isRecipeRequired
          ? _value.isRecipeRequired
          : isRecipeRequired // ignore: cast_nullable_to_non_nullable
              as bool,
      isActive: null == isActive
          ? _value.isActive
          : isActive // ignore: cast_nullable_to_non_nullable
              as bool,
      description: freezed == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String?,
      imagePaths: null == imagePaths
          ? _value._imagePaths
          : imagePaths // ignore: cast_nullable_to_non_nullable
              as List<String>,
      pendingRecipe: freezed == pendingRecipe
          ? _value.pendingRecipe
          : pendingRecipe // ignore: cast_nullable_to_non_nullable
              as Recipe?,
    ));
  }
}

/// @nodoc

class _$AddProductStateImpl extends _AddProductState {
  const _$AddProductStateImpl(
      {this.isLoading = false,
      this.isSaving = false,
      this.errorMessage,
      this.editingProductId,
      this.originalSku,
      this.name,
      this.sku,
      this.groupId,
      this.price,
      this.costPrice,
      this.stock,
      this.unit,
      this.isRecipeRequired = false,
      this.isActive = true,
      this.description,
      final List<String> imagePaths = const [],
      this.pendingRecipe})
      : _imagePaths = imagePaths,
        super._();

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isSaving;
  @override
  final String? errorMessage;
  @override
  final int? editingProductId;
  @override
  final String? originalSku;
  @override
  final String? name;
  @override
  final String? sku;
  @override
  final int? groupId;
  @override
  final int? price;
  @override
  final int? costPrice;
  @override
  final int? stock;
  @override
  final String? unit;
  @override
  @JsonKey()
  final bool isRecipeRequired;
  @override
  @JsonKey()
  final bool isActive;
  @override
  final String? description;
  final List<String> _imagePaths;
  @override
  @JsonKey()
  List<String> get imagePaths {
    if (_imagePaths is EqualUnmodifiableListView) return _imagePaths;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_imagePaths);
  }

  @override
  final Recipe? pendingRecipe;

  @override
  String toString() {
    return 'AddProductState(isLoading: $isLoading, isSaving: $isSaving, errorMessage: $errorMessage, editingProductId: $editingProductId, originalSku: $originalSku, name: $name, sku: $sku, groupId: $groupId, price: $price, costPrice: $costPrice, stock: $stock, unit: $unit, isRecipeRequired: $isRecipeRequired, isActive: $isActive, description: $description, imagePaths: $imagePaths, pendingRecipe: $pendingRecipe)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$AddProductStateImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isSaving, isSaving) ||
                other.isSaving == isSaving) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.editingProductId, editingProductId) ||
                other.editingProductId == editingProductId) &&
            (identical(other.originalSku, originalSku) ||
                other.originalSku == originalSku) &&
            (identical(other.name, name) || other.name == name) &&
            (identical(other.sku, sku) || other.sku == sku) &&
            (identical(other.groupId, groupId) || other.groupId == groupId) &&
            (identical(other.price, price) || other.price == price) &&
            (identical(other.costPrice, costPrice) ||
                other.costPrice == costPrice) &&
            (identical(other.stock, stock) || other.stock == stock) &&
            (identical(other.unit, unit) || other.unit == unit) &&
            (identical(other.isRecipeRequired, isRecipeRequired) ||
                other.isRecipeRequired == isRecipeRequired) &&
            (identical(other.isActive, isActive) ||
                other.isActive == isActive) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality()
                .equals(other._imagePaths, _imagePaths) &&
            (identical(other.pendingRecipe, pendingRecipe) ||
                other.pendingRecipe == pendingRecipe));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isSaving,
      errorMessage,
      editingProductId,
      originalSku,
      name,
      sku,
      groupId,
      price,
      costPrice,
      stock,
      unit,
      isRecipeRequired,
      isActive,
      description,
      const DeepCollectionEquality().hash(_imagePaths),
      pendingRecipe);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$AddProductStateImplCopyWith<_$AddProductStateImpl> get copyWith =>
      __$$AddProductStateImplCopyWithImpl<_$AddProductStateImpl>(
          this, _$identity);
}

abstract class _AddProductState extends AddProductState {
  const factory _AddProductState(
      {final bool isLoading,
      final bool isSaving,
      final String? errorMessage,
      final int? editingProductId,
      final String? originalSku,
      final String? name,
      final String? sku,
      final int? groupId,
      final int? price,
      final int? costPrice,
      final int? stock,
      final String? unit,
      final bool isRecipeRequired,
      final bool isActive,
      final String? description,
      final List<String> imagePaths,
      final Recipe? pendingRecipe}) = _$AddProductStateImpl;
  const _AddProductState._() : super._();

  @override
  bool get isLoading;
  @override
  bool get isSaving;
  @override
  String? get errorMessage;
  @override
  int? get editingProductId;
  @override
  String? get originalSku;
  @override
  String? get name;
  @override
  String? get sku;
  @override
  int? get groupId;
  @override
  int? get price;
  @override
  int? get costPrice;
  @override
  int? get stock;
  @override
  String? get unit;
  @override
  bool get isRecipeRequired;
  @override
  bool get isActive;
  @override
  String? get description;
  @override
  List<String> get imagePaths;
  @override
  Recipe? get pendingRecipe;
  @override
  @JsonKey(ignore: true)
  _$$AddProductStateImplCopyWith<_$AddProductStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
