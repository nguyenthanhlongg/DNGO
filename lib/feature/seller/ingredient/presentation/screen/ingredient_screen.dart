import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/config/route_name.dart';
import '../../../../../core/widgets/buyer_catalog_style.dart' show CatalogPhoto;
import '../../../../../core/widgets/seller_style.dart';
import '../cubit/ingredient_cubit.dart';
import '../cubit/ingredient_state.dart';

class SellerIngredientScreen extends StatelessWidget {
  const SellerIngredientScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SellerIngredientCubit()..loadIngredients(),
    child: const _SellerIngredientView(),
  );
}

class _SellerIngredientView extends StatefulWidget {
  const _SellerIngredientView();

  @override
  State<_SellerIngredientView> createState() => _SellerIngredientViewState();
}

class _SellerIngredientViewState extends State<_SellerIngredientView> {
  final _favorites = <String>{};

  Future<void> _edit(
    BuildContext context, [
    SellerIngredient? ingredient,
  ]) async {
    final result = await Navigator.pushNamed(
      context,
      ingredient == null
          ? RouteName.sellerAddIngredient
          : RouteName.sellerUpdateIngredient,
      arguments: ingredient,
    );
    if (result == true && context.mounted) {
      await context.read<SellerIngredientCubit>().refreshData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SellerIngredientCubit>();
    return Scaffold(
      backgroundColor: sellerCanvas,
      body: Column(
        children: [
          const SellerTopBar('Quản lý Sản phẩm'),
          ColoredBox(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 3, 14, 13),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      style: const TextStyle(fontSize: 14),
                      onChanged: cubit.updateSearchQuery,
                      decoration: sellerSearchDecoration(
                        'Tìm sản phẩm, mã ID…',
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  FilledButton.icon(
                    onPressed: () => _edit(context),
                    style: sellerPrimaryButton(),
                    icon: const Icon(Icons.add, size: 19),
                    label: const Text('Thêm'),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<SellerIngredientCubit, SellerIngredientState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: sellerGreen),
                  );
                }
                if (state.errorMessage != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            state.errorMessage!,
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: cubit.refreshData,
                            child: const Text('Thử lại'),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final items = state.filteredIngredients;
                return RefreshIndicator(
                  color: sellerGreen,
                  onRefresh: cubit.refreshData,
                  child: ListView.separated(
                    padding: const EdgeInsets.all(14),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: items.isEmpty ? 1 : items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => items.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Text('Không tìm thấy sản phẩm'),
                            ),
                          )
                        : _productCard(context, items[index]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _productCard(BuildContext context, SellerIngredient item) {
    final favorite = _favorites.contains(item.id);
    return SellerPanel(
      padding: const EdgeInsets.all(9),
      child: Row(
        children: [
          SizedBox(
            width: 75,
            height: 80,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: CatalogPhoto(
                item.imageUrl,
                placeholder: Icons.inventory_2_outlined,
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: sellerInk,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'ID: ${item.id}',
                  style: const TextStyle(color: sellerMuted, fontSize: 10),
                ),
                const SizedBox(height: 4),
                Text(
                  item.formattedPrice,
                  style: const TextStyle(
                    color: sellerGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Sẵn có: ${item.availableQuantity} ${item.unit}',
                  style: const TextStyle(color: sellerMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 34,
                      minHeight: 38,
                    ),
                    tooltip: 'Chỉnh sửa sản phẩm',
                    icon: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: sellerMuted,
                    ),
                    onPressed: () => _edit(context, item),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 34,
                      minHeight: 38,
                    ),
                    tooltip: favorite ? 'Bỏ đánh dấu' : 'Đánh dấu sản phẩm',
                    icon: Icon(
                      favorite ? Icons.favorite : Icons.favorite_border,
                      size: 18,
                      color: favorite ? const Color(0xFFE05A68) : sellerMuted,
                    ),
                    onPressed: () => setState(() {
                      if (!_favorites.remove(item.id)) _favorites.add(item.id);
                    }),
                  ),
                ],
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: 'Xóa sản phẩm',
                icon: const Icon(
                  Icons.delete_outline,
                  size: 17,
                  color: sellerMuted,
                ),
                onPressed: () => _showDeleteConfirmation(context, item),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    SellerIngredient ingredient,
  ) {
    // Lưu cubit reference trước khi mở dialog
    final cubit = context.read<SellerIngredientCubit>();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xác nhận xóa'),
        content: Text('Bạn có chắc muốn xóa "${ingredient.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Hủy'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(dialogContext);

              // Hiển thị loading
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (loadingContext) => const Center(
                  child: CircularProgressIndicator(color: Color(0xFF00B40F)),
                ),
              );

              // Gọi API xóa
              final success = await cubit.deleteIngredient(ingredient.id);

              // Đóng loading dialog
              if (context.mounted) {
                Navigator.pop(context);
              }

              // Hiển thị kết quả
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      success
                          ? 'Đã xóa "${ingredient.name}" thành công'
                          : 'Không thể xóa sản phẩm',
                    ),
                    backgroundColor: success
                        ? const Color(0xFF00B40F)
                        : Colors.red,
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.all(16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );

                // Clear error nếu có
                if (!success) {
                  cubit.clearError();
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Xóa'),
          ),
        ],
      ),
    );
  }
}
