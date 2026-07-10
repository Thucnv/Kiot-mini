import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:kiotpro_pos/domain/entities/import_receipt.dart';
import 'package:kiotpro_pos/domain/repositories/import_receipt_repository.dart';
import 'package:kiotpro_pos/data/di/injection_container.dart';
import 'package:kiotpro_pos/presentation/inventory/import_receipt_detail_screen.dart';
import 'package:kiotpro_pos/presentation/pos/pos_provider.dart';

class ImportHistoryScreen extends ConsumerStatefulWidget {
  final int shopId;

  const ImportHistoryScreen({required this.shopId, super.key});

  @override
  ConsumerState<ImportHistoryScreen> createState() => _ImportHistoryScreenState();
}

class _ImportHistoryScreenState extends ConsumerState<ImportHistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(importHistoryNotifierProvider(widget.shopId).notifier).loadImportReceipts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(importHistoryNotifierProvider(widget.shopId));

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Text(
          'Lịch sử nhập kho',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0058A7),
          ),
        ),
      ),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.receipts.isEmpty
              ? _buildEmptyState()
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.receipts.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final receipt = state.receipts[index];
                    return _buildReceiptCard(receipt);
                  },
                ),
    );
  }

  Widget _buildReceiptCard(ImportReceipt receipt) {
    String _formatCurrency(int amount) {
      return NumberFormat.currency(locale: 'vi_VN', symbol: '', decimalDigits: 0)
          .format(amount).trim();
    }

    Color getStatusColor(String status) {
      switch (status) {
        case 'completed':
          return const Color(0xFF1E7E34);
        case 'partial_cancelled':
          return const Color(0xFFED6C02);
        case 'cancelled':
          return const Color(0xFFBA1A1A);
        default:
          return const Color(0xFF64748B);
      }
    }

    String getStatusLabel(String status) {
      switch (status) {
        case 'completed':
          return 'Hoàn thành';
        case 'partial_cancelled':
          return 'Hủy một phần';
        case 'cancelled':
          return 'Đã hủy';
        default:
          return status;
      }
    }

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ImportReceiptDetailScreen(receipt: receipt, shopId: widget.shopId),
          ),
        ).then((_) {
          ref.read(importHistoryNotifierProvider(widget.shopId).notifier).loadImportReceipts();
          ref.read(posNotifierProvider.notifier).loadProducts();
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  receipt.receiptCode,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0058A7),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: getStatusColor(receipt.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    getStatusLabel(receipt.status),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: getStatusColor(receipt.status),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              receipt.supplier ?? 'Không có nhà cung cấp',
              style: GoogleFonts.inter(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF0B1C30),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              DateFormat('HH:mm - dd/MM/yyyy').format(receipt.receiptDate),
              style: GoogleFonts.inter(
                fontSize: 12,
                color: const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${receipt.items.length} mặt hàng',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: const Color(0xFF64748B),
                  ),
                ),
                Text(
                  '${_formatCurrency(receipt.totalAmount)} đ',
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF0B1C30),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Chưa có phiếu nhập nào',
            style: GoogleFonts.inter(color: const Color(0xFF64748B)),
          ),
        ],
      ),
    );
  }
}

// State and Notifier for Import History
class ImportHistoryState {
  final List<ImportReceipt> receipts;
  final bool isLoading;
  final String? errorMessage;

  const ImportHistoryState({
    this.receipts = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  ImportHistoryState copyWith({
    List<ImportReceipt>? receipts,
    bool? isLoading,
    String? errorMessage,
  }) {
    return ImportHistoryState(
      receipts: receipts ?? this.receipts,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

class ImportHistoryNotifier extends StateNotifier<ImportHistoryState> {
  final ImportReceiptRepository _repository;
  final int _shopId;

  ImportHistoryNotifier({
    required ImportReceiptRepository repository,
    required int shopId,
  })  : _repository = repository,
        _shopId = shopId,
        super(const ImportHistoryState());

  Future<void> loadImportReceipts() async {
    state = state.copyWith(isLoading: true);
    
    final result = await _repository.getImportReceipts(_shopId);
    
    result.fold(
      (failure) => state = state.copyWith(
        isLoading: false,
        errorMessage: failure.message,
      ),
      (receipts) => state = state.copyWith(
        isLoading: false,
        receipts: receipts,
      ),
    );
  }
}

final importHistoryNotifierProvider = StateNotifierProvider.family<ImportHistoryNotifier, ImportHistoryState, int>((ref, shopId) {
  final repository = ref.watch(importReceiptRepositoryProvider);
  return ImportHistoryNotifier(repository: repository, shopId: shopId);
});
