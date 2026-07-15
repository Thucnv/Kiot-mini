import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/domain/entities/product.dart';
import 'package:kiotpro_pos/domain/usecases/get_products_usecase.dart';
import 'package:kiotpro_pos/domain/usecases/process_order_with_recipe_usecase.dart';
import 'package:kiotpro_pos/presentation/pos/pos_state.dart';

class POSNotifier extends StateNotifier<POSState> {
  final GetProductsUseCase _getProductsUseCase;
  final ProcessOrderWithRecipeUseCase _processOrderUseCase;
  final int _shopId;

  POSNotifier({
    required GetProductsUseCase getProductsUseCase,
    required ProcessOrderWithRecipeUseCase processOrderUseCase,
    required int shopId,
  })  : _getProductsUseCase = getProductsUseCase,
        _processOrderUseCase = processOrderUseCase,
        _shopId = shopId,
        super(const POSState()) {
    loadProducts();
  }

  Future<void> loadProducts() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final result = await _getProductsUseCase(_shopId);
    
    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (products) {
        state = state.copyWith(
          isLoading: false,
          products: products,
        );
      },
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void setSortOrder(String sort) {
    state = state.copyWith(sortOrder: sort);
  }

  void setSelectedGroupId(int? groupId) {
    state = state.copyWith(selectedGroupId: groupId);
  }

  void setCustomerName(String name) {
    state = state.copyWith(customerName: name);
    if (name.trim().isEmpty && state.paymentStatus != 'paid') {
      setPaymentStatus('paid');
    }
  }

  void setCustomerPhone(String phone) {
    state = state.copyWith(customerPhone: phone);
  }

  void setDiscountType(String type) {
    if (type != 'amount' && type != 'percent') {
      return;
    }
    state = state.copyWith(discountType: type, discount: 0);
    _syncPaidAmount();
  }

  void setDiscount(int discount) {
    if (discount < 0) {
      return; // Reject negative discount
    }

    if (state.discountType == 'percent' && discount > 100) {
      return;
    }

    if (state.discountType == 'amount' && discount > totalAmount) {
      return;
    }

    state = state.copyWith(discount: discount);
    _syncPaidAmount();
  }

  void setPaymentStatus(String status) {
    int newPaidAmount = state.paidAmount;
    if (status == 'paid') {
      newPaidAmount = finalAmount;
    } else if (status == 'debt') {
      newPaidAmount = 0;
    }
    state = state.copyWith(
      paymentStatus: status,
      paidAmount: newPaidAmount,
    );
  }

  void setPaymentMethod(String method) {
    state = state.copyWith(paymentMethod: method);
  }

  void setPaidAmount(int amount) {
    state = state.copyWith(paidAmount: amount);
  }

  void setNote(String note) {
    state = state.copyWith(note: note);
  }

  void addToCart(Product product) {
    final existingIndex = state.cartItems.indexWhere(
      (item) => item.product.id == product.id,
    );

    final maxSellable = product.stock + product.recipeCapacity;
    if (existingIndex >= 0) {
      final currentQty = state.cartItems[existingIndex].quantity;
      if (currentQty + 1 > maxSellable) {
        // Cannot add more than max sellable (stock + recipe capacity)
        return;
      }
      final updatedItems = [...state.cartItems];
      updatedItems[existingIndex] = updatedItems[existingIndex].copyWith(
        quantity: currentQty + 1,
      );
      state = state.copyWith(cartItems: updatedItems);
    } else {
      if (maxSellable <= 0) return;
      state = state.copyWith(
        cartItems: [...state.cartItems, CartItem(product: product)],
      );
    }
    _syncPaidAmount();
  }

  void removeFromCart(int productId) {
    state = state.copyWith(
      cartItems: state.cartItems.where((item) => item.product.id != productId).toList(),
    );
    _syncPaidAmount();
  }

  void updateCartItemQuantity(int productId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }

    final updatedItems = state.cartItems.map((item) {
      if (item.product.id == productId) {
        final maxSellable = item.product.stock + item.product.recipeCapacity;
        if (quantity > maxSellable) {
          return item; // Prevent exceeding stock + recipe capacity
        }
        return item.copyWith(quantity: quantity);
      }
      return item;
    }).toList();

    state = state.copyWith(cartItems: updatedItems);
    _syncPaidAmount();
  }

  void clearCart() {
    state = state.copyWith(
      cartItems: [],
      discount: 0,
      paymentStatus: 'paid',
      paymentMethod: 'cash',
      paidAmount: 0,
      customerName: '',
      customerPhone: '',
      note: '',
    );
  }

  int get totalAmount {
    return state.cartItems.fold(0, (sum, item) => sum + item.subtotal);
  }

  int get discountAmount {
    if (totalAmount <= 0) {
      return 0;
    }

    if (state.discountType == 'percent') {
      final percent = state.discount.clamp(0, 100);
      return (totalAmount * percent) ~/ 100;
    }

    return state.discount.clamp(0, totalAmount);
  }

  int get finalAmount => totalAmount - discountAmount;

  int get remainingAmount => finalAmount - state.paidAmount;

  void _syncPaidAmount() {
    if (state.paymentStatus == 'paid') {
      state = state.copyWith(paidAmount: finalAmount);
    }
  }

  List<Product> get activeFilteredProducts {
    return filteredProducts
        .where((p) => p.isActive && (p.stock + p.recipeCapacity) > 0)
        .toList();
  }

  List<Product> get filteredProducts {
    List<Product> products = [];
    
    // Apply group filter
    if (state.selectedGroupId == null) {
      products.addAll(state.products);
    } else {
      for (var product in state.products) {
        if (product.groupId == state.selectedGroupId) {
          products.add(product);
        }
      }
    }
    
    // Apply search filter
    if (state.searchQuery.isNotEmpty) {
      final query = state.searchQuery.toLowerCase();
      products = products.where((product) {
        return product.name.toLowerCase().contains(query) ||
            product.sku.toLowerCase().contains(query);
      }).toList();
    }
    
    // Apply sorting
    switch (state.sortOrder) {
      case 'name_asc':
        products.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'name_desc':
        products.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'price_asc':
        products.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        products.sort((a, b) => b.price.compareTo(a.price));
        break;
    }
    
    return products;
  }

  Future<Either<Failure, Order>> processOrder() async {
    // Concurrency protection
    if (state.isProcessingOrder) {
      return Either.left(const ValidationFailure('Đang xử lý đơn hàng, vui lòng chờ'));
    }

    // Validation
    if (state.cartItems.isEmpty) {
      return Either.left(const ValidationFailure('Giỏ hàng trống'));
    }

    if (state.customerName.isEmpty) {
      // Default to 'Khách lẻ' when no name is provided
    }

    // Validate discount
    if (state.discount < 0) {
      return Either.left(const ValidationFailure('Giảm giá không được âm'));
    }

    if (state.discountType == 'percent' && state.discount > 100) {
      return Either.left(const ValidationFailure('Giảm giá % không hợp lệ'));
    }

    // Removed validation for paid amount exceeding total
    // Customers can pay more and get change back

    // Auto-calculate payment status
    String calculatedStatus = state.paymentStatus;
    int calculatedPaidAmount = state.paidAmount;

    if (state.paidAmount >= finalAmount) {
      calculatedStatus = 'paid';
    } else if (state.paidAmount > 0) {
      calculatedStatus = 'partial';
    } else {
      calculatedStatus = 'debt';
    }

    state = state.copyWith(isProcessingOrder: true);

    // Create order items
    final orderItems = state.cartItems.map((item) => OrderItem(
      id: 0, // Will be assigned by database
      orderId: 0, // Will be assigned by database
      productId: item.product.id,
      productName: item.product.name,
      productSku: item.product.sku,
      quantity: item.quantity,
      unitPrice: item.product.price,
      subtotal: item.subtotal,
      unit: item.product.unit,
      createdAt: DateTime.now(),
    )).toList();

    final order = Order(
      id: 0, // Will be assigned by database
      shopId: _shopId,
      customerName: state.customerName.isEmpty ? 'Khách lẻ' : state.customerName,
      customerPhone: state.customerPhone,
      customerAddress: null,
      note: state.note.isEmpty ? null : state.note,
      totalAmount: totalAmount,
      discount: discountAmount,
      discountType: state.discountType,
      discountValue: state.discount,
      paymentStatus: calculatedStatus,
      paidAmount: calculatedPaidAmount,
      remainingAmount: finalAmount - calculatedPaidAmount,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isSynced: false,
      items: orderItems,
    );

    final result = await _processOrderUseCase(order, _shopId);

    state = state.copyWith(isProcessingOrder: false);

    return result;
  }

}
