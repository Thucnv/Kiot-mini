import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kiotpro_pos/domain/entities/product_group.dart';
import 'package:kiotpro_pos/domain/usecases/create_product_group_usecase.dart';
import 'package:kiotpro_pos/domain/usecases/delete_product_group_usecase.dart';
import 'package:kiotpro_pos/domain/usecases/get_product_groups_usecase.dart';
import 'package:kiotpro_pos/domain/usecases/update_product_group_usecase.dart';
import 'package:kiotpro_pos/presentation/product_group/product_group_state.dart';

class ProductGroupNotifier extends StateNotifier<ProductGroupState> {
  final GetProductGroupsUseCase _getGroupsUseCase;
  final CreateProductGroupUseCase _createGroupUseCase;
  final UpdateProductGroupUseCase _updateGroupUseCase;
  final DeleteProductGroupUseCase _deleteGroupUseCase;
  final int _shopId;

  ProductGroupNotifier({
    required GetProductGroupsUseCase getGroupsUseCase,
    required CreateProductGroupUseCase createGroupUseCase,
    required UpdateProductGroupUseCase updateGroupUseCase,
    required DeleteProductGroupUseCase deleteGroupUseCase,
    required int shopId,
  })  : _getGroupsUseCase = getGroupsUseCase,
        _createGroupUseCase = createGroupUseCase,
        _updateGroupUseCase = updateGroupUseCase,
        _deleteGroupUseCase = deleteGroupUseCase,
        _shopId = shopId,
        super(const ProductGroupState()) {
    loadGroups();
  }

  Future<void> loadGroups() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    
    final result = await _getGroupsUseCase(_shopId);
    
    result.fold(
      (failure) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: failure.message,
        );
      },
      (groups) {
        state = state.copyWith(
          isLoading: false,
          groups: groups,
        );
      },
    );
  }

  Future<void> createGroup(String name) async {
    state = state.copyWith(isCreating: true, errorMessage: null);
    
    final group = ProductGroup(
      id: 0, // Will be assigned by database
      name: name,
      shopId: _shopId,
      productCount: 0,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    final result = await _createGroupUseCase(group);
    
    result.fold(
      (failure) {
        state = state.copyWith(
          isCreating: false,
          errorMessage: failure.message,
        );
      },
      (createdGroup) {
        state = state.copyWith(
          isCreating: false,
          groups: [...state.groups, createdGroup],
        );
      },
    );
  }

  Future<void> updateGroup(ProductGroup group) async {
    state = state.copyWith(isUpdating: true, errorMessage: null);
    
    final result = await _updateGroupUseCase(group);
    
    result.fold(
      (failure) {
        state = state.copyWith(
          isUpdating: false,
          errorMessage: failure.message,
        );
      },
      (updatedGroup) {
        state = state.copyWith(
          isUpdating: false,
          groups: state.groups.map((g) => g.id == updatedGroup.id ? updatedGroup : g).toList(),
        );
      },
    );
  }

  Future<void> deleteGroup(int groupId) async {
    state = state.copyWith(isDeleting: true, errorMessage: null);
    
    final result = await _deleteGroupUseCase(groupId);
    
    result.fold(
      (failure) {
        state = state.copyWith(
          isDeleting: false,
          errorMessage: failure.message,
        );
      },
      (_) {
        state = state.copyWith(
          isDeleting: false,
          groups: state.groups.where((g) => g.id != groupId).toList(),
        );
      },
    );
  }
}
