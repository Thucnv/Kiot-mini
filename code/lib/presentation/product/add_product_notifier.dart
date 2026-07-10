import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/core/failures/failure.dart';
import 'package:kiotpro_pos/core/utils/either.dart';
import 'package:kiotpro_pos/domain/entities/product.dart';
import 'package:kiotpro_pos/domain/repositories/product_repository.dart';
import 'package:kiotpro_pos/core/utils/sku_utils.dart';
import 'package:kiotpro_pos/domain/usecases/create_product_usecase.dart';
import 'package:kiotpro_pos/presentation/product/add_product_state.dart';

import 'package:kiotpro_pos/domain/entities/recipe.dart';

class AddProductNotifier extends StateNotifier<AddProductState> {
  final CreateProductUseCase _createProductUseCase;
  final ProductRepository _productRepository;
  final int _shopId;

  AddProductNotifier({
    required CreateProductUseCase createProductUseCase,
    required ProductRepository productRepository,
    required int shopId,
  })  : _createProductUseCase = createProductUseCase,
        _productRepository = productRepository,
        _shopId = shopId,
        super(const AddProductState());

  bool get isEditing => state.editingProductId != null;

  void setPendingRecipe(Recipe? recipe) {
    state = state.copyWith(pendingRecipe: recipe);
  }

  void initWithProduct(Product product) async {
    state = state.copyWith(
      editingProductId: product.id,
      originalSku: product.sku,
      name: product.name,
      sku: product.sku,
      groupId: product.groupId,
      price: product.price,
      costPrice: product.costPrice,
      stock: product.stock,
      unit: product.unit,
      description: product.description,
      isRecipeRequired: product.isRecipeRequired,
      isActive: product.isActive,
      imagePaths: product.imagePaths,
    );

    if (product.isRecipeRequired) {
      final result = await _productRepository.getRecipeByProductId(product.id);
      result.fold(
        (l) => null,
        (r) => state = state.copyWith(pendingRecipe: r),
      );
    }
  }

  void setCostPrice(int costPrice) {
    state = state.copyWith(costPrice: costPrice);
  }

  void setStock(int stock) {
    state = state.copyWith(stock: stock);
  }


  bool _isGeneratingSku = false;

  void setName(String name) {
    final cleanName = name.trim();
    if (state.name == cleanName) return;
    state = state.copyWith(name: cleanName);
  }

  Future<void> generateSkuFromName() async {
    if (_isGeneratingSku) return;
    if (state.name == null || state.name!.isEmpty) return;
    if (state.sku != null && state.sku!.isNotEmpty) return;

    _isGeneratingSku = true;
    try {
      final sku = await SkuUtils.generateUniqueSku(
        name: state.name!,
        defaultPrefix: 'SP',
        isExists: (sku) async {
          final result = await _productRepository.isSkuExists(sku);
          return result.fold((l) => false, (r) => r);
        },
      );
      
      // Check again if SKU is still empty before updating (user might have typed something in the meantime)
      if (state.sku == null || state.sku!.isEmpty) {
        state = state.copyWith(sku: sku);
      }
    } finally {
      _isGeneratingSku = false;
    }
  }

  void setError(String? message) {
    state = state.copyWith(errorMessage: message);
  }

  void setSku(String sku) {
    state = state.copyWith(sku: sku);
  }

  void setGroupId(int? groupId) {
    state = state.copyWith(groupId: groupId);
  }

  void setPrice(int price) {
    state = state.copyWith(price: price);
  }

  void setRecipeRequired(bool required) {
    state = state.copyWith(isRecipeRequired: required);
  }

  void setActive(bool active) {
    state = state.copyWith(isActive: active);
  }

  void setUnit(String unit) {
    state = state.copyWith(unit: unit);
  }

  void setDescription(String description) {
    state = state.copyWith(description: description);
  }

  Future<void> addImagePath(String path) async {
    state = state.copyWith(isSaving: true); // Use isSaving as a generic loading state for this quick action
    try {
      final dir = await getApplicationDocumentsDirectory();
      final extension = p.extension(path).toLowerCase();
      final targetPath = p.join(dir.path, 'img_${DateTime.now().millisecondsSinceEpoch}$extension');

      var format = CompressFormat.jpeg;
      if (extension == '.png') {
        format = CompressFormat.png;
      } else if (extension == '.webp') {
        format = CompressFormat.webp;
      } else if (extension == '.heic') {
        format = CompressFormat.heic;
      }

      final result = await FlutterImageCompress.compressAndGetFile(
        path,
        targetPath,
        quality: 70, // Adjust quality to reduce size
        minWidth: 800, // Resize for mobile
        minHeight: 800,
        format: format,
      );

      if (result != null) {
        state = state.copyWith(imagePaths: [result.path], isSaving: false);
      } else {
        state = state.copyWith(imagePaths: [path], isSaving: false); // Fallback to original
      }
    } catch (e) {
      state = state.copyWith(imagePaths: [path], isSaving: false); // Fallback to original
    }
  }

  void removeImagePath(String path) {
    state = state.copyWith(imagePaths: state.imagePaths.where((p) => p != path).toList());
  }

  Future<void> saveProduct() async {
    if (state.name == null || state.name!.isEmpty) {
      state = state.copyWith(errorMessage: 'Vui lòng nhập tên sản phẩm');
      return;
    }
    if (state.sku == null || state.sku!.isEmpty) {
      state = state.copyWith(errorMessage: 'Vui lòng nhập mã sản phẩm');
      return;
    }
    if (state.price == null || state.price! <= 0) {
      state = state.copyWith(errorMessage: 'Vui lòng nhập giá bán hợp lệ');
      return;
    }

    state = state.copyWith(isSaving: true, errorMessage: null);

    // Check SKU uniqueness (skip if editing and SKU unchanged)
    final skuChanged = state.originalSku == null || state.sku != state.originalSku;
    if (skuChanged) {
      final skuExistsResult = await _productRepository.isSkuExists(state.sku!);
      final skuExists = skuExistsResult.fold((l) => false, (r) => r);
      
      if (skuExists) {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Mã hàng "${state.sku}" đã tồn tại. Vui lòng chọn mã khác.',
        );
        return;
      }
    }

    final product = Product(
      id: state.editingProductId ?? 0,
      name: state.name!,
      sku: state.sku!,
      groupId: state.groupId,
      price: state.price!,
      costPrice: state.costPrice ?? 0,
      unit: state.unit,
      description: state.description,
      isRecipeRequired: state.isRecipeRequired,
      isActive: state.isActive,
      shopId: _shopId,
      stock: state.stock ?? 0,
      imagePaths: state.imagePaths,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final Either<Failure, Product> result;
    if (isEditing) {
      result = await _productRepository.updateProduct(product);
    } else {
      result = await _createProductUseCase(product);
    }

    await result.fold(
      (failure) async {
        state = state.copyWith(
          isSaving: false,
          errorMessage: failure.message,
        );
      },
      (savedProduct) async {
        // Update inventory
        await _productRepository.updateInventory(
          _shopId,
          savedProduct.id,
          'product',
          state.stock ?? 0,
        );

        // Save recipe if required
        if (state.isRecipeRequired && state.pendingRecipe != null) {
          final recipe = state.pendingRecipe!.copyWith(
            productId: savedProduct.id,
            id: state.pendingRecipe!.id == 0 ? 0 : state.pendingRecipe!.id,
          );
          
          if (recipe.id == 0) {
            await _productRepository.createRecipe(recipe);
          } else {
            await _productRepository.updateRecipe(recipe);
          }
        } else if (!state.isRecipeRequired && state.pendingRecipe != null && state.pendingRecipe!.id > 0) {
          // If recipe was required but now turned off, maybe delete it or just leave it?
          // For now, we'll just leave it.
        }

        state = state.copyWith(
          isSaving: false,
          errorMessage: null,
        );
      },
    );
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}