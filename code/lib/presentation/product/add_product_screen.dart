import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';
import 'package:kiotpro_pos/presentation/product/add_product_notifier.dart';
import 'package:kiotpro_pos/presentation/product/add_product_provider.dart';
import 'package:kiotpro_pos/presentation/product/add_product_state.dart';
import 'package:kiotpro_pos/presentation/product_group/product_group_provider.dart';
import 'package:kiotpro_pos/domain/entities/product.dart';
import 'package:kiotpro_pos/presentation/widgets/form_widgets.dart';
import 'package:kiotpro_pos/presentation/recipe/recipe_form_screen.dart';
import 'package:kiotpro_pos/domain/entities/recipe.dart';

class AddProductScreen extends ConsumerStatefulWidget {
  final int shopId;
  final Product? product;

  const AddProductScreen({required this.shopId, this.product, super.key});

  @override
  ConsumerState<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends ConsumerState<AddProductScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _skuController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _costPriceController = TextEditingController();
  final TextEditingController _stockController = TextEditingController();
  final TextEditingController _unitController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _skuFocusNode = FocusNode();
  final FocusNode _priceFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.product != null) {
        final notifier = ref.read(addProductNotifierProvider(widget.shopId).notifier);
        notifier.initWithProduct(widget.product!);
        // Fill controllers with existing data
        _nameController.text = widget.product!.name;
        _skuController.text = widget.product!.sku;
        _priceController.text = widget.product!.price.toString();
        if (widget.product!.costPrice > 0) {
          _costPriceController.text = widget.product!.costPrice.toString();
        }
        if (widget.product!.stock > 0) {
          _stockController.text = widget.product!.stock.toString();
        }
        _unitController.text = widget.product!.unit ?? '';
        _descriptionController.text = widget.product!.description ?? '';
      }
    });

    _nameFocusNode.addListener(() {
      if (!_nameFocusNode.hasFocus) {
        if (mounted) {
          ref.read(addProductNotifierProvider(widget.shopId).notifier).generateSkuFromName();
        }
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _priceController.dispose();
    _costPriceController.dispose();
    _stockController.dispose();
    _unitController.dispose();
    _descriptionController.dispose();
    _nameFocusNode.dispose();
    _skuFocusNode.dispose();
    _priceFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(addProductStateProvider(widget.shopId));
    final notifier = ref.read(addProductNotifierProvider(widget.shopId).notifier);
    final groupState = ref.watch(productGroupStateProvider(widget.shopId));

    ref.listen(addProductStateProvider(widget.shopId).select((s) => s.sku), (previous, next) {
      if (next != null && next != _skuController.text) {
        _skuController.text = next;
      }
    });

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF475569)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.product != null ? 'Chỉnh sửa sản phẩm' : 'Thêm sản phẩm mới',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF0058A7),
          ),
        ),
      ),
      body: state.isSaving
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Basic Info Section
                  AppSection(
                    icon: Icons.info_outline,
                    title: 'Thông tin cơ bản',
                    child: Column(
                      children: [
                        AppTextField(
                          label: 'Tên sản phẩm',
                          controller: _nameController,
                          focusNode: _nameFocusNode,
                          onChanged: notifier.setName,
                          required: true,
                          placeholder: 'Nhập tên sản phẩm (VD: Cà phê Sữa Đá)',
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: AppDropdownField(
                                label: 'Nhóm hàng',
                                value: state.groupId,
                                items: groupState.groups,
                                onChanged: notifier.setGroupId,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppTextField(
                                label: 'Mã hàng',
                                controller: _skuController,
                                focusNode: _skuFocusNode,
                                onChanged: notifier.setSku,
                                placeholder: 'Mã tự động',
                                suffixIcon: const Icon(Icons.qr_code_scanner, color: Color(0xFF0058A7), size: 20),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Price and Inventory Section
                  AppSection(
                    icon: Icons.payments_outlined,
                    title: 'Giá bán & Tồn kho',
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: AppNumberField(
                                label: 'Giá bán',
                                controller: _priceController,
                                focusNode: _priceFocusNode,
                                onChanged: (value) => notifier.setPrice(int.tryParse(value) ?? 0),
                                required: true,
                                suffixText: 'VND',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppNumberField(
                                label: 'Giá vốn',
                                controller: _costPriceController,
                                onChanged: (value) => notifier.setCostPrice(int.tryParse(value) ?? 0),
                                suffixText: 'VND',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: AppNumberField(
                                label: 'Tồn kho',
                                controller: _stockController,
                                onChanged: (value) => notifier.setStock(int.tryParse(value) ?? 0),
                                readOnly: widget.product != null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: AppTextField(
                                label: 'Đơn vị tính',
                                controller: _unitController,
                                onChanged: notifier.setUnit,
                                placeholder: 'VD: Ly, Gói, Cái',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Recipe Section
                  AppSection(
                    icon: Icons.restaurant_menu,
                    title: 'Yêu cầu công thức',
                    child: Column(
                      children: [
                        AppSwitchTile(
                          title: 'Sản phẩm này cần công thức',
                          subtitle: 'Sẽ trừ tồn kho theo nguyên liệu khi bán. Phù hợp cho ngành FnB, chế biến.',
                          value: state.isRecipeRequired,
                          onChanged: (value) {
                            if (value) {
                              // Navigate to Recipe Form
                              Navigator.push<Recipe?>(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RecipeFormScreen(
                                    shopId: widget.shopId,
                                    product: widget.product ?? Product(
                                      id: 0,
                                      name: _nameController.text,
                                      sku: _skuController.text,
                                      price: int.tryParse(_priceController.text) ?? 0,
                                      createdAt: DateTime.now(),
                                      updatedAt: DateTime.now(),
                                    ),
                                    recipe: state.pendingRecipe,
                                  ),
                                ),
                              ).then((recipe) {
                                if (recipe != null) {
                                  notifier.setPendingRecipe(recipe);
                                  notifier.setRecipeRequired(true);
                                } else {
                                  // User cancelled - revert to previous state
                                  if (state.pendingRecipe == null) {
                                    // No original recipe, turn off requirement
                                    notifier.setRecipeRequired(false);
                                  }
                                  // If there was an original recipe, keep it unchanged (pendingRecipe remains the same)
                                }
                              });
                            } else {
                              notifier.setRecipeRequired(false);
                            }
                          },
                        ),
                        if (state.isRecipeRequired && state.pendingRecipe != null)
                          _buildRecipeSummary(state.pendingRecipe!, notifier, context, widget.shopId, state),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Image Picker Section
                  AppSection(
                    icon: Icons.image_outlined,
                    title: 'Hình ảnh sản phẩm',
                    child: _buildImageSection(state, notifier),
                  ),
                  const SizedBox(height: 16),
                  // Status Section
                  AppSection(
                    icon: Icons.settings_outlined,
                    title: 'Trạng thái & Hiển thị',
                    child: Column(
                      children: [
                        AppSwitchTile(
                          title: 'Đang kinh doanh',
                          subtitle: 'Sản phẩm hiển thị và có thể bán',
                          value: state.isActive,
                          onChanged: notifier.setActive,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Description Section
                  AppSection(
                    icon: Icons.description_outlined,
                    title: 'Mô tả',
                    child: AppTextField(
                      label: 'Mô tả sản phẩm',
                      controller: _descriptionController,
                      onChanged: notifier.setDescription,
                      maxLines: 3,
                      placeholder: 'Nhập mô tả chi tiết sản phẩm...',
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Error Message
                  if (state.errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Text(
                        state.errorMessage!,
                        style: GoogleFonts.inter(
                          color: Colors.red.shade700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  const SizedBox(height: 80), // Space for bottom button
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
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _handleSave(notifier, state),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0058A7),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    widget.product != null ? 'Lưu thay đổi' : 'Lưu sản phẩm',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.check, color: Colors.white),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleSave(AddProductNotifier notifier, AddProductState state) async {
    // Local validation and focus
    if (_nameController.text.trim().isEmpty) {
      _nameFocusNode.requestFocus();
      notifier.setError('Vui lòng nhập tên sản phẩm');
      return;
    }
    if (_skuController.text.trim().isEmpty) {
      _skuFocusNode.requestFocus();
      notifier.setError('Vui lòng nhập mã hàng');
      return;
    }
    if (int.tryParse(_priceController.text) == null || int.parse(_priceController.text) <= 0) {
      _priceFocusNode.requestFocus();
      notifier.setError('Vui lòng nhập giá bán hợp lệ');
      return;
    }

    await notifier.saveProduct();

    // Check final state
    final finalState = ref.read(addProductStateProvider(widget.shopId));
    if (finalState.errorMessage != null) {
      if (finalState.errorMessage!.contains('Mã hàng')) {
        _skuFocusNode.requestFocus();
      }
    } else if (!finalState.isSaving) {
      ref.read(authNotifierProvider.notifier).triggerAutoBackup();
      if (mounted) {
        Navigator.pop(context, true);
      }
    }
  }


  Widget _buildImageSection(state, notifier) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FE),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: state.imagePaths.isEmpty
          ? GestureDetector(
              onTap: () => _pickImages(notifier),
              child: Container(
                margin: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFFCBD5E1),
                    width: 2,
                    style: BorderStyle.none, // We'll use a custom painter or just a simple dashed look if possible, but let's stick to simple border for now
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.add_a_photo_outlined,
                        size: 40,
                        color: Color(0xFF94A3B8),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Tải ảnh lên (Max 2MB)',
                        style: GoogleFonts.inter(
                          color: const Color(0xFF64748B),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          : ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(12),
              itemCount: state.imagePaths.length + 1,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                if (index < state.imagePaths.length) {
                  return Stack(
                    children: [
                      Container(
                        width: 136,
                        height: 136,
                        decoration: BoxDecoration(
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
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(state.imagePaths[index]),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade100,
                                child: const Center(
                                  child: Icon(Icons.broken_image, color: Colors.grey),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Positioned(
                        top: 4,
                        right: 4,
                        child: GestureDetector(
                          onTap: () => notifier.removeImagePath(state.imagePaths[index]),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                } else {
                  return GestureDetector(
                    onTap: () => _pickImages(notifier),
                    child: Container(
                      width: 136,
                      height: 136,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFFCBD5E1),
                          width: 1,
                        ),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.add,
                          color: Color(0xFF64748B),
                          size: 32,
                        ),
                      ),
                    ),
                  );
                }
              },
            ),
    );
  }

  Future<void> _pickImages(AddProductNotifier notifier) async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
      maxWidth: 800,
      maxHeight: 600,
    );
    if (image != null) {
      notifier.addImagePath(image.path);
    }
  }

  Widget _buildRecipeSummary(Recipe recipe, AddProductNotifier notifier, BuildContext context, int shopId, AddProductState state) {
    if (recipe.items.isEmpty) return const SizedBox();

    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Thành phần (${recipe.items.length})',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF475569),
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Navigate to Recipe Form to edit
                  Navigator.push<Recipe?>(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RecipeFormScreen(
                        shopId: shopId,
                        product: widget.product ?? Product(
                          id: 0,
                          name: _nameController.text,
                          sku: _skuController.text,
                          price: int.tryParse(_priceController.text) ?? 0,
                          createdAt: DateTime.now(),
                          updatedAt: DateTime.now(),
                        ),
                        recipe: recipe,
                      ),
                    ),
                  ).then((updatedRecipe) {
                    if (updatedRecipe != null) {
                      notifier.setPendingRecipe(updatedRecipe);
                    }
                    // If cancelled (null), keep the original recipe unchanged - no action needed
                  });
                },
                child: Text(
                  'Chỉnh sửa',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF0058A7),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          ...recipe.items.take(3).map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.materialName,
                    style: GoogleFonts.inter(fontSize: 13, color: const Color(0xFF334155)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${item.quantity} ${item.unit}',
                  style: GoogleFonts.inter(fontSize: 13, fontWeight: FontWeight.w500, color: const Color(0xFF334155)),
                ),
              ],
            ),
          )),
          if (recipe.items.length > 3)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'và ${recipe.items.length - 3} nguyên liệu khác...',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: const Color(0xFF64748B),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
