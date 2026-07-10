// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'recipe_form_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$RecipeFormState {
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isSaving => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;
  Recipe? get recipe => throw _privateConstructorUsedError;
  Product? get targetProduct => throw _privateConstructorUsedError;
  List<RecipeItem> get items => throw _privateConstructorUsedError;
  String? get recipeCode => throw _privateConstructorUsedError;
  String get description => throw _privateConstructorUsedError;
  List<Material> get availableMaterials => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $RecipeFormStateCopyWith<RecipeFormState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $RecipeFormStateCopyWith<$Res> {
  factory $RecipeFormStateCopyWith(
          RecipeFormState value, $Res Function(RecipeFormState) then) =
      _$RecipeFormStateCopyWithImpl<$Res, RecipeFormState>;
  @useResult
  $Res call(
      {bool isLoading,
      bool isSaving,
      String? errorMessage,
      Recipe? recipe,
      Product? targetProduct,
      List<RecipeItem> items,
      String? recipeCode,
      String description,
      List<Material> availableMaterials});

  $RecipeCopyWith<$Res>? get recipe;
  $ProductCopyWith<$Res>? get targetProduct;
}

/// @nodoc
class _$RecipeFormStateCopyWithImpl<$Res, $Val extends RecipeFormState>
    implements $RecipeFormStateCopyWith<$Res> {
  _$RecipeFormStateCopyWithImpl(this._value, this._then);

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
    Object? recipe = freezed,
    Object? targetProduct = freezed,
    Object? items = null,
    Object? recipeCode = freezed,
    Object? description = null,
    Object? availableMaterials = null,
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
      recipe: freezed == recipe
          ? _value.recipe
          : recipe // ignore: cast_nullable_to_non_nullable
              as Recipe?,
      targetProduct: freezed == targetProduct
          ? _value.targetProduct
          : targetProduct // ignore: cast_nullable_to_non_nullable
              as Product?,
      items: null == items
          ? _value.items
          : items // ignore: cast_nullable_to_non_nullable
              as List<RecipeItem>,
      recipeCode: freezed == recipeCode
          ? _value.recipeCode
          : recipeCode // ignore: cast_nullable_to_non_nullable
              as String?,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      availableMaterials: null == availableMaterials
          ? _value.availableMaterials
          : availableMaterials // ignore: cast_nullable_to_non_nullable
              as List<Material>,
    ) as $Val);
  }

  @override
  @pragma('vm:prefer-inline')
  $RecipeCopyWith<$Res>? get recipe {
    if (_value.recipe == null) {
      return null;
    }

    return $RecipeCopyWith<$Res>(_value.recipe!, (value) {
      return _then(_value.copyWith(recipe: value) as $Val);
    });
  }

  @override
  @pragma('vm:prefer-inline')
  $ProductCopyWith<$Res>? get targetProduct {
    if (_value.targetProduct == null) {
      return null;
    }

    return $ProductCopyWith<$Res>(_value.targetProduct!, (value) {
      return _then(_value.copyWith(targetProduct: value) as $Val);
    });
  }
}

/// @nodoc
abstract class _$$RecipeFormStateImplCopyWith<$Res>
    implements $RecipeFormStateCopyWith<$Res> {
  factory _$$RecipeFormStateImplCopyWith(_$RecipeFormStateImpl value,
          $Res Function(_$RecipeFormStateImpl) then) =
      __$$RecipeFormStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {bool isLoading,
      bool isSaving,
      String? errorMessage,
      Recipe? recipe,
      Product? targetProduct,
      List<RecipeItem> items,
      String? recipeCode,
      String description,
      List<Material> availableMaterials});

  @override
  $RecipeCopyWith<$Res>? get recipe;
  @override
  $ProductCopyWith<$Res>? get targetProduct;
}

/// @nodoc
class __$$RecipeFormStateImplCopyWithImpl<$Res>
    extends _$RecipeFormStateCopyWithImpl<$Res, _$RecipeFormStateImpl>
    implements _$$RecipeFormStateImplCopyWith<$Res> {
  __$$RecipeFormStateImplCopyWithImpl(
      _$RecipeFormStateImpl _value, $Res Function(_$RecipeFormStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? isLoading = null,
    Object? isSaving = null,
    Object? errorMessage = freezed,
    Object? recipe = freezed,
    Object? targetProduct = freezed,
    Object? items = null,
    Object? recipeCode = freezed,
    Object? description = null,
    Object? availableMaterials = null,
  }) {
    return _then(_$RecipeFormStateImpl(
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
      recipe: freezed == recipe
          ? _value.recipe
          : recipe // ignore: cast_nullable_to_non_nullable
              as Recipe?,
      targetProduct: freezed == targetProduct
          ? _value.targetProduct
          : targetProduct // ignore: cast_nullable_to_non_nullable
              as Product?,
      items: null == items
          ? _value._items
          : items // ignore: cast_nullable_to_non_nullable
              as List<RecipeItem>,
      recipeCode: freezed == recipeCode
          ? _value.recipeCode
          : recipeCode // ignore: cast_nullable_to_non_nullable
              as String?,
      description: null == description
          ? _value.description
          : description // ignore: cast_nullable_to_non_nullable
              as String,
      availableMaterials: null == availableMaterials
          ? _value._availableMaterials
          : availableMaterials // ignore: cast_nullable_to_non_nullable
              as List<Material>,
    ));
  }
}

/// @nodoc

class _$RecipeFormStateImpl implements _RecipeFormState {
  const _$RecipeFormStateImpl(
      {this.isLoading = false,
      this.isSaving = false,
      this.errorMessage,
      this.recipe,
      this.targetProduct,
      final List<RecipeItem> items = const [],
      this.recipeCode,
      this.description = '',
      final List<Material> availableMaterials = const []})
      : _items = items,
        _availableMaterials = availableMaterials;

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isSaving;
  @override
  final String? errorMessage;
  @override
  final Recipe? recipe;
  @override
  final Product? targetProduct;
  final List<RecipeItem> _items;
  @override
  @JsonKey()
  List<RecipeItem> get items {
    if (_items is EqualUnmodifiableListView) return _items;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_items);
  }

  @override
  final String? recipeCode;
  @override
  @JsonKey()
  final String description;
  final List<Material> _availableMaterials;
  @override
  @JsonKey()
  List<Material> get availableMaterials {
    if (_availableMaterials is EqualUnmodifiableListView)
      return _availableMaterials;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_availableMaterials);
  }

  @override
  String toString() {
    return 'RecipeFormState(isLoading: $isLoading, isSaving: $isSaving, errorMessage: $errorMessage, recipe: $recipe, targetProduct: $targetProduct, items: $items, recipeCode: $recipeCode, description: $description, availableMaterials: $availableMaterials)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$RecipeFormStateImpl &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isSaving, isSaving) ||
                other.isSaving == isSaving) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.recipe, recipe) || other.recipe == recipe) &&
            (identical(other.targetProduct, targetProduct) ||
                other.targetProduct == targetProduct) &&
            const DeepCollectionEquality().equals(other._items, _items) &&
            (identical(other.recipeCode, recipeCode) ||
                other.recipeCode == recipeCode) &&
            (identical(other.description, description) ||
                other.description == description) &&
            const DeepCollectionEquality()
                .equals(other._availableMaterials, _availableMaterials));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      isLoading,
      isSaving,
      errorMessage,
      recipe,
      targetProduct,
      const DeepCollectionEquality().hash(_items),
      recipeCode,
      description,
      const DeepCollectionEquality().hash(_availableMaterials));

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$RecipeFormStateImplCopyWith<_$RecipeFormStateImpl> get copyWith =>
      __$$RecipeFormStateImplCopyWithImpl<_$RecipeFormStateImpl>(
          this, _$identity);
}

abstract class _RecipeFormState implements RecipeFormState {
  const factory _RecipeFormState(
      {final bool isLoading,
      final bool isSaving,
      final String? errorMessage,
      final Recipe? recipe,
      final Product? targetProduct,
      final List<RecipeItem> items,
      final String? recipeCode,
      final String description,
      final List<Material> availableMaterials}) = _$RecipeFormStateImpl;

  @override
  bool get isLoading;
  @override
  bool get isSaving;
  @override
  String? get errorMessage;
  @override
  Recipe? get recipe;
  @override
  Product? get targetProduct;
  @override
  List<RecipeItem> get items;
  @override
  String? get recipeCode;
  @override
  String get description;
  @override
  List<Material> get availableMaterials;
  @override
  @JsonKey(ignore: true)
  _$$RecipeFormStateImplCopyWith<_$RecipeFormStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
