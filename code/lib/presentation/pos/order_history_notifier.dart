import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/domain/usecases/get_orders_usecase.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/domain/entities/customer.dart';
import 'package:kiotpro_pos/presentation/pos/order_history_state.dart';

import 'package:kiotpro_pos/domain/repositories/order_repository.dart';
import 'package:kiotpro_pos/domain/repositories/customer_repository.dart';
import 'package:kiotpro_pos/core/utils/invoice_utils.dart';

class OrderHistoryNotifier extends StateNotifier<OrderHistoryState> {
  final GetOrdersUseCase _getOrdersUseCase;
  final OrderRepository _orderRepository;
  final CustomerRepository _customerRepository;
  final int _shopId;

  OrderHistoryNotifier({
    required GetOrdersUseCase getOrdersUseCase,
    required OrderRepository orderRepository,
    required CustomerRepository customerRepository,
    required int shopId,
  })  : _getOrdersUseCase = getOrdersUseCase,
        _orderRepository = orderRepository,
        _customerRepository = customerRepository,
        _shopId = shopId,
        super(const OrderHistoryState()) {
    loadOrders();
  }

  Future<void> loadOrders() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final result = await _getOrdersUseCase(_shopId);
    
    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (orders) {
        // Sort by date descending
        final sortedOrders = [...orders]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
        state = state.copyWith(
          isLoading: false,
          orders: sortedOrders,
        );
      },
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setFilter(String filter) {
    state = state.copyWith(selectedFilter: filter);
  }

  void setCustomDateRange(DateTime? startDate, DateTime? endDate) {
    state = state.copyWith(customStartDate: startDate, customEndDate: endDate);
  }

  void setSortOrder(String sort) {
    state = state.copyWith(sortOrder: sort);
  }

  Future<void> collectDebt({
    required int orderId,
    required int amount,
    required String method,
  }) async {
    state = state.copyWith(isLoading: true);

    try {
      final originalOrder = state.orders.firstWhere((o) => o.id == orderId);
      
      final newRemaining = originalOrder.remainingAmount - amount;
      final newPaid = originalOrder.paidAmount + amount;
      final newStatus = newRemaining <= 0 ? 'fully_collected' : 'partial';
      
      final paymentRecord = PaymentRecord(
        date: DateTime.now(),
        amount: amount,
        method: method,
        note: 'Thu nợ hóa đơn ${InvoiceUtils.formatInvoiceNo(originalOrder.id, originalOrder.createdAt)}',
      );

      final updatedOrder = originalOrder.copyWith(
        paidAmount: newPaid,
        remainingAmount: newRemaining,
        paymentStatus: newStatus,
        paymentHistory: [...originalOrder.paymentHistory, paymentRecord],
        updatedAt: DateTime.now(),
      );

      // 1. Update original order in DB
      await _orderRepository.updateOrder(updatedOrder);

      // 2. Create a new record for the debt collection itself in DB
      final debtCollectionOrder = Order(
        id: 0, // DB will auto-increment
        shopId: _shopId,
        customerName: originalOrder.customerName,
        customerPhone: originalOrder.customerPhone,
        totalAmount: amount,
        discount: 0,
        discountType: 'amount',
        discountValue: 0,
        paidAmount: amount,
        remainingAmount: 0,
        paymentStatus: 'paid',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        items: [],
        orderType: 'debt_collection',
        parentOrderId: orderId,
        paymentMethod: method,
        paymentHistory: [paymentRecord],
      );

      await _orderRepository.createOrder(debtCollectionOrder, _shopId);

      // 3. Refresh list from DB to ensure consistency
      await loadOrders();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Lỗi khi thu nợ: ${e.toString()}',
      );
    }
  }

  /// Lấy thông tin khách hàng (ghi chú riêng) theo SĐT
  Future<Customer?> getCustomerByPhone(String phone) async {
    final result = await _customerRepository.getCustomerByPhone(_shopId, phone);
    return result.fold((_) => null, (customer) => customer);
  }

  /// Cập nhật thông tin khách hàng:
  /// - Kiểm tra SĐT mới có trùng với khách khác không → throw nếu trùng
  /// - Upsert bản ghi Customer (ghi chú riêng)
  /// - Batch update tên + SĐT trên toàn bộ đơn hàng
  Future<void> updateCustomerInfo({
    required String oldPhone,
    required String newName,
    required String newPhone,
    String? note,
  }) async {
    // 1. Kiểm tra SĐT trùng
    if (newPhone.trim() != oldPhone.trim()) {
      final checkResult =
          await _customerRepository.checkPhoneExistsForOtherCustomer(
        _shopId,
        newPhone,
        oldPhone,
      );
      checkResult.fold(
        (failure) => throw Exception(failure.message),
        (exists) {
          if (exists) {
            throw Exception(
              'Số điện thoại ${newPhone.trim()} đã thuộc về một khách hàng khác. '
              'Vui lòng kiểm tra lại.',
            );
          }
        },
      );
    }

    // 2. Upsert Customer record (ghi chú riêng)
    final customer = Customer(
      id: 0,
      shopId: _shopId,
      name: newName.trim(),
      phone: newPhone.trim(),
      note: (note != null && note.trim().isEmpty) ? null : note?.trim(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    final upsertResult = await _customerRepository.upsertCustomer(customer);
    upsertResult.fold(
      (failure) => throw Exception(failure.message),
      (_) {},
    );

    // 3. Batch update tên + SĐT trên toàn bộ đơn hàng
    final updateResult = await _orderRepository.updateCustomerInfoByPhone(
      _shopId,
      oldPhone,
      newName.trim(),
      newPhone.trim(),
    );
    updateResult.fold(
      (failure) => throw Exception(failure.message),
      (_) {},
    );

    // 4. Reload state
    await loadOrders();
  }
}
