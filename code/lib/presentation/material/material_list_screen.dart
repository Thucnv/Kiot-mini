import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:kiotpro_pos/presentation/material/material_notifier.dart';
import 'package:kiotpro_pos/presentation/material/material_form_screen.dart';
import 'package:kiotpro_pos/domain/entities/product.dart' as ent;

class MaterialListScreen extends ConsumerWidget {
  const MaterialListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(materialListNotifierProvider);
    final notifier = ref.read(materialListNotifierProvider.notifier);
    final materials = notifier.filteredMaterials;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Danh sách nguyên liệu',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0.5,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              onChanged: notifier.setSearchQuery,
              decoration: InputDecoration(
                hintText: 'Tìm kiếm nguyên liệu...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: const BorderSide(color: Color(0xFF0070D2)),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
              ),
            ),
          ),
          Expanded(
            child: state.isLoading
                ? const Center(child: CircularProgressIndicator())
                : state.error != null
                    ? Center(child: Text(state.error!))
                    : materials.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.inventory_2_outlined,
                                  size: 64,
                                  color: Colors.grey.shade300,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Chưa có nguyên liệu nào',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Nhấn + để thêm nguyên liệu mới',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade400,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                            itemCount: materials.length,
                            separatorBuilder: (context, index) => const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final material = materials[index];
                              return _buildMaterialCard(material, context, notifier);
                            },
                          ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const MaterialFormScreen(),
            ),
          ).then((_) => notifier.loadMaterials());
        },
        backgroundColor: const Color(0xFF0058A7),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildMaterialCard(ent.Material material, BuildContext context, MaterialListNotifier notifier) {
    final stockStatus = _getStockStatus(material);
    
    return Slidable(
      key: Key('material_${material.id}'),
      endActionPane: ActionPane(
        motion: const ScrollMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            onPressed: (_) => _showDeleteConfirmation(context, material, notifier),
            backgroundColor: const Color(0xFFDC2626),
            foregroundColor: Colors.white,
            icon: Icons.delete_outline,
            label: 'Xóa',
            borderRadius: const BorderRadius.only(
              topRight: Radius.circular(12),
              bottomRight: Radius.circular(12),
            ),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MaterialFormScreen(material: material),
            ),
          ).then((_) => notifier.loadMaterials());
        },
        borderRadius: BorderRadius.circular(12),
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
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          material.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0B1C30),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          material.sku,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildStockStatusBadge(stockStatus),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _buildInfoItem('Đơn vị', material.unit),
                  const SizedBox(width: 24),
                  _buildInfoItem('Tối thiểu', material.minStockAlert.toString()),
                  const Spacer(),
                  _buildStockDisplay(material.stock, material.unit, stockStatus),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(BuildContext context, ent.Material material, MaterialListNotifier notifier) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context, rootNavigator: true);
    final result = await showDialog<bool>(
      context: context,
      useRootNavigator: true,
      builder: (context) => AlertDialog(
        title: const Text('Xóa nguyên liệu'),
        content: Text('Bạn có chắc chắn muốn xóa nguyên liệu "${material.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Xóa', style: TextStyle(color: Color(0xFFDC2626))),
          ),
        ],
      ),
    );

    if (result == true) {
      final errorMsg = await notifier.deleteMaterial(material.id);
      if (errorMsg == null) {
        if (context.mounted) {
          messenger.showSnackBar(
            const SnackBar(content: Text('Đã xóa nguyên liệu')),
          );
        }
        return true;
      } else {
        if (context.mounted) {
          await showDialog<void>(
            context: context,
            useRootNavigator: true,
            builder: (ctx) => AlertDialog(
            title: const Text('Không thể xóa'),
            content: Text(errorMsg),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Đóng'),
              ),
            ],
          ),
        );
        }
        return false;
      }
    }
    return false;
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Color(0xFF0B1C30),
          ),
        ),
      ],
    );
  }

  Widget _buildStockDisplay(int stock, String unit, StockStatus status) {
    Color stockColor;
    switch (status) {
      case StockStatus.low:
        stockColor = const Color(0xFFDC2626);
        break;
      case StockStatus.critical:
        stockColor = const Color(0xFFED6C02);
        break;
      case StockStatus.ok:
        stockColor = const Color(0xFF1E7E34);
        break;
    }
    
    return Row(
      children: [
        Text(
          '$stock $unit',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: stockColor,
          ),
        ),
      ],
    );
  }

  Widget _buildStockStatusBadge(StockStatus status) {
    String text;
    Color color;
    IconData? icon;
    
    switch (status) {
      case StockStatus.low:
        text = 'Sắp hết';
        color = const Color(0xFFFFF1F2);
        icon = Icons.warning_amber_rounded;
        break;
      case StockStatus.critical:
        text = 'Cần nhập';
        color = const Color(0xFFFFF7ED);
        icon = Icons.error_outline_rounded;
        break;
      case StockStatus.ok:
        text = 'Đủ hàng';
        color = const Color(0xFFF0FDF4);
        icon = null;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: status == StockStatus.critical ? const Color(0xFFED6C02) : const Color(0xFFDC2626)),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: status == StockStatus.ok 
                  ? const Color(0xFF1E7E34) 
                  : (status == StockStatus.critical ? const Color(0xFFED6C02) : const Color(0xFFDC2626)),
            ),
          ),
        ],
      ),
    );
  }

  StockStatus _getStockStatus(ent.Material material) {
    if (material.stock == 0) {
      return StockStatus.critical;
    } else if (material.stock <= material.minStockAlert) {
      return StockStatus.low;
    } else {
      return StockStatus.ok;
    }
  }
}

enum StockStatus {
  ok,
  low,
  critical,
}
