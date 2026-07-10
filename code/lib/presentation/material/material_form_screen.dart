import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kiotpro_pos/domain/entities/product.dart' as ent;
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';
import 'package:kiotpro_pos/presentation/material/material_notifier.dart';
import 'package:kiotpro_pos/presentation/widgets/form_widgets.dart';

class MaterialFormScreen extends ConsumerStatefulWidget {
  final ent.Material? material;

  const MaterialFormScreen({super.key, this.material});

  @override
  ConsumerState<MaterialFormScreen> createState() => _MaterialFormScreenState();
}

class _MaterialFormScreenState extends ConsumerState<MaterialFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameKey = GlobalKey<FormFieldState>();
  final _skuKey = GlobalKey<FormFieldState>();
  final _unitKey = GlobalKey<FormFieldState>();
  late TextEditingController _nameController;
  late TextEditingController _skuController;
  late TextEditingController _unitController;
  late TextEditingController _minStockController;
  late TextEditingController _stockController;
  final FocusNode _nameFocusNode = FocusNode();
  bool _isFormValid = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.material?.name ?? '');
    _skuController = TextEditingController(text: widget.material?.sku ?? '');
    _unitController = TextEditingController(text: widget.material?.unit ?? '');
    _minStockController = TextEditingController(text: widget.material?.minStockAlert.toString() ?? '0');
    _stockController = TextEditingController(text: widget.material?.stock.toString() ?? '0');
    
    _nameController.addListener(_validateForm);
    _skuController.addListener(_validateForm);
    _unitController.addListener(_validateForm);

    _nameFocusNode.addListener(() async {
      if (!_nameFocusNode.hasFocus) {
        if (_skuController.text.isEmpty && _nameController.text.isNotEmpty) {
          final sku = await ref.read(materialFormNotifierProvider.notifier).generateSkuFromName(_nameController.text);
          if (sku != null && mounted) {
            setState(() {
              _skuController.text = sku;
            });
          }
        }
      }
    });
    
    _validateForm();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _unitController.dispose();
    _minStockController.dispose();
    _stockController.dispose();
    _nameFocusNode.dispose();
    super.dispose();
  }

  void _validateForm() {
    setState(() {
      _isFormValid = _nameController.text.isNotEmpty &&
          _skuController.text.isNotEmpty &&
          _unitController.text.isNotEmpty;
    });
    
    // Clear validation errors when field becomes valid
    if (_nameController.text.isNotEmpty) {
      _nameKey.currentState?.validate();
    }
    if (_skuController.text.isNotEmpty) {
      _skuKey.currentState?.validate();
    }
    if (_unitController.text.isNotEmpty) {
      _unitKey.currentState?.validate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(materialFormNotifierProvider);
    final isEdit = widget.material != null;

    ref.listen(materialFormNotifierProvider, (previous, next) {
      if (next.isSuccess) {
        ref.read(authNotifierProvider.notifier).triggerAutoBackup();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lưu nguyên liệu thành công')),
        );
        Navigator.pop(context, true);
      } else if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(next.error!)),
        );
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: Text(
          isEdit ? 'Chỉnh sửa nguyên liệu' : 'Khai báo nguyên liệu',
          style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 18, color: const Color(0xFF0058A7)),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF475569)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSection(
                icon: Icons.info_outline,
                title: 'Thông tin cơ bản',
                child: Column(
                  children: [
                    AppTextField(
                      label: 'Tên nguyên liệu',
                      controller: _nameController,
                      focusNode: _nameFocusNode,
                      required: true,
                      placeholder: 'VD: Cà phê hạt, Sữa tươi...',
                      validator: (value) => value == null || value.isEmpty ? 'Vui lòng nhập tên' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Mã SKU',
                            controller: _skuController,
                            required: true,
                            enabled: !isEdit,
                            placeholder: 'Mã tự động',
                            suffixIcon: const Icon(Icons.qr_code_scanner, color: Color(0xFF0058A7), size: 20),
                            validator: (value) => value == null || value.isEmpty ? 'Vui lòng nhập mã SKU' : null,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: AppTextField(
                            label: 'Đơn vị tính',
                            controller: _unitController,
                            required: true,
                            placeholder: 'VD: Kg, Lít, Túi',
                            validator: (value) => value == null || value.isEmpty ? 'Vui lòng nhập đơn vị' : null,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              AppSection(
                icon: Icons.inventory_2_outlined,
                title: 'Tồn kho & Cảnh báo',
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppNumberField(
                            label: 'Cảnh báo tồn tối thiểu',
                            controller: _minStockController,
                            placeholder: '0',
                          ),
                        ),
                        if (!isEdit) ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: AppNumberField(
                              label: 'Tồn kho ban đầu',
                              controller: _stockController,
                              placeholder: '0',
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: state.isSaving || !_isFormValid
                      ? null
                      : () {
                          if (_formKey.currentState!.validate()) {
                            ref.read(materialFormNotifierProvider.notifier).saveMaterial(
                                  id: widget.material?.id,
                                  name: _nameController.text,
                                  sku: _skuController.text,
                                  unit: _unitController.text,
                                  minStockAlert: int.tryParse(_minStockController.text) ?? 0,
                                  initialStock: int.tryParse(_stockController.text) ?? 0,
                                );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0058A7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: state.isSaving
                      ? const SizedBox(
                          height: 24,
                          width: 24,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          isEdit ? 'Lưu thay đổi' : 'Lưu nguyên liệu',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 16),
                        ),
                ),
              ),
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }
}
