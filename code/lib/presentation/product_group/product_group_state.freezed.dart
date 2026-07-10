// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_group_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$ProductGroupState {
  List<ProductGroup> get groups => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  bool get isCreating => throw _privateConstructorUsedError;
  bool get isUpdating => throw _privateConstructorUsedError;
  bool get isDeleting => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $ProductGroupStateCopyWith<ProductGroupState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $ProductGroupStateCopyWith<$Res> {
  factory $ProductGroupStateCopyWith(
          ProductGroupState value, $Res Function(ProductGroupState) then) =
      _$ProductGroupStateCopyWithImpl<$Res, ProductGroupState>;
  @useResult
  $Res call(
      {List<ProductGroup> groups,
      bool isLoading,
      bool isCreating,
      bool isUpdating,
      bool isDeleting,
      String? errorMessage});
}

/// @nodoc
class _$ProductGroupStateCopyWithImpl<$Res, $Val extends ProductGroupState>
    implements $ProductGroupStateCopyWith<$Res> {
  _$ProductGroupStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? groups = null,
    Object? isLoading = null,
    Object? isCreating = null,
    Object? isUpdating = null,
    Object? isDeleting = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_value.copyWith(
      groups: null == groups
          ? _value.groups
          : groups // ignore: cast_nullable_to_non_nullable
              as List<ProductGroup>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isCreating: null == isCreating
          ? _value.isCreating
          : isCreating // ignore: cast_nullable_to_non_nullable
              as bool,
      isUpdating: null == isUpdating
          ? _value.isUpdating
          : isUpdating // ignore: cast_nullable_to_non_nullable
              as bool,
      isDeleting: null == isDeleting
          ? _value.isDeleting
          : isDeleting // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$ProductGroupStateImplCopyWith<$Res>
    implements $ProductGroupStateCopyWith<$Res> {
  factory _$$ProductGroupStateImplCopyWith(_$ProductGroupStateImpl value,
          $Res Function(_$ProductGroupStateImpl) then) =
      __$$ProductGroupStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<ProductGroup> groups,
      bool isLoading,
      bool isCreating,
      bool isUpdating,
      bool isDeleting,
      String? errorMessage});
}

/// @nodoc
class __$$ProductGroupStateImplCopyWithImpl<$Res>
    extends _$ProductGroupStateCopyWithImpl<$Res, _$ProductGroupStateImpl>
    implements _$$ProductGroupStateImplCopyWith<$Res> {
  __$$ProductGroupStateImplCopyWithImpl(_$ProductGroupStateImpl _value,
      $Res Function(_$ProductGroupStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? groups = null,
    Object? isLoading = null,
    Object? isCreating = null,
    Object? isUpdating = null,
    Object? isDeleting = null,
    Object? errorMessage = freezed,
  }) {
    return _then(_$ProductGroupStateImpl(
      groups: null == groups
          ? _value._groups
          : groups // ignore: cast_nullable_to_non_nullable
              as List<ProductGroup>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      isCreating: null == isCreating
          ? _value.isCreating
          : isCreating // ignore: cast_nullable_to_non_nullable
              as bool,
      isUpdating: null == isUpdating
          ? _value.isUpdating
          : isUpdating // ignore: cast_nullable_to_non_nullable
              as bool,
      isDeleting: null == isDeleting
          ? _value.isDeleting
          : isDeleting // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
    ));
  }
}

/// @nodoc

class _$ProductGroupStateImpl implements _ProductGroupState {
  const _$ProductGroupStateImpl(
      {final List<ProductGroup> groups = const [],
      this.isLoading = false,
      this.isCreating = false,
      this.isUpdating = false,
      this.isDeleting = false,
      this.errorMessage})
      : _groups = groups;

  final List<ProductGroup> _groups;
  @override
  @JsonKey()
  List<ProductGroup> get groups {
    if (_groups is EqualUnmodifiableListView) return _groups;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_groups);
  }

  @override
  @JsonKey()
  final bool isLoading;
  @override
  @JsonKey()
  final bool isCreating;
  @override
  @JsonKey()
  final bool isUpdating;
  @override
  @JsonKey()
  final bool isDeleting;
  @override
  final String? errorMessage;

  @override
  String toString() {
    return 'ProductGroupState(groups: $groups, isLoading: $isLoading, isCreating: $isCreating, isUpdating: $isUpdating, isDeleting: $isDeleting, errorMessage: $errorMessage)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$ProductGroupStateImpl &&
            const DeepCollectionEquality().equals(other._groups, _groups) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.isCreating, isCreating) ||
                other.isCreating == isCreating) &&
            (identical(other.isUpdating, isUpdating) ||
                other.isUpdating == isUpdating) &&
            (identical(other.isDeleting, isDeleting) ||
                other.isDeleting == isDeleting) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_groups),
      isLoading,
      isCreating,
      isUpdating,
      isDeleting,
      errorMessage);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$ProductGroupStateImplCopyWith<_$ProductGroupStateImpl> get copyWith =>
      __$$ProductGroupStateImplCopyWithImpl<_$ProductGroupStateImpl>(
          this, _$identity);
}

abstract class _ProductGroupState implements ProductGroupState {
  const factory _ProductGroupState(
      {final List<ProductGroup> groups,
      final bool isLoading,
      final bool isCreating,
      final bool isUpdating,
      final bool isDeleting,
      final String? errorMessage}) = _$ProductGroupStateImpl;

  @override
  List<ProductGroup> get groups;
  @override
  bool get isLoading;
  @override
  bool get isCreating;
  @override
  bool get isUpdating;
  @override
  bool get isDeleting;
  @override
  String? get errorMessage;
  @override
  @JsonKey(ignore: true)
  _$$ProductGroupStateImplCopyWith<_$ProductGroupStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
