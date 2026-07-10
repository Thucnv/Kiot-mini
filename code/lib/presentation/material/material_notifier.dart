import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/domain/entities/product.dart';
import 'package:kiotpro_pos/domain/repositories/product_repository.dart';
import 'package:kiotpro_pos/core/utils/sku_utils.dart';
import 'package:kiotpro_pos/data/repositories/product_repository_impl.dart';
import 'package:kiotpro_pos/data/datasources/local/database_provider.dart';
import 'package:kiotpro_pos/presentation/auth/auth_provider.dart';

final materialRepositoryProvider = Provider<ProductRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return ProductRepositoryImpl(database: database);
});

class MaterialListState {
  final List<Material> materials;
  final bool isLoading;
  final String? error;
  final String searchQuery;

  MaterialListState({
    this.materials = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
  });

  MaterialListState copyWith({
    List<Material>? materials,
    bool? isLoading,
    String? error,
    String? searchQuery,
  }) {
    return MaterialListState(
      materials: materials ?? this.materials,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}

class MaterialListNotifier extends StateNotifier<MaterialListState> {
  final ProductRepository _repository;
  final int _shopId;

  MaterialListNotifier(this._repository, this._shopId) : super(MaterialListState()) {
    loadMaterials();
  }

  Future<void> loadMaterials() async {
    state = state.copyWith(isLoading: true, error: null);
    final result = await _repository.getMaterials(_shopId);
    result.fold(
      (failure) => state = state.copyWith(isLoading: false, error: failure.message),
      (materials) => state = state.copyWith(isLoading: false, materials: materials),
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  List<Material> get filteredMaterials {
    if (state.searchQuery.isEmpty) return state.materials;
    return state.materials
        .where((m) => m.name.toLowerCase().contains(state.searchQuery.toLowerCase()))
        .toList();
  }

  Future<String?> deleteMaterial(int id) async {
    final result = await _repository.deleteMaterial(id);
    return result.fold(
      (failure) => failure.message,
      (_) {
        state = state.copyWith(
          materials: state.materials.where((m) => m.id != id).toList(),
        );
        return null;
      },
    );
  }
}

final materialListNotifierProvider =
    StateNotifierProvider<MaterialListNotifier, MaterialListState>((ref) {
  final repository = ref.watch(materialRepositoryProvider);
  final shopId = ref.watch(authNotifierProvider).currentShop?.id ?? 0;
  return MaterialListNotifier(repository, shopId);
});

class MaterialFormState {
  final bool isSaving;
  final String? error;
  final bool isSuccess;

  MaterialFormState({
    this.isSaving = false,
    this.error,
    this.isSuccess = false,
  });

  MaterialFormState copyWith({
    bool? isSaving,
    String? error,
    bool? isSuccess,
  }) {
    return MaterialFormState(
      isSaving: isSaving ?? this.isSaving,
      error: error ?? this.error,
      isSuccess: isSuccess ?? this.isSuccess,
    );
  }
}

class MaterialFormNotifier extends StateNotifier<MaterialFormState> {
  final ProductRepository _repository;
  final int _shopId;

  MaterialFormNotifier(this._repository, this._shopId) : super(MaterialFormState());

  Future<String?> generateSkuFromName(String name) async {
    try {
      return await SkuUtils.generateUniqueSku(
        name: name,
        defaultPrefix: 'NL',
        isExists: (sku) async {
          final res = await _repository.isMaterialSkuExists(sku);
          return res.fold((l) => false, (r) => r);
        },
      );
    } catch (e) {
      return null;
    }
  }

  Future<void> saveMaterial({
    int? id,
    required String name,
    required String sku,
    required String unit,
    required int minStockAlert,
    required int initialStock,
  }) async {
    state = state.copyWith(isSaving: true, error: null, isSuccess: false);

    // Check SKU uniqueness
    final skuExistsResult = await _repository.isMaterialSkuExists(sku);
    final skuExists = skuExistsResult.fold((l) => false, (r) => r);
    if (skuExists) {
      // If editing, check if it's the same SKU (not implemented yet, but for now we check if it exists)
      // For simplicity, we just check if it exists. If it exists and we are creating new, it's an error.
      // If we are editing, we should ideally check if the SKU changed.
      if (id == null) {
        state = state.copyWith(
          isSaving: false,
          error: 'Mã nguyên liệu "$sku" đã tồn tại. Vui lòng chọn mã khác.',
        );
        return;
      }
    }
    
    final material = Material(
      id: id ?? 0,
      name: name,
      sku: sku,
      unit: unit,
      minStockAlert: minStockAlert,
      shopId: _shopId,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final result = id == null
        ? await _repository.createMaterial(material)
        : await _repository.updateMaterial(material);

    await result.fold(
      (failure) async {
        state = state.copyWith(isSaving: false, error: failure.message);
      },
      (savedMaterial) async {
        // If it's a new material or updating stock, update inventory
        // Note: For now we just update if it's new. For existing, maybe a separate inventory management.
        if (id == null && initialStock >= 0) {
          await _repository.updateInventory(_shopId, savedMaterial.id, 'material', initialStock);
        }
        state = state.copyWith(isSaving: false, isSuccess: true);
      },
    );
  }
}

final materialFormNotifierProvider =
    StateNotifierProvider<MaterialFormNotifier, MaterialFormState>((ref) {
  final repository = ref.watch(materialRepositoryProvider);
  final shopId = ref.watch(authNotifierProvider).currentShop?.id ?? 0;
  return MaterialFormNotifier(repository, shopId);
});
