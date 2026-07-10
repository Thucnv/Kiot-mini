import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/data/di/injection_container.dart';
import 'package:kiotpro_pos/domain/entities/import_receipt.dart';
import 'package:kiotpro_pos/domain/entities/supplier.dart' as ent_sup;
import 'package:kiotpro_pos/presentation/widgets/form_widgets.dart';
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';
import 'package:kiotpro_pos/presentation/inventory/import_receipt_detail_screen.dart';

class CreateImportReceiptScreen extends ConsumerStatefulWidget {
  final int shopId;
  final ImportReceipt? duplicateReceipt;

  const CreateImportReceiptScreen({required this.shopId, this.duplicateReceipt, super.key});

  @override
  ConsumerState<CreateImportReceiptScreen> createState() => _CreateImportReceiptScreenState();
}

class _CreateImportReceiptScreenState extends ConsumerState<CreateImportReceiptScreen> {
  final TextEditingController _supplierController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  final TextEditingController _discountController = TextEditingController(text: '0');
  final List<ImportReceiptItem> _items = [];
  final Map<int, TextEditingController> _quantityControllers = {};
  final Map<int, TextEditingController> _priceControllers = {};
  
  List<ent_sup.Supplier> _suppliers = [];
  ent_sup.Supplier? _selectedSupplier;
  bool _isLoading = false;
  String _discountType = 'fixed';
  DateTime _receiptDate = DateTime.now();

  Future<void> _selectDateTime(BuildContext context) async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _receiptDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF0058A7),
              onPrimary: Colors.white,
              onSurface: Color(0xFF0B1C30),
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null && context.mounted) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_receiptDate),
        builder: (context, child) {
          return Theme(
            data: Theme.of(context).copyWith(
              colorScheme: const ColorScheme.light(
                primary: Color(0xFF0058A7),
                onPrimary: Colors.white,
                onSurface: Color(0xFF0B1C30),
              ),
            ),
            child: child!,
          );
        },
      );

      if (pickedTime != null && context.mounted) {
        setState(() {
          _receiptDate = DateTime(
            pickedDate.year,
            pickedDate.month,
            pickedDate.day,
            pickedTime.hour,
            pickedTime.minute,
          );
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _loadSuppliers();
    if (widget.duplicateReceipt != null) {
      final dup = widget.duplicateReceipt!;
      _supplierController.text = dup.supplier ?? '';
      
      // Parse discount and note
      final RegExp discountRegex = RegExp(r'\[Giảm giá: -(\d+)đ \(([^)]+)\)\]');
      final match = discountRegex.firstMatch(dup.note ?? '');
      String noteText = dup.note ?? '';
      if (match != null) {
        final amount = match.group(1) ?? '0';
        final desc = match.group(2) ?? '';
        _discountController.text = amount;
        _discountType = desc.contains('%') ? 'percent' : 'fixed';
        noteText = noteText.replaceAll(match.group(0)!, '').trim();
      }
      _noteController.text = noteText;

      for (final item in dup.items) {
        if (item.quantity > 0) {
          final newItem = item.copyWith(
            id: 0,
            receiptId: 0,
          );
          _items.add(newItem);
          _quantityControllers[newItem.itemId] = TextEditingController(text: newItem.quantity.toString());
          _priceControllers[newItem.itemId] = TextEditingController(text: newItem.costPrice.toString());
        }
      }
    }
  }

  Future<void> _loadSuppliers() async {
    final result = await ref.read(importReceiptRepositoryProvider).getSuppliers(widget.shopId);
    result.fold(
      (l) => null,
      (r) {
        setState(() {
          _suppliers = r;
        });
      },
    );
  }

  @override
  void dispose() {
    _supplierController.dispose();
    _noteController.dispose();
    _discountController.dispose();
    for (final controller in _quantityControllers.values) {
      controller.dispose();
    }
    for (final controller in _priceControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _showAddSupplierDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final addressCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Thêm mới nhà cung cấp',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
        ),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: 'Họ tên nhà cung cấp *',
                    labelStyle: GoogleFonts.inter(fontSize: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập họ tên' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Số điện thoại *',
                    labelStyle: GoogleFonts.inter(fontSize: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Vui lòng nhập số điện thoại' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: addressCtrl,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: InputDecoration(
                    labelText: 'Địa chỉ (Tùy chọn)',
                    labelStyle: GoogleFonts.inter(fontSize: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Hủy', style: GoogleFonts.inter(color: Colors.grey[600])),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0058A7),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              if (formKey.currentState?.validate() ?? false) {
                final newSupplier = ent_sup.Supplier(
                  id: 0,
                  shopId: widget.shopId,
                  name: nameCtrl.text.trim(),
                  phone: phoneCtrl.text.trim(),
                  address: addressCtrl.text.trim().isEmpty ? null : addressCtrl.text.trim(),
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );
                
                final result = await ref.read(importReceiptRepositoryProvider).createSupplier(newSupplier);
                result.fold(
                  (failure) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Lỗi: ${failure.message}'), backgroundColor: Colors.red),
                    );
                  },
                  (created) {
                    Navigator.pop(context);
                    _loadSuppliers().then((_) {
                      setState(() {
                        _selectedSupplier = _suppliers.firstWhere(
                          (s) => s.name == created.name && s.phone == created.phone,
                          orElse: () => created,
                        );
                        _supplierController.text = created.name;
                      });
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Đã thêm nhà cung cấp thành công')),
                    );
                  },
                );
              }
            },
            child: Text('Thêm', style: GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Tạo phiếu nhập hàng',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0F172A),
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Supplier Section
                  AppSection(
                    icon: Icons.business,
                    title: 'Nhà cung cấp',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: DropdownButtonFormField<ent_sup.Supplier>(
                                isExpanded: true,
                                initialValue: _selectedSupplier,
                                decoration: InputDecoration(
                                  labelText: 'Chọn nhà cung cấp',
                                  labelStyle: GoogleFonts.inter(fontSize: 13),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                ),
                                hint: Text('Chọn nhà cung cấp có sẵn...', style: GoogleFonts.inter(fontSize: 14)),
                                items: _suppliers.map((supplier) {
                                  return DropdownMenuItem<ent_sup.Supplier>(
                                    value: supplier,
                                    child: Text(
                                      '${supplier.name} - ${supplier.phone}',
                                      style: GoogleFonts.inter(fontSize: 14),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedSupplier = value;
                                    if (value != null) {
                                      _supplierController.text = value.name;
                                    }
                                  });
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              icon: const Icon(Icons.add_circle, color: Color(0xFF0058A7), size: 36),
                              onPressed: () => _showAddSupplierDialog(context),
                              tooltip: 'Thêm mới nhà cung cấp',
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ],
                        ),
                        if (_selectedSupplier != null && _selectedSupplier!.address != null) ...[
                          const SizedBox(height: 8),
                          Text(
                            'Địa chỉ: ${_selectedSupplier!.address}',
                            style: GoogleFonts.inter(fontSize: 12, color: const Color(0xFF64748B)),
                          ),
                        ]
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Date/Time Selection Section
                  AppSection(
                    icon: Icons.calendar_today_outlined,
                    title: 'Thời gian nhập hàng',
                    child: InkWell(
                      onTap: () => _selectDateTime(context),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.access_time_outlined, color: Color(0xFF0058A7), size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  DateFormat('dd/MM/yyyy HH:mm').format(_receiptDate),
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: const Color(0xFF0B1C30),
                                  ),
                                ),
                              ],
                            ),
                            Text(
                              'Thay đổi',
                              style: GoogleFonts.inter(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF0058A7),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Items Section
                  AppSection(
                    icon: Icons.inventory_2_outlined,
                    title: 'Danh sách hàng nhập',
                    child: Column(
                      children: [
                        if (_items.isEmpty)
                          Padding(
                            padding: const EdgeInsets.all(40),
                            child: Column(
                              children: [
                                Icon(Icons.layers_clear_outlined, size: 48, color: Colors.grey[300]),
                                const SizedBox(height: 12),
                                Text(
                                  'Chưa có hàng nào',
                                  style: GoogleFonts.inter(color: const Color(0xFF94A3B8)),
                                ),
                              ],
                            ),
                          )
                        else
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _items.length,
                            itemBuilder: (context, index) => _buildItemRow(index),
                          ),
                        const SizedBox(height: 12),
                        TextButton.icon(
                          onPressed: () => _showItemPicker(context),
                          icon: const Icon(Icons.add_circle, size: 20),
                          label: const Text('Thêm hàng...'),
                          style: TextButton.styleFrom(
                            foregroundColor: const Color(0xFF0058A7),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Note Section
                  AppSection(
                    icon: Icons.note_alt_outlined,
                    title: 'Ghi chú',
                    child: AppTextField(
                      label: '',
                      controller: _noteController,
                      maxLines: 3,
                      placeholder: 'Nhập ghi chú cho phiếu nhập...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Discount Section
                  AppSection(
                    icon: Icons.local_offer_outlined,
                    title: 'Giảm giá',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Toggle percent / fixed
                            Container(
                              height: 45,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _discountType = 'fixed';
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: _discountType == 'fixed' ? const Color(0xFF0058A7) : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'đ',
                                        style: GoogleFonts.inter(
                                          fontWeight: FontWeight.bold,
                                          color: _discountType == 'fixed' ? Colors.white : const Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        _discountType = 'percentage';
                                      });
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      decoration: BoxDecoration(
                                        color: _discountType == 'percentage' ? const Color(0xFF0058A7) : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '%',
                                        style: GoogleFonts.inter(
                                          fontWeight: FontWeight.bold,
                                          color: _discountType == 'percentage' ? Colors.white : const Color(0xFF64748B),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Discount value input
                            Expanded(
                              child: TextField(
                                controller: _discountController,
                                keyboardType: TextInputType.number,
                                decoration: InputDecoration(
                                  labelText: 'Giá trị giảm',
                                  labelStyle: GoogleFonts.inter(fontSize: 13),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                ),
                                style: GoogleFonts.inter(fontSize: 14),
                                onChanged: (val) {
                                  setState(() {});
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Total Summary details
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Tổng tiền hàng',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: const Color(0xFF64748B),
                              ),
                            ),
                            Text(
                              '${_calculateSubtotal()} đ',
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0B1C30),
                              ),
                            ),
                          ],
                        ),
                        if (_calculateDiscountAmount() > 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Giảm giá',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  color: const Color(0xFFE11D48),
                                ),
                              ),
                              Text(
                                '-${_calculateDiscountAmount()} đ',
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFE11D48),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const Divider(height: 24, thickness: 1),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Cần thanh toán',
                              style: GoogleFonts.inter(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF0B1C30),
                              ),
                            ),
                            Text(
                              '${_calculateTotal()} đ',
                              style: GoogleFonts.inter(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: const Color(0xFF0058A7),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: ElevatedButton.icon(
            onPressed: _items.isEmpty ? null : _handleSave,
            icon: const Icon(Icons.save, color: Colors.white),
            label: const Text(
              'Lưu phiếu nhập',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0058A7),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              disabledBackgroundColor: Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItemRow(int index) {
    final item = _items[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FE),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: item.itemType == 'material' ? const Color(0xFFEFF6FF) : const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            item.itemType == 'material' ? 'NL' : 'HH',
                            style: GoogleFonts.inter(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: item.itemType == 'material' ? const Color(0xFF3B82F6) : const Color(0xFF16A34A),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.itemName ?? 'Unknown',
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0B1C30),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.itemSku ?? '',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                onPressed: () {
                  setState(() {
                    _items.removeAt(index);
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Số lượng',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  onChanged: (value) {
                    final qty = int.tryParse(value) ?? 0;
                    setState(() {
                      _items[index] = _items[index].copyWith(quantity: qty, originalQuantity: qty, subtotal: qty * item.costPrice);
                    });
                  },
                  controller: _quantityControllers[item.itemId],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: 'Đơn giá',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  onChanged: (value) {
                    final price = int.tryParse(value) ?? 0;
                    setState(() {
                      _items[index] = _items[index].copyWith(costPrice: price, subtotal: price * item.quantity);
                    });
                  },
                  controller: _priceControllers[item.itemId],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 60,
                alignment: Alignment.center,
                child: Text(
                  item.unit,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showItemPicker(BuildContext context) async {
    final productRepo = ref.read(productRepositoryProvider);
    final materialsResult = await productRepo.getMaterials(widget.shopId);
    final productsResult = await productRepo.getProducts(widget.shopId);

    materialsResult.fold(
      (l) => null,
      (materials) {
        productsResult.fold(
          (l) => null,
          (products) {
            // Only allow products that do not require a recipe
            final nonRecipeProducts = products.where((p) => !p.isRecipeRequired).toList();

            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (context) => DefaultTabController(
                length: 2,
                child: Container(
                  height: MediaQuery.of(context).size.height * 0.7,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  ),
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Chọn hàng hóa nhập',
                              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                          ],
                        ),
                      ),
                      TabBar(
                        labelColor: const Color(0xFF0058A7),
                        unselectedLabelColor: const Color(0xFF64748B),
                        indicatorColor: const Color(0xFF0058A7),
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
                        tabs: const [
                          Tab(text: 'Nguyên liệu'),
                          Tab(text: 'Hàng hóa'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            // Tab 1: Materials
                            materials.isEmpty
                                ? const Center(child: Text('Chưa có nguyên liệu nào'))
                                : ListView.builder(
                                    itemCount: materials.length,
                                    itemBuilder: (context, index) {
                                      final material = materials[index];
                                      return ListTile(
                                        title: Text(material.name, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                                        subtitle: Text('SKU: ${material.sku} - Đơn vị: ${material.unit}', style: GoogleFonts.inter()),
                                        trailing: const Icon(Icons.add_circle_outline, color: Color(0xFF0058A7)),
                                        onTap: () {
                                          setState(() {
                                            final existingIndex = _items.indexWhere(
                                              (item) => item.itemId == material.id && item.itemType == 'material',
                                            );
                                            if (existingIndex != -1) {
                                              final existingItem = _items[existingIndex];
                                              final newQty = existingItem.quantity + 1;
                                              _items[existingIndex] = existingItem.copyWith(
                                                quantity: newQty,
                                                originalQuantity: newQty,
                                                subtotal: newQty * existingItem.costPrice,
                                              );
                                              _quantityControllers[material.id]?.text = newQty.toString();
                                            } else {
                                              final newItem = ImportReceiptItem(
                                                id: 0,
                                                receiptId: 0,
                                                itemId: material.id,
                                                itemType: 'material',
                                                quantity: 1,
                                                originalQuantity: 1,
                                                costPrice: 0,
                                                subtotal: 0,
                                                unit: material.unit,
                                                createdAt: DateTime.now(),
                                                itemName: material.name,
                                                itemSku: material.sku,
                                              );
                                              _items.add(newItem);
                                              _quantityControllers[material.id] = TextEditingController(text: '1');
                                              _priceControllers[material.id] = TextEditingController(text: '0');
                                            }
                                          });
                                          Navigator.pop(context);
                                        },
                                      );
                                    },
                                  ),
                            // Tab 2: Non-Recipe Products
                            nonRecipeProducts.isEmpty
                                ? const Center(child: Text('Chưa có hàng hóa không công thức nào'))
                                : ListView.builder(
                                    itemCount: nonRecipeProducts.length,
                                    itemBuilder: (context, index) {
                                      final prod = nonRecipeProducts[index];
                                      return ListTile(
                                        title: Text(prod.name, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                                        subtitle: Text('SKU: ${prod.sku} - Đơn vị: ${prod.unit ?? 'cái'}', style: GoogleFonts.inter()),
                                        trailing: const Icon(Icons.add_circle_outline, color: Color(0xFF0058A7)),
                                        onTap: () {
                                          setState(() {
                                            final existingIndex = _items.indexWhere(
                                              (item) => item.itemId == prod.id && item.itemType == 'product',
                                            );
                                            if (existingIndex != -1) {
                                              final existingItem = _items[existingIndex];
                                              final newQty = existingItem.quantity + 1;
                                              _items[existingIndex] = existingItem.copyWith(
                                                quantity: newQty,
                                                originalQuantity: newQty,
                                                subtotal: newQty * existingItem.costPrice,
                                              );
                                              _quantityControllers[prod.id]?.text = newQty.toString();
                                            } else {
                                              final newItem = ImportReceiptItem(
                                                id: 0,
                                                receiptId: 0,
                                                itemId: prod.id,
                                                itemType: 'product',
                                                quantity: 1,
                                                originalQuantity: 1,
                                                costPrice: prod.costPrice,
                                                subtotal: prod.costPrice,
                                                unit: prod.unit ?? 'cái',
                                                createdAt: DateTime.now(),
                                                itemName: prod.name,
                                                itemSku: prod.sku,
                                              );
                                              _items.add(newItem);
                                              _quantityControllers[prod.id] = TextEditingController(text: '1');
                                              _priceControllers[prod.id] = TextEditingController(text: prod.costPrice.toString());
                                            }
                                          });
                                          Navigator.pop(context);
                                        },
                                      );
                                    },
                                  ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  int _calculateSubtotal() {
    return _items.fold(0, (sum, item) => sum + item.subtotal);
  }

  int _calculateDiscountAmount() {
    final subtotal = _calculateSubtotal();
    final discountVal = int.tryParse(_discountController.text) ?? 0;
    if (_discountType == 'percentage') {
      return (subtotal * discountVal / 100).round();
    } else {
      return discountVal;
    }
  }

  int _calculateTotal() {
    final subtotal = _calculateSubtotal();
    final discountAmount = _calculateDiscountAmount();
    final total = subtotal - discountAmount;
    return total < 0 ? 0 : total;
  }

  Future<void> _handleSave() async {
    setState(() => _isLoading = true);
    
    try {
      final discountAmt = _calculateDiscountAmount();
      String finalNote = _noteController.text.trim();
      if (discountAmt > 0) {
        final discountDesc = _discountType == 'percentage'
            ? '${_discountController.text}%'
            : '${_discountController.text}đ';
        if (finalNote.isNotEmpty) {
          finalNote = '$finalNote\n[Giảm giá: -$discountAmtđ ($discountDesc)]';
        } else {
          finalNote = '[Giảm giá: -$discountAmtđ ($discountDesc)]';
        }
      }

      final receipt = ImportReceipt(
        id: 0,
        shopId: widget.shopId,
        receiptCode: '',
        supplier: _supplierController.text.isEmpty ? null : _supplierController.text,
        note: finalNote.isEmpty ? null : finalNote,
        totalAmount: _calculateTotal(),
        status: 'completed',
        receiptDate: _receiptDate,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        items: _items,
      );

      final result = await ref.read(importReceiptRepositoryProvider).createImportReceipt(receipt, widget.shopId);
      
      if (mounted) {
        result.fold(
          (failure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(failure.message), backgroundColor: Colors.red),
            );
          },
          (success) {
            ref.read(authNotifierProvider.notifier).triggerAutoBackup();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Đã tạo phiếu nhập thành công')),
            );
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ImportReceiptDetailScreen(
                  receipt: success,
                  shopId: widget.shopId,
                ),
              ),
            );
          },
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Lỗi: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
