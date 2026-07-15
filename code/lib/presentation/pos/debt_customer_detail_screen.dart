import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/core/utils/invoice_utils.dart';
import 'package:kiotpro_pos/domain/entities/customer.dart';
import 'package:kiotpro_pos/presentation/pos/pos_provider.dart';
import 'package:kiotpro_pos/presentation/pos/debt_payment_screen.dart';
import 'package:kiotpro_pos/presentation/pos/past_order_detail_screen.dart';

class DebtCustomerDetailScreen extends ConsumerStatefulWidget {
  final String customerName;
  final String customerPhone;

  const DebtCustomerDetailScreen({
    super.key,
    required this.customerName,
    required this.customerPhone,
  });

  @override
  ConsumerState<DebtCustomerDetailScreen> createState() =>
      _DebtCustomerDetailScreenState();
}

class _DebtCustomerDetailScreenState
    extends ConsumerState<DebtCustomerDetailScreen> {
  // Track giá trị hiện tại sau khi edit
  late String _displayName;
  late String _displayPhone;
  Customer? _customerProfile; // ghi chú riêng của khách

  @override
  void initState() {
    super.initState();
    _displayName = widget.customerName;
    _displayPhone = widget.customerPhone;
    _loadCustomerProfile();
  }

  Future<void> _loadCustomerProfile() async {
    final profile = await ref
        .read(orderHistoryNotifierProvider.notifier)
        .getCustomerByPhone(_displayPhone);
    if (mounted) {
      setState(() {
        _customerProfile = profile;
      });
    }
  }

  String _formatCurrency(int amount) {
    return NumberFormat.currency(
            locale: 'vi_VN', symbol: 'đ', decimalDigits: 0)
        .format(amount)
        .trim();
  }

  String _formatDateTime(DateTime dt) {
    return DateFormat('HH:mm dd/MM/yyyy').format(dt);
  }

  /// Mở dialog chỉnh sửa thông tin khách hàng
  Future<void> _showEditCustomerDialog() async {
    final nameCtrl = TextEditingController(text: _displayName);
    final phoneCtrl = TextEditingController(text: _displayPhone);
    final noteCtrl =
        TextEditingController(text: _customerProfile?.note ?? '');

    String? errorText;
    bool isSaving = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              contentPadding: EdgeInsets.zero,
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
                      decoration: const BoxDecoration(
                        color: Color(0xFF0058A7),
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.edit_outlined,
                              color: Colors.white, size: 22),
                          const SizedBox(width: 10),
                          Text(
                            'Chỉnh sửa thông tin khách',
                            style: GoogleFonts.inter(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: isSaving
                                ? null
                                : () => Navigator.pop(dialogContext),
                            child: const Icon(Icons.close,
                                color: Colors.white70, size: 20),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Error banner
                          if (errorText != null) ...[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEE2E2),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                    color: const Color(0xFFFCA5A5)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline,
                                      color: Color(0xFFDC2626), size: 18),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      errorText!,
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: const Color(0xFFDC2626),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // Tên khách hàng
                          _buildFieldLabel('Tên khách hàng'),
                          const SizedBox(height: 6),
                          _buildTextField(
                            controller: nameCtrl,
                            hint: 'Nhập tên khách hàng',
                            icon: Icons.person_outline,
                            enabled: !isSaving,
                          ),
                          const SizedBox(height: 16),

                          // Số điện thoại
                          _buildFieldLabel('Số điện thoại'),
                          const SizedBox(height: 6),
                          _buildTextField(
                            controller: phoneCtrl,
                            hint: 'Nhập số điện thoại',
                            icon: Icons.phone_outlined,
                            keyboardType: TextInputType.phone,
                            enabled: !isSaving,
                          ),
                          const SizedBox(height: 16),

                          // Ghi chú riêng
                          _buildFieldLabel('Ghi chú'),
                          const SizedBox(height: 4),
                          Text(
                            'Địa chỉ, cách liên hệ, hoặc bất kỳ thông tin nào về khách',
                            style: GoogleFonts.inter(
                              fontSize: 11,
                              color: const Color(0xFF94A3B8),
                            ),
                          ),
                          const SizedBox(height: 6),
                          _buildTextField(
                            controller: noteCtrl,
                            hint:
                                'VD: 123 Nguyễn Trãi, Q.1 | Gọi trước khi giao',
                            icon: Icons.sticky_note_2_outlined,
                            maxLines: 3,
                            enabled: !isSaving,
                          ),
                        ],
                      ),
                    ),

                    // Actions
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: isSaving
                                  ? null
                                  : () => Navigator.pop(dialogContext),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                    color: Color(0xFFCBD5E1)),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                                minimumSize: const Size(0, 44),
                              ),
                              child: Text('Hủy',
                                  style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: const Color(0xFF64748B))),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: isSaving
                                  ? null
                                  : () async {
                                      final newName = nameCtrl.text.trim();
                                      final newPhone = phoneCtrl.text.trim();
                                      final note = noteCtrl.text;

                                      if (newName.isEmpty) {
                                        setDialogState(() {
                                          errorText =
                                              'Tên khách hàng không được để trống.';
                                        });
                                        return;
                                      }
                                      if (newPhone.isEmpty) {
                                        setDialogState(() {
                                          errorText =
                                              'Số điện thoại không được để trống.';
                                        });
                                        return;
                                      }

                                      setDialogState(() {
                                        isSaving = true;
                                        errorText = null;
                                      });

                                      try {
                                        await ref
                                            .read(orderHistoryNotifierProvider
                                                .notifier)
                                            .updateCustomerInfo(
                                              oldPhone: _displayPhone,
                                              newName: newName,
                                              newPhone: newPhone,
                                              note: note,
                                            );

                                        if (mounted) {
                                          setState(() {
                                            _displayName = newName;
                                            _displayPhone = newPhone;
                                            _customerProfile =
                                                (_customerProfile ?? Customer(
                                                      id: 0,
                                                      shopId: 0,
                                                      name: newName,
                                                      phone: newPhone,
                                                      createdAt: DateTime.now(),
                                                      updatedAt: DateTime.now(),
                                                    ))
                                                    .copyWith(
                                                  name: newName,
                                                  phone: newPhone,
                                                  note: note.trim().isEmpty
                                                      ? null
                                                      : note.trim(),
                                                  clearNote:
                                                      note.trim().isEmpty,
                                                );
                                          });
                                        }

                                        if (dialogContext.mounted) {
                                          Navigator.pop(dialogContext);
                                        }

                                        if (mounted) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Row(
                                                children: [
                                                  const Icon(
                                                      Icons.check_circle,
                                                      color: Colors.white,
                                                      size: 18),
                                                  const SizedBox(width: 8),
                                                  Text(
                                                    'Đã cập nhật thông tin khách hàng',
                                                    style: GoogleFonts.inter(
                                                        fontSize: 13,
                                                        fontWeight:
                                                            FontWeight.w500),
                                                  ),
                                                ],
                                              ),
                                              backgroundColor:
                                                  const Color(0xFF10B981),
                                              behavior:
                                                  SnackBarBehavior.floating,
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          8)),
                                              duration: const Duration(
                                                  seconds: 2),
                                            ),
                                          );
                                        }
                                      } catch (e) {
                                        setDialogState(() {
                                          isSaving = false;
                                          errorText = e
                                              .toString()
                                              .replaceFirst(
                                                  'Exception: ', '');
                                        });
                                      }
                                    },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0058A7),
                                foregroundColor: Colors.white,
                                minimumSize: const Size(0, 44),
                                shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8)),
                                elevation: 0,
                              ),
                              child: isSaving
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      'Lưu thay đổi',
                                      style: GoogleFonts.inter(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: GoogleFonts.inter(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: const Color(0xFF374151),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: enabled ? Colors.white : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        maxLines: maxLines,
        style: GoogleFonts.inter(fontSize: 14, color: const Color(0xFF1E293B)),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: GoogleFonts.inter(
              fontSize: 13, color: const Color(0xFFCBD5E1)),
          prefixIcon: maxLines == 1
              ? Icon(icon, size: 18, color: const Color(0xFF94A3B8))
              : null,
          contentPadding: maxLines > 1
              ? const EdgeInsets.all(14)
              : const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          border: InputBorder.none,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderHistoryNotifierProvider);

    // Filter unpaid bills for this customer (dùng _displayPhone để phản ánh SĐT mới sau edit).
    // Nếu khách không có SĐT, phải khớp thêm theo tên để không gộp nhầm với
    // các khách lẻ/khách khác không có SĐT.
    final trimmedPhone = _displayPhone.trim();
    final customerOrders = orderState.orders.where((o) {
      final isCustomer = trimmedPhone.isNotEmpty
          ? o.customerPhone.trim() == trimmedPhone
          : o.customerPhone.trim().isEmpty &&
              o.customerName.trim() == _displayName.trim();
      final hasDebt = o.remainingAmount > 0;
      final isSale = o.orderType == 'sale';
      return isCustomer && hasDebt && isSale;
    }).toList();

    // Sort by date descending
    customerOrders.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    // Calculate total debt for this customer
    final totalCustomerDebt =
        customerOrders.fold<int>(0, (sum, o) => sum + o.remainingAmount);

    final initials = _displayName.isNotEmpty
        ? _displayName.trim().split(' ').last.substring(0, 1).toUpperCase()
        : '?';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0058A7)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Chi tiết Công nợ',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0058A7),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              onPressed: _showEditCustomerDialog,
              icon: const Icon(Icons.edit_outlined, color: Color(0xFF0058A7)),
              tooltip: 'Chỉnh sửa thông tin khách',
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Customer Profile Info Card
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF0F172A).withValues(alpha: 0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: const Color(0xFF0058A7).withValues(alpha: 0.1),
                  child: Text(
                    initials,
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0058A7),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _displayName,
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.phone_outlined,
                              size: 14, color: Color(0xFF64748B)),
                          const SizedBox(width: 6),
                          Text(
                            _displayPhone,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              color: const Color(0xFF64748B),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      // Ghi chú riêng của khách (nếu có)
                      if (_customerProfile?.note != null &&
                          _customerProfile!.note!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF7ED),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: const Color(0xFFFED7AA)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(Icons.sticky_note_2_outlined,
                                  size: 13, color: Color(0xFFD97706)),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _customerProfile!.note!,
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: const Color(0xFF92400E),
                                    fontStyle: FontStyle.italic,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      _formatCurrency(totalCustomerDebt),
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFEF4444),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'TỔNG NỢ',
                      style: GoogleFonts.inter(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF94A3B8),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Title
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'DANH SÁCH HÓA ĐƠN CHƯA THANH TOÁN (${customerOrders.length})',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF64748B),
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Unpaid Orders List
          Expanded(
            child: customerOrders.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.check_circle_outline,
                            size: 56, color: Color(0xFF10B981)),
                        const SizedBox(height: 12),
                        Text(
                          'Khách hàng đã thanh toán hết nợ',
                          style: GoogleFonts.inter(
                            fontSize: 15,
                            color: const Color(0xFF64748B),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      16 + MediaQuery.of(context).padding.bottom,
                    ),
                    itemCount: customerOrders.length,
                    itemBuilder: (context, index) {
                      final order = customerOrders[index];
                      final invoiceNo = InvoiceUtils.formatInvoiceNo(
                          order.id, order.createdAt);
                      final isDebt = order.paidAmount == 0;

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    PastOrderDetailScreen(order: order),
                              ),
                            );
                          },
                          behavior: HitTestBehavior.opaque,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: const Color(0xFFE2E8F0)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      invoiceNo,
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: const Color(0xFF0058A7),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: isDebt
                                            ? const Color(0xFFFEE2E2)
                                            : const Color(0xFFFEF3C7),
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        isDebt
                                            ? 'Ghi nợ 100%'
                                            : 'Trả một phần',
                                        style: GoogleFonts.inter(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: isDebt
                                              ? const Color(0xFFEF4444)
                                              : const Color(0xFFD97706),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  _formatDateTime(order.createdAt),
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: const Color(0xFF94A3B8),
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const Divider(
                                    height: 24, color: Color(0xFFF1F5F9)),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('Tổng hóa đơn',
                                              style: GoogleFonts.inter(
                                                  fontSize: 11,
                                                  color: const Color(
                                                      0xFF64748B))),
                                          const SizedBox(height: 4),
                                          Text(
                                              _formatCurrency(
                                                  order.totalAmount),
                                              style: GoogleFonts.inter(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(
                                                      0xFF1E293B))),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('Đã trả',
                                              style: GoogleFonts.inter(
                                                  fontSize: 11,
                                                  color: const Color(
                                                      0xFF64748B))),
                                          const SizedBox(height: 4),
                                          Text(
                                              _formatCurrency(
                                                  order.paidAmount),
                                              style: GoogleFonts.inter(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: const Color(
                                                      0xFF10B981))),
                                        ],
                                      ),
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text('Còn nợ',
                                              style: GoogleFonts.inter(
                                                  fontSize: 11,
                                                  color: const Color(
                                                      0xFF64748B))),
                                          const SizedBox(height: 4),
                                          Text(
                                              _formatCurrency(
                                                  order.remainingAmount),
                                              style: GoogleFonts.inter(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w700,
                                                  color: const Color(
                                                      0xFFEF4444))),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                SizedBox(
                                  width: double.infinity,
                                  height: 38,
                                  child: OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              DebtPaymentScreen(order: order),
                                        ),
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                          color: Color(0xFF0058A7), width: 1.2),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      foregroundColor:
                                          const Color(0xFF0058A7),
                                    ),
                                    icon: const Icon(
                                        Icons.payments_outlined,
                                        size: 18),
                                    label: Text(
                                      'Thu nợ',
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
