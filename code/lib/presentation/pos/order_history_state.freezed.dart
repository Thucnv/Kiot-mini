// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_history_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

T _$identity<T>(T value) => value;

final _privateConstructorUsedError = UnsupportedError(
    'It seems like you constructed your class using `MyClass._()`. This constructor is only meant to be used by freezed and you are not supposed to need it nor use it.\nPlease check the documentation here for more information: https://github.com/rrousselGit/freezed#adding-getters-and-methods-to-our-models');

/// @nodoc
mixin _$OrderHistoryState {
  List<Order> get orders => throw _privateConstructorUsedError;
  bool get isLoading => throw _privateConstructorUsedError;
  String? get errorMessage => throw _privateConstructorUsedError;
  String get searchQuery => throw _privateConstructorUsedError;
  String get selectedFilter => throw _privateConstructorUsedError;
  String get sortOrder => throw _privateConstructorUsedError;
  DateTime? get customStartDate => throw _privateConstructorUsedError;
  DateTime? get customEndDate => throw _privateConstructorUsedError;

  @JsonKey(ignore: true)
  $OrderHistoryStateCopyWith<OrderHistoryState> get copyWith =>
      throw _privateConstructorUsedError;
}

/// @nodoc
abstract class $OrderHistoryStateCopyWith<$Res> {
  factory $OrderHistoryStateCopyWith(
          OrderHistoryState value, $Res Function(OrderHistoryState) then) =
      _$OrderHistoryStateCopyWithImpl<$Res, OrderHistoryState>;
  @useResult
  $Res call(
      {List<Order> orders,
      bool isLoading,
      String? errorMessage,
      String searchQuery,
      String selectedFilter,
      String sortOrder,
      DateTime? customStartDate,
      DateTime? customEndDate});
}

/// @nodoc
class _$OrderHistoryStateCopyWithImpl<$Res, $Val extends OrderHistoryState>
    implements $OrderHistoryStateCopyWith<$Res> {
  _$OrderHistoryStateCopyWithImpl(this._value, this._then);

  // ignore: unused_field
  final $Val _value;
  // ignore: unused_field
  final $Res Function($Val) _then;

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orders = null,
    Object? isLoading = null,
    Object? errorMessage = freezed,
    Object? searchQuery = null,
    Object? selectedFilter = null,
    Object? sortOrder = null,
    Object? customStartDate = freezed,
    Object? customEndDate = freezed,
  }) {
    return _then(_value.copyWith(
      orders: null == orders
          ? _value.orders
          : orders // ignore: cast_nullable_to_non_nullable
              as List<Order>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      searchQuery: null == searchQuery
          ? _value.searchQuery
          : searchQuery // ignore: cast_nullable_to_non_nullable
              as String,
      selectedFilter: null == selectedFilter
          ? _value.selectedFilter
          : selectedFilter // ignore: cast_nullable_to_non_nullable
              as String,
      sortOrder: null == sortOrder
          ? _value.sortOrder
          : sortOrder // ignore: cast_nullable_to_non_nullable
              as String,
      customStartDate: freezed == customStartDate
          ? _value.customStartDate
          : customStartDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      customEndDate: freezed == customEndDate
          ? _value.customEndDate
          : customEndDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ) as $Val);
  }
}

/// @nodoc
abstract class _$$OrderHistoryStateImplCopyWith<$Res>
    implements $OrderHistoryStateCopyWith<$Res> {
  factory _$$OrderHistoryStateImplCopyWith(_$OrderHistoryStateImpl value,
          $Res Function(_$OrderHistoryStateImpl) then) =
      __$$OrderHistoryStateImplCopyWithImpl<$Res>;
  @override
  @useResult
  $Res call(
      {List<Order> orders,
      bool isLoading,
      String? errorMessage,
      String searchQuery,
      String selectedFilter,
      String sortOrder,
      DateTime? customStartDate,
      DateTime? customEndDate});
}

/// @nodoc
class __$$OrderHistoryStateImplCopyWithImpl<$Res>
    extends _$OrderHistoryStateCopyWithImpl<$Res, _$OrderHistoryStateImpl>
    implements _$$OrderHistoryStateImplCopyWith<$Res> {
  __$$OrderHistoryStateImplCopyWithImpl(_$OrderHistoryStateImpl _value,
      $Res Function(_$OrderHistoryStateImpl) _then)
      : super(_value, _then);

  @pragma('vm:prefer-inline')
  @override
  $Res call({
    Object? orders = null,
    Object? isLoading = null,
    Object? errorMessage = freezed,
    Object? searchQuery = null,
    Object? selectedFilter = null,
    Object? sortOrder = null,
    Object? customStartDate = freezed,
    Object? customEndDate = freezed,
  }) {
    return _then(_$OrderHistoryStateImpl(
      orders: null == orders
          ? _value._orders
          : orders // ignore: cast_nullable_to_non_nullable
              as List<Order>,
      isLoading: null == isLoading
          ? _value.isLoading
          : isLoading // ignore: cast_nullable_to_non_nullable
              as bool,
      errorMessage: freezed == errorMessage
          ? _value.errorMessage
          : errorMessage // ignore: cast_nullable_to_non_nullable
              as String?,
      searchQuery: null == searchQuery
          ? _value.searchQuery
          : searchQuery // ignore: cast_nullable_to_non_nullable
              as String,
      selectedFilter: null == selectedFilter
          ? _value.selectedFilter
          : selectedFilter // ignore: cast_nullable_to_non_nullable
              as String,
      sortOrder: null == sortOrder
          ? _value.sortOrder
          : sortOrder // ignore: cast_nullable_to_non_nullable
              as String,
      customStartDate: freezed == customStartDate
          ? _value.customStartDate
          : customStartDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
      customEndDate: freezed == customEndDate
          ? _value.customEndDate
          : customEndDate // ignore: cast_nullable_to_non_nullable
              as DateTime?,
    ));
  }
}

/// @nodoc

class _$OrderHistoryStateImpl implements _OrderHistoryState {
  const _$OrderHistoryStateImpl(
      {final List<Order> orders = const [],
      this.isLoading = false,
      this.errorMessage,
      this.searchQuery = '',
      this.selectedFilter = 'Hôm nay',
      this.sortOrder = 'Mới nhất',
      this.customStartDate,
      this.customEndDate})
      : _orders = orders;

  final List<Order> _orders;
  @override
  @JsonKey()
  List<Order> get orders {
    if (_orders is EqualUnmodifiableListView) return _orders;
    // ignore: implicit_dynamic_type
    return EqualUnmodifiableListView(_orders);
  }

  @override
  @JsonKey()
  final bool isLoading;
  @override
  final String? errorMessage;
  @override
  @JsonKey()
  final String searchQuery;
  @override
  @JsonKey()
  final String selectedFilter;
  @override
  @JsonKey()
  final String sortOrder;
  @override
  final DateTime? customStartDate;
  @override
  final DateTime? customEndDate;

  @override
  String toString() {
    return 'OrderHistoryState(orders: $orders, isLoading: $isLoading, errorMessage: $errorMessage, searchQuery: $searchQuery, selectedFilter: $selectedFilter, sortOrder: $sortOrder, customStartDate: $customStartDate, customEndDate: $customEndDate)';
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other.runtimeType == runtimeType &&
            other is _$OrderHistoryStateImpl &&
            const DeepCollectionEquality().equals(other._orders, _orders) &&
            (identical(other.isLoading, isLoading) ||
                other.isLoading == isLoading) &&
            (identical(other.errorMessage, errorMessage) ||
                other.errorMessage == errorMessage) &&
            (identical(other.searchQuery, searchQuery) ||
                other.searchQuery == searchQuery) &&
            (identical(other.selectedFilter, selectedFilter) ||
                other.selectedFilter == selectedFilter) &&
            (identical(other.sortOrder, sortOrder) ||
                other.sortOrder == sortOrder) &&
            (identical(other.customStartDate, customStartDate) ||
                other.customStartDate == customStartDate) &&
            (identical(other.customEndDate, customEndDate) ||
                other.customEndDate == customEndDate));
  }

  @override
  int get hashCode => Object.hash(
      runtimeType,
      const DeepCollectionEquality().hash(_orders),
      isLoading,
      errorMessage,
      searchQuery,
      selectedFilter,
      sortOrder,
      customStartDate,
      customEndDate);

  @JsonKey(ignore: true)
  @override
  @pragma('vm:prefer-inline')
  _$$OrderHistoryStateImplCopyWith<_$OrderHistoryStateImpl> get copyWith =>
      __$$OrderHistoryStateImplCopyWithImpl<_$OrderHistoryStateImpl>(
          this, _$identity);
}

abstract class _OrderHistoryState implements OrderHistoryState {
  const factory _OrderHistoryState(
      {final List<Order> orders,
      final bool isLoading,
      final String? errorMessage,
      final String searchQuery,
      final String selectedFilter,
      final String sortOrder,
      final DateTime? customStartDate,
      final DateTime? customEndDate}) = _$OrderHistoryStateImpl;

  @override
  List<Order> get orders;
  @override
  bool get isLoading;
  @override
  String? get errorMessage;
  @override
  String get searchQuery;
  @override
  String get selectedFilter;
  @override
  String get sortOrder;
  @override
  DateTime? get customStartDate;
  @override
  DateTime? get customEndDate;
  @override
  @JsonKey(ignore: true)
  _$$OrderHistoryStateImplCopyWith<_$OrderHistoryStateImpl> get copyWith =>
      throw _privateConstructorUsedError;
}
