import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/currency_formatter.dart';
import 'package:kiotpro_pos/domain/entities/product.dart';
import 'package:kiotpro_pos/presentation/pos/pos_notifier.dart';
import 'package:kiotpro_pos/presentation/pos/pos_provider.dart';
import 'package:kiotpro_pos/presentation/pos/pos_state.dart';
import 'package:kiotpro_pos/presentation/pos/order_detail_screen.dart';
import 'package:kiotpro_pos/presentation/pos/order_history_screen.dart';
import 'package:kiotpro_pos/domain/entities/order.dart';
import 'package:kiotpro_pos/presentation/profile/profile_screen.dart';
import 'package:kiotpro_pos/presentation/product_group/product_group_management_screen.dart';
import 'package:kiotpro_pos/presentation/product_group/product_group_provider.dart';
import 'package:kiotpro_pos/presentation/product/add_product_screen.dart' as add_product;
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';
import 'package:kiotpro_pos/presentation/inventory/inventory_screen.dart';
import 'package:kiotpro_pos/presentation/inventory/inventory_notifier.dart';
import 'package:kiotpro_pos/presentation/material/material_list_screen.dart';
import 'package:kiotpro_pos/presentation/more/more_screen.dart';

class POSScreen extends ConsumerStatefulWidget {
  const POSScreen({super.key});

  @override
  ConsumerState<POSScreen> createState() => _POSScreenState();
}

class _POSScreenState extends ConsumerState<POSScreen> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _customerPhoneController = TextEditingController();
  final TextEditingController _discountController = TextEditingController();
  final TextEditingController _paidAmountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  Timer? _searchDebounce;
  int _selectedTab = 0; // 0: Bán hàng, 1: Hóa đơn, 2: Sản phẩm, 3: Kho, 4: Thêm
  int _previousTab = 0;
  bool _isSearching = false;
  final TextEditingController _productsSearchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    
    _customerNameController.addListener(() {
      ref.read(posNotifierProvider.notifier).setCustomerName(_customerNameController.text);
    });
    
    _customerPhoneController.addListener(() {
      ref.read(posNotifierProvider.notifier).setCustomerPhone(_customerPhoneController.text);
    });

    _noteController.addListener(() {
      ref.read(posNotifierProvider.notifier).setNote(_noteController.text);
    });
    
    _discountController.addListener(() {
      ref.read(posNotifierProvider.notifier).setDiscount(int.tryParse(_discountController.text) ?? 0);
    });
    
    _paidAmountController.addListener(() {
      ref.read(posNotifierProvider.notifier).setPaidAmount(int.tryParse(_paidAmountController.text) ?? 0);
    });

    // Set default landscape orientation for POS
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  void _setOrientationForTab(int tab) {
    if (tab == 2 || tab == 3 || tab == 4) {
      // Products / Inventory / More tab - portrait
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
    } else {
      // Other tabs - landscape
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
  }

  void _switchToTab(int tab) {
    if (_selectedTab == tab) return;
    
    _setOrientationForTab(tab);
    setState(() {
      _previousTab = _selectedTab;
      _selectedTab = tab;
    });

    final authState = ref.read(authNotifierProvider);
    final shopId = authState.currentShop?.id ?? 0;
    if (shopId > 0) {
      if (tab == 0 || tab == 2) {
        ref.read(posNotifierProvider.notifier).loadProducts();
      } else if (tab == 3) {
        ref.read(inventoryNotifierProvider(shopId).notifier).refresh();
      }
    }
  }

  void _onSearchChanged() {
    if (_searchDebounce?.isActive ?? false) _searchDebounce!.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      ref.read(posNotifierProvider.notifier).setSearchQuery(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _customerNameController.dispose();
    _customerPhoneController.dispose();
    _discountController.dispose();
    _paidAmountController.dispose();
    _noteController.dispose();
    _productsSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final posState = ref.watch(posStateProvider);
    final posNotifier = ref.read(posNotifierProvider.notifier);

    ref.listen<POSState>(posStateProvider, (previous, next) {
      if (previous?.paidAmount != next.paidAmount) {
        final currentText = int.tryParse(_paidAmountController.text) ?? 0;
        if (currentText != next.paidAmount && next.paidAmount > 0) {
          _paidAmountController.text = next.paidAmount.toString();
        } else if (next.paidAmount == 0) {
          _paidAmountController.text = '0';
        }
      }
      
      // Clear controllers when cart is cleared
      if (next.cartItems.isEmpty && previous != null && previous.cartItems.isNotEmpty) {
        _noteController.clear();
        _customerNameController.clear();
        _customerPhoneController.clear();
        _discountController.clear();
        _paidAmountController.text = '0';
      }
    });

    return Scaffold(
      backgroundColor: (_selectedTab >= 2) ? const Color(0xFFF8F9FE) : const Color(0xFFF8F9FF),
      resizeToAvoidBottomInset: false,
      body: GestureDetector(
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          behavior: HitTestBehavior.translucent,
          child: SafeArea(
            child: SingleChildScrollView(
              child: SizedBox(
                height: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - MediaQuery.of(context).padding.bottom,
                child: Column(
                  children: [
                    if (_selectedTab < 2) _buildAppBar(),
                    Expanded(
                      child: _buildAnimatedTabContent(posState, posNotifier),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      bottomNavigationBar: (_selectedTab >= 2) ? _buildProductsBottomNavigation() : null,
    );
  }

  Widget _buildAnimatedTabContent(POSState posState, POSNotifier posNotifier) {
    final direction = _selectedTab > _previousTab ? 1.0 : -1.0;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: Offset(direction, 0),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        );
      },
      child: KeyedSubtree(
        key: ValueKey<int>(_selectedTab),
        child: _buildCurrentTabContent(posState, posNotifier),
      ),
    );
  }

  Widget _buildCurrentTabContent(POSState posState, POSNotifier posNotifier) {
    if (_selectedTab == 2) {
      return _buildProductsLayout(posState, posNotifier);
    }
    if (_selectedTab == 3) {
      return _buildInventoryLayout();
    }
    if (_selectedTab == 4) {
      return const MoreScreen();
    }
    return _buildSalesLayout(posState, posNotifier);
  }

  Widget _buildAppBar() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1)),
      ),
      child: Row(
        children: [
          Text(
            'KiotPro POS',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0058A7),
            ),
          ),
          const SizedBox(width: 32),
          _buildNavButton('Bán hàng', _selectedTab == 0, () => _switchToTab(0)),
          const SizedBox(width: 24),
          _buildNavButton('Hóa đơn', _selectedTab == 1, () async {
            // Only switch tab if we're not already on Invoices tab
            if (_selectedTab != 1) {
              _switchToTab(1);
            }
            final result = await Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
            );
            
            // Default to tab 0 if no result (back button) or if result is 0 (Sales tab)
            final targetTab = (result != null && result is int) ? result : 0;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _switchToTab(targetTab);
            });
          }),
          const SizedBox(width: 24),
          _buildNavButton('Sản phẩm', _selectedTab == 2, () => _switchToTab(2)),
          const SizedBox(width: 24),
          _buildNavButton('Kho', _selectedTab == 3, () => _switchToTab(3)),
          const SizedBox(width: 24),
          _buildNavButton('Thêm', _selectedTab == 4, () => _switchToTab(4)),
          const Spacer(),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
            child: const CircleAvatar(
              radius: 16,
              backgroundColor: Color(0xFFD3E4FE),
              child: Icon(Icons.person, size: 18, color: Color(0xFF0058A7)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavButton(String text, bool isActive, VoidCallback onTap) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                color: isActive ? const Color(0xFF0058A7) : const Color(0xFF64748B),
              ),
            ),
            if (isActive)
              Container(
                margin: const EdgeInsets.only(top: 2),
                height: 2,
                width: 24,
                decoration: BoxDecoration(
                  color: const Color(0xFF0058A7),
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            if (!isActive)
              const SizedBox(height: 4), // Placeholder for alignment
          ],
        ),
      ),
    );
  }

  Widget _buildSalesLayout(POSState state, POSNotifier notifier) {
    return Row(
      children: [
        // 1. Cột Sản phẩm (30%)
        Expanded(
          flex: 3,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.white,
                child: _buildSearchField(notifier),
              ),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              Expanded(child: _buildProductGrid(state, notifier)),
            ],
          ),
        ),
        const VerticalDivider(width: 1, color: Color(0xFFE2E8F0)),
        // 2. Cột Giỏ hàng (40%)
        Expanded(
          flex: 4,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.white,
                child: _buildCustomerField(state, notifier),
              ),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              Expanded(child: _buildCartTable(state, notifier)),
            ],
          ),
        ),
        const VerticalDivider(width: 1, color: Color(0xFFE2E8F0)),
        // 3. Cột Thanh toán (30%)
        Expanded(
          flex: 3,
          child: Column(
            children: [
              Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                alignment: Alignment.centerLeft,
                color: Colors.white,
                child: Text(
                  'Thanh toán',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0B1C30),
                  ),
                ),
              ),
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              Expanded(child: _buildRightPanel(state, notifier)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProductsLayout(POSState state, POSNotifier notifier) {
    return Stack(
      children: [
        Column(
          children: [
            // Simple Header
            Container(
              height: kToolbarHeight,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              color: Colors.white,
              child: Row(
            children: [
              _isSearching
                  ? Expanded(
                      child: TextField(
                        controller: _productsSearchController,
                        autofocus: true,
                        decoration: const InputDecoration(
                          hintText: 'Tìm sản phẩm...',
                          border: InputBorder.none,
                        ),
                        onChanged: (value) => notifier.setSearchQuery(value),
                      ),
                    )
                  : Expanded(
                      child: Text(
                        'Danh sách sản phẩm',
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0058A7),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
              IconButton(
                icon: Icon(_isSearching ? Icons.close : Icons.search, color: const Color(0xFF475569)),
                onPressed: () {
                  setState(() => _isSearching = !_isSearching);
                  if (!_isSearching) {
                    _productsSearchController.clear();
                    notifier.setSearchQuery('');
                  }
                },
              ),
              if (!_isSearching)
                PopupMenuButton<String>(
                  icon: const Icon(Icons.filter_list, color: Color(0xFF475569)),
                  onSelected: (value) => notifier.setSortOrder(value),
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'name_asc', child: Text('Tên A-Z')),
                    const PopupMenuItem(value: 'name_desc', child: Text('Tên Z-A')),
                    const PopupMenuItem(value: 'price_asc', child: Text('Giá thấp-cao')),
                    const PopupMenuItem(value: 'price_desc', child: Text('Giá cao-thấp')),
                  ],
                ),
              if (!_isSearching)
                IconButton(
                  icon: const Icon(Icons.folder_open, color: Color(0xFF475569)),
                  onPressed: () {
                    final authState = ref.read(authNotifierProvider);
                    if (authState.currentShop != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ProductGroupManagementScreen(
                            shopId: authState.currentShop!.id,
                          ),
                        ),
                      );
                    }
                  },
                ),
              if (!_isSearching)
                IconButton(
                  tooltip: 'Danh sách nguyên liệu',
                  icon: const Icon(Icons.inventory, color: Color(0xFF475569)),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const MaterialListScreen()),
                    );
                  },
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        // Filter Chips
        Container(
          height: 50,
          color: Colors.white,
          child: Consumer(
            builder: (context, ref, child) {
              final authState = ref.watch(authNotifierProvider);
              if (authState.currentShop == null) {
                return const SizedBox();
              }
              
              final groupState = ref.watch(productGroupStateProvider(authState.currentShop!.id));
              if (groupState.isLoading) {
                return const Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)));
              }
              
              final groups = groupState.groups;
              final posState = ref.watch(posStateProvider);
              final selectedGroupId = posState.selectedGroupId;
              
              return ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                children: [
                  _buildFilterChip('Tất cả', selectedGroupId == null, () {
                    ref.read(posNotifierProvider.notifier).setSelectedGroupId(null);
                  }),
                  const SizedBox(width: 8),
                  ...groups.map((group) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: _buildFilterChip(group.name, selectedGroupId == group.id, () {
                        ref.read(posNotifierProvider.notifier).setSelectedGroupId(group.id);
                      }),
                    );
                  }),
                ],
              );
            },
          ),
        ),
        const Divider(height: 1),
        // Summary Cards
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: _buildSummaryCard('TỔNG SẢN PHẨM', notifier.filteredProducts.length.toString(), 'sp'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard('TỔNG GIÁ TRỊ', _formatCurrency(notifier.filteredProducts.fold(0, (sum, p) => sum + p.price)), 'đ'),
              ),
            ],
          ),
        ),
        // Products List (Cards)
        Expanded(
          child: notifier.filteredProducts.isEmpty
              ? _buildEmptyProductList()
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
                  itemCount: notifier.filteredProducts.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final product = notifier.filteredProducts[index];
                    return _buildProductDetailCard(product, notifier);
                  },
                ),
        ),
      ],
    ),
        Positioned(
          bottom: 80,
          right: 16,
          child: FloatingActionButton(
            onPressed: () {
              final authState = ref.read(authNotifierProvider);
              if (authState.currentShop != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => add_product.AddProductScreen(
                      shopId: authState.currentShop!.id,
                    ),
                  ),
                ).then((result) {
                  if (result == true) {
                    // Reload products after adding
                    ref.read(posNotifierProvider.notifier).loadProducts();
                  }
                });
              }
            },
            backgroundColor: const Color(0xFF0058A7),
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Widget _buildProductsBottomNavigation() {
    return BottomNavigationBar(
      currentIndex: _selectedTab,
      type: BottomNavigationBarType.fixed,
      selectedItemColor: const Color(0xFF0058A7),
      unselectedItemColor: const Color(0xFF64748B),
      selectedLabelStyle: GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w600),
      unselectedLabelStyle: GoogleFonts.inter(fontSize: 11),
      onTap: (index) async {
        if (index == 0) {
          _switchToTab(0);
        } else if (index == 1) {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const OrderHistoryScreen()),
          );
          if (!mounted) return;
          if (result != null && result is int) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _switchToTab(result);
            });
          }
        } else if (index == 2) {
          _switchToTab(2);
        } else if (index == 3) {
          _switchToTab(3);
        } else if (index == 4) {
          _switchToTab(4);
        }
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.shopping_cart_outlined), label: 'Bán hàng'),
        BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Hóa đơn'),
        BottomNavigationBarItem(icon: Icon(Icons.inventory_2_outlined), label: 'Sản phẩm'),
        BottomNavigationBarItem(icon: Icon(Icons.warehouse_outlined), label: 'Kho'),
        BottomNavigationBarItem(icon: Icon(Icons.more_horiz), label: 'Thêm'),
      ],
    );
  }

  Widget _buildInventoryLayout() {
    final authState = ref.watch(authNotifierProvider);
    final shopId = authState.currentShop?.id ?? 0;
    return InventoryScreen(shopId: shopId);
  }

  Widget _buildProductDetailCard(Product product, POSNotifier notifier) {
    return InkWell(
      onTap: () async {
        final result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => add_product.AddProductScreen(
              shopId: product.shopId ?? 0,
              product: product,
            ),
          ),
        );
        if (result == true) {
          notifier.loadProducts();
        }
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: const Color(0xFFF1F5F9),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: product.imagePaths.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(product.imagePaths.first),
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Icon(Icons.image_outlined, color: Color(0xFF94A3B8)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.sku,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0B1C30),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatCurrency(product.price),
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0058A7),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.inventory_2_outlined, size: 16, color: Color(0xFF64748B)),
                    const SizedBox(width: 4),
                    Text(
                      product.recipeCapacity > 0
                          ? 'Tồn: ${product.stock} | Chế biến: +${product.recipeCapacity}'
                          : 'Tồn kho: ${product.stock}',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
                _buildStatusBadge(product.isActive ? 'Đang bán' : 'Ngừng bán'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color text;

    switch (status) {
      case 'Đang bán':
        bg = const Color(0xFFE6F4EA);
        text = const Color(0xFF1E7E34);
        break;
      case 'Ngừng bán':
        bg = const Color(0xFFFEF3E7);
        text = const Color(0xFFE65100);
        break;
      case 'Hết hàng':
        bg = const Color(0xFFFEE2E2);
        text = const Color(0xFFDC2626);
        break;
      default:
        bg = const Color(0xFFE2E8F0);
        text = const Color(0xFF64748B);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status,
        style: GoogleFonts.inter(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: text,
        ),
      ),
    );
  }

  Widget _buildSummaryCard(String title, String value, String unit) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0058A7),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                unit,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String text, bool isActive, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF0058A7) : const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive ? const Color(0xFF0058A7) : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          text,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
            color: isActive ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  // Left panel logic moved to main layout for flat 30/40/30 split

  Widget _buildSearchAndCustomerBar(POSState state, POSNotifier notifier) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: Colors.white,
      child: Row(
        children: [
          Expanded(
            child: _buildSearchField(notifier),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildCustomerField(state, notifier),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(POSNotifier notifier) {
    return SizedBox(
      height: 40,
      child: TextField(
        controller: _searchController,
        onChanged: (value) => notifier.setSearchQuery(value),
        decoration: InputDecoration(
          hintText: 'Tìm sản phẩm...',
          hintStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B)),
          prefixIcon: const Icon(Icons.search, size: 18, color: Color(0xFF717784)),
          suffixIcon: _searchController.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    _searchController.clear();
                    notifier.setSearchQuery('');
                    setState(() {});
                  },
                  child: const Icon(Icons.close, size: 18, color: Color(0xFF64748B)),
                )
              : null,
          filled: true,
          fillColor: const Color(0xFFEFF4FF),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFC1C6D5)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFFC1C6D5)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: const BorderSide(color: Color(0xFF0058A7), width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0), // Centered vertically
        ),
        style: GoogleFonts.inter(fontSize: 14),
        textAlignVertical: TextAlignVertical.center,
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]')),
        ],
      ),
    );
  }

  Widget _buildCustomerField(POSState state, POSNotifier notifier) {
    final hasCustomer = state.customerName.isNotEmpty;
    return GestureDetector(
      onTap: () => _showCustomerDialog(state, notifier),
      child: Container(
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFEFF4FF),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFFC1C6D5)),
        ),
        child: Row(
          children: [
            Icon(
              hasCustomer ? Icons.person : Icons.person_add_outlined,
              size: 18,
              color: hasCustomer ? const Color(0xFF0058A7) : const Color(0xFF64748B),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                hasCustomer ? state.customerName : 'Khách lẻ',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: hasCustomer ? const Color(0xFF0B1C30) : const Color(0xFF64748B),
                  fontWeight: hasCustomer ? FontWeight.w600 : FontWeight.w400,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (hasCustomer)
              GestureDetector(
                onTap: () {
                  notifier.setCustomerName('');
                  notifier.setCustomerPhone('');
                  _customerNameController.clear();
                  _customerPhoneController.clear();
                },
                child: const Icon(Icons.close, size: 16, color: Color(0xFF64748B)),
              )
            else
              const Icon(Icons.expand_more, size: 18, color: Color(0xFF717784)),
          ],
        ),
      ),
    );
  }

  void _showCustomerDialog(POSState state, POSNotifier notifier) {
    _customerNameController.text = state.customerName;
    _customerPhoneController.text = state.customerPhone;

    // Danh sách khách hàng đã có, lấy từ lịch sử đơn hàng để gợi ý.
    final knownOrders = ref.read(orderHistoryNotifierProvider).orders;
    final Map<String, Order> byPhone = {};
    final Map<String, Order> byName = {};
    for (final o in knownOrders) {
      final phone = o.customerPhone.trim();
      final name = o.customerName.trim();
      if (phone.isNotEmpty && !byPhone.containsKey(phone)) {
        byPhone[phone] = o;
      }
      if (name.isNotEmpty && name != 'Khách lẻ' && !byName.containsKey(name)) {
        byName[name] = o;
      }
    }

    List<Order> nameSuggestions = [];
    Order? phoneMatch;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          void onNameChanged(String text) {
            final query = text.trim().toLowerCase();
            setDialogState(() {
              if (query.isEmpty) {
                nameSuggestions = [];
              } else {
                nameSuggestions = byName.values
                    .where((o) => o.customerName.toLowerCase().contains(query))
                    .take(5)
                    .toList();
              }
            });
          }

          void onPhoneChanged(String text) {
            final phone = text.trim();
            setDialogState(() {
              phoneMatch = phone.isNotEmpty ? byPhone[phone] : null;
            });
          }

          void selectSuggestion(Order o) {
            _customerNameController.text = o.customerName;
            _customerPhoneController.text = o.customerPhone;
            setDialogState(() {
              nameSuggestions = [];
              phoneMatch = null;
            });
          }

          return GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            behavior: HitTestBehavior.translucent,
            child: Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              insetPadding: const EdgeInsets.symmetric(horizontal: 80, vertical: 24),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Thông tin khách hàng',
                        style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _customerNameController,
                        autofocus: true,
                        onChanged: onNameChanged,
                        decoration: InputDecoration(
                          labelText: 'Tên khách hàng',
                          hintText: 'Để trống = Khách lẻ',
                          hintStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B)),
                          prefixIcon: const Icon(Icons.person, size: 20),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                        style: GoogleFonts.inter(fontSize: 14),
                      ),
                      if (nameSuggestions.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          decoration: BoxDecoration(
                            border: Border.all(color: const Color(0xFFC1C6D5)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: nameSuggestions.map((o) {
                              return ListTile(
                                dense: true,
                                leading: const Icon(Icons.person_outline, size: 18),
                                title: Text(o.customerName, style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w600)),
                                subtitle: o.customerPhone.trim().isNotEmpty
                                    ? Text(o.customerPhone, style: GoogleFonts.inter(fontSize: 12))
                                    : null,
                                onTap: () => selectSuggestion(o),
                              );
                            }).toList(),
                          ),
                        ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _customerPhoneController,
                        keyboardType: TextInputType.phone,
                        onChanged: onPhoneChanged,
                        decoration: InputDecoration(
                          labelText: 'Số điện thoại',
                          hintText: 'VD: 0901234567',
                          hintStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF64748B)),
                          prefixIcon: const Icon(Icons.phone, size: 20),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        ),
                        style: GoogleFonts.inter(fontSize: 14),
                        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      ),
                      if (phoneMatch != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: GestureDetector(
                            onTap: () => selectSuggestion(phoneMatch!),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF4FF),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: const Color(0xFFDCE9FF)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.info_outline, size: 16, color: Color(0xFF0058A7)),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      'SĐT đã có khách: ${phoneMatch!.customerName}. Bấm để chọn.',
                                      style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF0058A7)),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            child: Text('Hủy', style: GoogleFonts.inter(color: const Color(0xFF717784))),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            onPressed: () {
                              notifier.setCustomerName(_customerNameController.text.trim());
                              notifier.setCustomerPhone(_customerPhoneController.text.trim());
                              Navigator.pop(dialogContext);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0070D2),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            child: Text('Lưu', style: GoogleFonts.inter(fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildProductGrid(POSState state, POSNotifier notifier) {
    final products = notifier.activeFilteredProducts;
    
    return Container(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Sản phẩm',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF0B1C30),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '${products.length} sản phẩm',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF717784),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: products.isEmpty
                ? _buildEmptyProductList()
                : _buildProductList(products, notifier),
          ),
        ],
      ),
    );
  }

  Widget _buildProductList(List<Product> products, POSNotifier notifier) {
    return GridView.builder(
      padding: const EdgeInsets.all(4),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
        childAspectRatio: 0.75,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductCard(product, notifier);
      },
    );
  }

  Widget _buildProductCard(Product product, POSNotifier notifier) {
    return GestureDetector(
      onTap: () => notifier.addToCart(product),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 3,
              child: Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color(0xFFF8F9FF),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
                child: product.imagePaths.isNotEmpty
                    ? ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                        child: Image.file(
                          File(product.imagePaths.first),
                          width: double.infinity,
                          height: double.infinity,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Center(
                              child: Icon(
                                Icons.inventory_2_outlined,
                                size: 26,
                                color: Colors.grey[400],
                              ),
                            );
                          },
                        ),
                      )
                    : Center(
                        child: Icon(
                          Icons.inventory_2_outlined,
                          size: 26,
                          color: Colors.grey[400],
                        ),
                      ),
              ),
            ),
            Expanded(
              flex: 7,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF0B1C30),
                        height: 1.2,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.sku,
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        color: const Color(0xFF717784),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      product.recipeCapacity > 0
                          ? 'Tồn: ${product.stock} | +${product.recipeCapacity}'
                          : 'Tồn: ${product.stock}',
                      style: GoogleFonts.inter(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: (product.stock + product.recipeCapacity) < 5 ? Colors.red : const Color(0xFF717784),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _formatCurrency(product.price),
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF0058A7),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyProductList() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Không tìm thấy sản phẩm',
              style: GoogleFonts.inter(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartTable(POSState state, POSNotifier notifier) {
    return Container(
      padding: const EdgeInsets.all(8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFC1C6D5)),
        ),
        child: Column(
          children: [
            _buildTableHeader(),
            Expanded(
              child: state.cartItems.isEmpty
                  ? _buildEmptyCart()
                  : _buildCartItems(state, notifier),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: const BoxDecoration(
        color: Color(0xFFEFF4FF),
        border: Border(bottom: BorderSide(color: Color(0xFFC1C6D5))),
      ),
      child: const Row(
        children: [
          Expanded(flex: 40, child: _HeaderCell('Sản phẩm')),
          Expanded(flex: 25, child: _HeaderCell('SL', align: TextAlign.center)),
          Expanded(flex: 25, child: _HeaderCell('T.Tiền', align: TextAlign.right)),
          Expanded(flex: 10, child: SizedBox.shrink()),
        ],
      ),
    );
  }

  Widget _buildEmptyCart() {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Giỏ hàng trống',
              style: GoogleFonts.inter(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCartItems(POSState state, POSNotifier notifier) {
    return ListView.builder(
      itemCount: state.cartItems.length,
      itemBuilder: (context, index) {
        final item = state.cartItems[index];
        return _buildCartItem(item, notifier);
      },
    );
  }

  Widget _buildCartItem(CartItem item, POSNotifier notifier) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFC1C6D5))),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 40,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  item.product.name,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0B1C30),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  _formatCurrency(item.product.price),
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    color: const Color(0xFF717784),
                  ),
                ),
              ],
            ),
          ),
          // Quantity Controls
          Expanded(
            flex: 25,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () => notifier.updateCartItemQuantity(item.product.id, item.quantity - 1),
                  child: const Icon(Icons.remove_circle_outline, size: 14, color: Color(0xFF0058A7)),
                ),
                const SizedBox(width: 4),
                Text(
                  item.quantity.toString(),
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0B1C30),
                  ),
                ),
                const SizedBox(width: 4),
                GestureDetector(
                  onTap: item.quantity >= (item.product.stock + item.product.recipeCapacity)
                    ? null 
                    : () => notifier.updateCartItemQuantity(item.product.id, item.quantity + 1),
                  child: Icon(
                    Icons.add_circle_outline, 
                    size: 14, 
                    color: item.quantity >= (item.product.stock + item.product.recipeCapacity) ? Colors.grey : const Color(0xFF0058A7)
                  ),
                ),
              ],
            ),
          ),
          // Subtotal
          Expanded(
            flex: 25,
            child: Text(
              _formatCurrency(item.subtotal),
              textAlign: TextAlign.right,
              style: GoogleFonts.inter(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0B1C30),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          // Delete Button
          Expanded(
            flex: 10,
            child: Center(
              child: GestureDetector(
                onTap: () => notifier.removeFromCart(item.product.id),
                child: const Icon(Icons.delete_outline, size: 16, color: Color(0xFFBA1A1A)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityControl(CartItem item, POSNotifier notifier) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildQuantityButton(
          Icons.remove,
          () => notifier.updateCartItemQuantity(item.product.id, item.quantity - 1),
        ),
        SizedBox(
          width: 20,
          child: Text(
            item.quantity.toString(),
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0B1C30),
            ),
          ),
        ),
        _buildQuantityButton(
          Icons.add,
          () => notifier.updateCartItemQuantity(item.product.id, item.quantity + 1),
        ),
      ],
    );
  }

  Widget _buildQuantityButton(IconData icon, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          color: const Color(0xFFDCE9FF),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, size: 14, color: const Color(0xFF0058A7)),
      ),
    );
  }

  Widget _buildRightPanel(POSState state, POSNotifier notifier) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTotalSection(state, notifier),
                  const SizedBox(height: 12),
                  _buildBillDetails(state, notifier),
                  const SizedBox(height: 12),
                  _buildPaymentStatus(state, notifier),
                  const SizedBox(height: 12),
                  _buildPaidAmountSection(state, notifier),
                  const SizedBox(height: 8),
                  if (state.paymentStatus == 'partial' || state.paymentStatus == 'debt')
                    _buildRemainingAmount(state),
                  const SizedBox(height: 12),
                  _buildNoteSection(state, notifier),
                ],
              ),
            ),
          ),
          _buildCheckoutButton(state, notifier),
        ],
      ),
    );
  }

  Widget _buildTotalSection(POSState state, POSNotifier notifier) {
    return Row(
      children: [
        Flexible(
          child: Text(
            'Tổng đơn hàng',
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: const Color(0xFF0B1C30),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerRight,
            child: Text(
              _formatCurrency(notifier.totalAmount),
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF0058A7),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBillDetails(POSState state, POSNotifier notifier) {
    return Column(
      children: [
        _buildDetailRow('Tổng tiền hàng (${state.cartItems.length} SP)', _formatCurrency(notifier.totalAmount)),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Giảm giá',
              style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF717784)),
            ),
            Row(
              children: [
                SizedBox(
                  width: 80,
                  child: TextField(
                    controller: _discountController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.right,
                    decoration: const InputDecoration(
                      border: UnderlineInputBorder(),
                      isDense: true,
                      contentPadding: EdgeInsets.symmetric(vertical: 4),
                    ),
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                    onChanged: (value) {
                      final parsed = int.tryParse(value) ?? 0;
                      if (state.discountType == 'percent' && parsed > 100) {
                        _discountController.text = '100';
                        _discountController.selection = TextSelection.fromPosition(
                          TextPosition(offset: _discountController.text.length),
                        );
                        notifier.setDiscount(100);
                      } else if (state.discountType == 'amount' && parsed > notifier.totalAmount) {
                        final maxDiscount = notifier.totalAmount;
                        _discountController.text = maxDiscount.toString();
                        _discountController.selection = TextSelection.fromPosition(
                          TextPosition(offset: _discountController.text.length),
                        );
                        notifier.setDiscount(maxDiscount);
                      } else {
                        notifier.setDiscount(parsed);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF4FF),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: state.discountType,
                      isDense: true,
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF0058A7),
                      ),
                      icon: const Icon(Icons.expand_more, size: 14, color: Color(0xFF0058A7)),
                      items: const [
                        DropdownMenuItem(value: 'amount', child: Text('VND')),
                        DropdownMenuItem(value: 'percent', child: Text('%')),
                      ],
                      onChanged: (value) {
                        if (value == null) {
                          return;
                        }
                        notifier.setDiscountType(value);
                        _discountController.clear();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        const Divider(height: 1, color: Color(0xFFE2E8F0)),
        const SizedBox(height: 12),
        Row(
          children: [
            Flexible(
              child: Text(
                'Khách cần trả',
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0B1C30),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerRight,
                child: Text(
                  _formatCurrency(notifier.finalAmount),
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0058A7),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      children: [
        Flexible(
          child: Text(
            label,
            style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF717784)),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentStatus(POSState state, POSNotifier notifier) {
    final hasCustomer = state.customerName.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Trạng thái thanh toán',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF717784),
            letterSpacing: 0.05,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildPaymentButton('Đã trả', 'paid', state, notifier),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildPaymentButton('Tạm ứng', 'partial', state, notifier, enabled: hasCustomer),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildPaymentButton('Nợ', 'debt', state, notifier, enabled: hasCustomer),
            ),
          ],
        ),
        if (!hasCustomer)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              'Khách lẻ không được ghi nợ/tạm ứng. Vui lòng nhập tên khách hàng.',
              style: GoogleFonts.inter(fontSize: 11, color: const Color(0xFFDC2626)),
            ),
          ),
      ],
    );
  }

  Widget _buildPaymentButton(String label, String value, POSState state, POSNotifier notifier, {bool enabled = true}) {
    final isSelected = state.paymentStatus == value;
    return GestureDetector(
      onTap: enabled
          ? () => notifier.setPaymentStatus(value)
          : null,
      child: Opacity(
        opacity: enabled ? 1.0 : 0.4,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF0070D2) : Colors.white,
            border: Border.all(
              color: isSelected ? const Color(0xFF0070D2) : const Color(0xFFC1C6D5),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : const Color(0xFF717784),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaidAmountSection(POSState state, POSNotifier notifier) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF4FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFDCE9FF)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Khách thanh toán',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF0B1C30),
                ),
              ),
              const Icon(Icons.payments, size: 16, color: Color(0xFF0058A7)),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _paidAmountController,
            keyboardType: TextInputType.number,
            readOnly: state.paymentStatus != 'partial',
            decoration: InputDecoration(
              filled: true,
              fillColor: state.paymentStatus != 'partial' ? const Color(0xFFF1F5F9) : Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFC1C6D5)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFC1C6D5)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF0058A7), width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            ),
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF0058A7),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            onChanged: (value) {
              notifier.setPaidAmount(int.tryParse(value) ?? 0);
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildPaymentMethodButton('Tiền mặt', 'cash', state, notifier),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildPaymentMethodButton('Chuyển khoản', 'transfer', state, notifier),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildPaymentMethodButton('Quẹt thẻ', 'card', state, notifier),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNoteSection(POSState state, POSNotifier notifier) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.note_add_outlined, size: 16, color: Color(0xFF717784)),
              const SizedBox(width: 8),
              Text(
                'Ghi chú đơn hàng',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF717784),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _noteController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: 'Nhập ghi chú cho đơn hàng...',
              hintStyle: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF94A3B8)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Color(0xFF0058A7), width: 1.5),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            ),
            style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF1E293B)),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodButton(String label, String method, POSState state, POSNotifier notifier) {
    final isSelected = state.paymentMethod == method;
    return GestureDetector(
      onTap: () => notifier.setPaymentMethod(method),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0058A7) : Colors.white,
          border: Border.all(color: isSelected ? const Color(0xFF0058A7) : const Color(0xFFC1C6D5)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
            color: isSelected ? Colors.white : const Color(0xFF717784),
          ),
        ),
      ),
    );
  }

  Widget _buildRemainingAmount(POSState state) {
    final notifier = ref.read(posNotifierProvider.notifier);
    final isOverpaid = state.paidAmount > notifier.finalAmount;
    final displayAmount = isOverpaid 
        ? state.paidAmount - notifier.finalAmount 
        : notifier.remainingAmount;
        
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isOverpaid ? const Color(0xFFE8F5E9) : const Color(0xFFFFDAD6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isOverpaid ? 'Tiền thừa trả khách:' : 'Còn thiếu:',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: isOverpaid ? const Color(0xFF1B5E20) : const Color(0xFF93000A),
            ),
          ),
          Text(
            _formatCurrency(displayAmount),
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: isOverpaid ? const Color(0xFF1B5E20) : const Color(0xFF93000A),
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCheckoutButton(POSState state, POSNotifier notifier) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
      ),
      child: SizedBox(
        height: 44,
        width: double.infinity,
        child: ElevatedButton(
          onPressed: state.isProcessingOrder ? null : _handleCheckout,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0070D2),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
            ),
            elevation: 0,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (state.isProcessingOrder)
                const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
              else
                const Icon(Icons.point_of_sale, size: 18),
              const SizedBox(width: 8),
              Text(
                'Thanh toán',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleCheckout() async {
    final state = ref.read(posStateProvider);
    final notifier = ref.read(posNotifierProvider.notifier);
    
    if (state.cartItems.isEmpty) {
      _showErrorSnackBar(const ValidationFailure('Giỏ hàng trống'));
      return;
    }
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailScreen(state: state, notifier: notifier),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {Color? valueColor, bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF717784))),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.w700 : FontWeight.w600,
              color: valueColor ?? const Color(0xFF0B1C30),
            ),
          ),
        ],
      ),
    );
  }

  void _showErrorSnackBar(Failure failure) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(failure.message),
        backgroundColor: const Color(0xFFBA1A1A),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showSuccessSnackBar(dynamic order) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Hóa đơn #${order.id} đã được tạo và trừ kho thành công'),
        backgroundColor: const Color(0xFF1B6D24),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatCurrency(int amount) {
    return CurrencyFormatter.format(amount);
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  final TextAlign align;

  const _HeaderCell(this.text, {this.align = TextAlign.left});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: align,
      style: GoogleFonts.inter(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: const Color(0xFF717784),
        letterSpacing: 0.05,
      ),
    );
  }
}
