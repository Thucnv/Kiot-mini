import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/domain/usecases/get_orders_usecase.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/presentation/pos/order_history_state.dart';

import 'package:kiotpro_pos/domain/repositories/order_repository.dart';
import 'package:kiotpro_pos/core/utils/invoice_utils.dart';

class OrderHistoryNotifier extends StateNotifier<OrderHistoryState> {
  final GetOrdersUseCase _getOrdersUseCase;
  final OrderRepository _orderRepository;
  final int _shopId;

  OrderHistoryNotifier({
    required GetOrdersUseCase getOrdersUseCase,
    required OrderRepository orderRepository,
    required int shopId,
  })  : _getOrdersUseCase = getOrdersUseCase,
        _orderRepository = orderRepository,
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
}
