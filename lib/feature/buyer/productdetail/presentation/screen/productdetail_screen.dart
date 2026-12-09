import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/widgets/buyer_catalog_style.dart';
import '../../../../../core/widgets/buyer_loading.dart';
import '../cubit/productdetail_cubit.dart';
import '../cubit/productdetail_state.dart';
import '../../../../../core/widgets/ingredient_list_item.dart';
import '../../../../../core/widgets/ingredient_grid_card.dart';
import '../../../../../core/widgets/shared_bottom_navigation.dart';
import '../../../../../core/widgets/cart_icon_with_badge.dart';
import '../../../../../core/config/route_name.dart';

class ProductDetailScreen extends StatelessWidget {
  final String? maMonAn; // Mã món ăn từ ProductScreen

  const ProductDetailScreen({
    super.key,
    this.maMonAn,
  });

  @override
  Widget build(BuildContext context) {
    // Lấy maMonAn từ route arguments nếu không truyền trực tiếp
    final String finalMaMonAn = maMonAn ?? 
        (ModalRoute.of(context)?.settings.arguments as String?) ?? 
        '';

    return BlocProvider(
      create: (context) => ProductDetailCubit()
        ..loadProductDetails(finalMaMonAn),
      child: const _ProductDetailView(),
    );
  }
}

class _ProductDetailView extends StatefulWidget {
  const _ProductDetailView();

  @override
  State<_ProductDetailView> createState() => _ProductDetailViewState();
}

class _ProductDetailViewState extends State<_ProductDetailView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: BlocBuilder<ProductDetailCubit, ProductDetailState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const BuyerLoading(
              message: 'Đang tải chi tiết món ăn...',
            );
          }

          if (state.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    state.errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<ProductDetailCubit>().loadProductDetails(state.maMonAn ?? '');
                    },
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            );
          }

          return Stack(
            children: [
              _buildScrollableContent(context, state),
              _buildHeader(context, state),
            ],
          );
        },
      ),
      
    );
  }

  Widget _buildScrollableContent(BuildContext context, ProductDetailState state) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 86),
          _buildProductImage(state),
          CatalogGroupPhotoCaption(state.productImage),
          _buildProductTitle(state),
          const SizedBox(height: 10),
          const Divider(height: 2, thickness: 2, color: Color(0xFFD9D9D9)),
          const SizedBox(height: 10),
          if (state.description.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mô tả món ăn', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(state.description),
                ],
              ),
            ),
          _buildText(state),
          _buildProductInfo(context, state),
          if (state.shoppingIngredients.isNotEmpty) ...[
            _buildRelatedProductsTitle(context, state),
            _buildRelatedProducts(context, state),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ProductDetailState state) {
  return Positioned(
    top: 0,
    left: 0,
    right: 0,
    child: Container(
      height: 91, // Giống header iOS
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.withValues(alpha: 0.3),
            width: 0.8,
          ),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              
              // Nút Back
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Icon(
                  Icons.arrow_back,
                  size: 22,
                  color: Colors.black,
                ),
              ),

              // Icon giỏ hàng bên phải
              CartIconWithBadge(
                itemCount: state.cartItemCount,
                onTap: () {
                  Navigator.pushNamed(context, RouteName.cart);
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}


  Widget _buildProductImage(ProductDetailState state) => AspectRatio(
    aspectRatio: 1,
    child: CatalogPhoto(
      state.productImage,
      placeholder: Icons.restaurant_outlined,
      canExpand: true,
    ),
  );

  Widget _buildProductTitle(ProductDetailState state) {
    return Padding(
      padding: const EdgeInsets.only(left: 17, top: 12),
      child: Text(
        state.productName,
        style: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 22,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildText(ProductDetailState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
      child: Text(
        "Định lượng",
        style: const TextStyle(
          fontFamily: 'Inter',
          fontSize: 17,
          fontWeight: FontWeight.w700,
          height: 1.21,
        ),
      ),
    );
  }

  Widget _buildProductInfo(BuildContext context, ProductDetailState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thông tin cơ bản (luôn hiển thị)
          if (state.doKho != null)
            _buildInfoRow('Độ khó', state.doKho!),
          if (state.khoangThoiGian != null)
            _buildInfoRow('Thời gian nấu', '${state.khoangThoiGian} phút'),
          if (state.khauPhanTieuChuan != null)
            _buildKhauPhanRow(context, state),
          if (state.calories != null)
            _buildInfoRow('Calories', '${state.calories} Cal'),
          
          if (state.servingError)
            const Text('Chưa thể cập nhật khẩu phần. Vui lòng thử lại.',
                style: TextStyle(color: Color(0xFFB3261E))),
          const SizedBox(height: 12),
          
          // Nguyên liệu (luôn hiển thị)
          if (state.nguyenLieu != null && state.nguyenLieu!.isNotEmpty) ...[
            const Text(
              'Định lượng nguyên liệu',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w700,
                height: 1.21,
              ),
            ),
            const SizedBox(height: 8),
            ...state.nguyenLieu!.map((nl) {
              return IngredientListItem(
                tenNguyenLieu: nl.isShoppingIngredient
                    ? nl.ten
                    : '${nl.ten} (tự chuẩn bị)',
                dinhLuong: nl.dinhLuong,
                donViGoc: nl.donVi,
              );
            }),
            const SizedBox(height: 12),
          ],
          
          _buildRecipeSection('Sơ chế', state.soChe),
          _buildRecipeSection('Cách nấu', state.cachThucHien, numbered: true),
          _buildRecipeSection('Cách dùng', state.cachDung),
        ],
      ),
    );
  }

  Widget _buildRecipeSection(String title, String? content, {bool numbered = false}) {
    if (content == null || content.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final steps = numbered
        ? content.trim().split(content.contains('\n') ? RegExp(r'\n+') : RegExp(r'(?<=[.!?])\s+'))
        : [content];
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          for (final (index, step) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (numbered)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(
                        '${index + 1}.',
                        style: const TextStyle(
                          color: Color(0xFF2F8000), fontWeight: FontWeight.w700, height: 1.5,
                        ),
                      ),
                    ),
                  Expanded(child: Text(step, style: const TextStyle(fontSize: 14, height: 1.5))),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.33,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w400,
                height: 1.33,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKhauPhanRow(BuildContext context, ProductDetailState state) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            child: Text(
              'Khẩu phần:',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.33,
              ),
            ),
          ),
          Row(
            children: [
              // Nút giảm
              GestureDetector(
                onTap: state.isUpdatingServings || state.currentKhauPhan <= 1
                    ? null
                    : () => context.read<ProductDetailCubit>().changeServings(-1),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: state.currentKhauPhan > 1 
                        ? const Color(0xFF2F8000) 
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.remove,
                    size: 16,
                    color: state.currentKhauPhan > 1 
                        ? Colors.white 
                        : Colors.grey[500],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Hiển thị số khẩu phần
              SizedBox(
                width: 40,
                child: Text(
                  state.isUpdatingServings ? '…' : '${state.currentKhauPhan}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.33,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Nút tăng
              GestureDetector(
                onTap: state.isUpdatingServings || state.currentKhauPhan >= 50
                    ? null
                    : () => context.read<ProductDetailCubit>().changeServings(1),
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: state.currentKhauPhan < 50
                        ? const Color(0xFF2F8000)
                        : Colors.grey[300],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.add,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'người',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  height: 1.33,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedProductsTitle(BuildContext context, ProductDetailState state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              const Text(
                'Mua nguyên liệu',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              FilledButton.icon(
                onPressed: state.isUpdatingServings ? null : () => _addAllToCart(context),
                icon: const Icon(Icons.add_shopping_cart, size: 16),
                label: const Text('Thêm tất cả'),
              ),
            ],
          ),
          const SizedBox(height: 4),
          const Text(
            'Số lượng trong giỏ được làm tròn theo đơn vị bán của gian hàng.',
            style: TextStyle(fontSize: 13, color: Color(0xFF516054)),
          ),
        ],
      ),
    );
  }

  Future<void> _addAllToCart(BuildContext context) async {
    // Hiển thị loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const BuyerLoading(
              message: 'Đang thêm nguyên liệu vào giỏ hàng...',
            ),
    );

    try {
      final result = await context.read<ProductDetailCubit>().addAllIngredientsToCart();
      
      // Đóng loading
      if (context.mounted) Navigator.pop(context);

      // Hiển thị kết quả
      if (context.mounted) {
        String message;
        if (result.success > 0 && result.failed == 0) {
          message = 'Đã thêm ${result.success} nguyên liệu vào giỏ hàng';
        } else if (result.success > 0 && result.failed > 0) {
          message = 'Đã thêm ${result.success} nguyên liệu, ${result.failed} thất bại';
        } else {
          message = 'Không thể thêm nguyên liệu vào giỏ hàng';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: result.success > 0 ? Colors.green : Colors.red,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // Đóng loading
      if (context.mounted) Navigator.pop(context);
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lỗi: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Widget _buildRelatedProducts(BuildContext context, ProductDetailState state) {
    final ingredients = state.shoppingIngredients;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.75,
        ),
        itemCount: ingredients.length,
        itemBuilder: (context, index) {
          final nl = ingredients[index];
          final gianHang = nl.gianHang?.isNotEmpty == true ? nl.gianHang!.first : null;
          final isShopOpen = gianHang?.isMoCua ?? true;

          return IngredientGridCard(
            name: nl.ten,
            price: nl.giaDisplay ?? (nl.dinhLuong.isNotEmpty && nl.donVi != null
                ? '${nl.dinhLuong} ${nl.donVi}'
                : null),
            imagePath: nl.hinhAnh,
            shopName: gianHang?.tenGianHang,
            isShopOpen: isShopOpen,
            onTap: () {
              // Navigate to ingredient detail
              if (nl.maNguyenLieu != null) {
                Navigator.pushNamed(
                  context,
                  '/ingredient-detail',
                  arguments: {
                    'maNguyenLieu': nl.maNguyenLieu,
                    'ingredientName': nl.ten,
                  },
                );
              }
            },
            onAddToCart: () async {
              if (state.isUpdatingServings) return;
              final success = await context.read<ProductDetailCubit>().addToCartIngredient(nl);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success
                      ? 'Đã thêm ${nl.ten} vào giỏ hàng'
                      : 'Không thể thêm ${nl.ten} vào giỏ hàng'),
                    backgroundColor: success ? Colors.green : Colors.red,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
            onBuyNow: () {
              // Navigate to ingredient detail for buying
              if (nl.maNguyenLieu != null) {
                Navigator.pushNamed(
                  context,
                  '/ingredient-detail',
                  arguments: {
                    'maNguyenLieu': nl.maNguyenLieu,
                    'ingredientName': nl.ten,
                  },
                );
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildReviewSection(ProductDetailState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Đánh giá từ khách hàng',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.21,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left: Rating score
              Column(
                children: [
                  Text(
                    '${state.rating}',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      height: 0.64,
                      color: Color(0xFF008EDB),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Image.asset(
                    'assets/img/productdetail_star_icon-239c62.png',
                    width: 21,
                    height: 19,
                  ),
                ],
              ),
              const SizedBox(width: 22),
              // Center: Star ratings
              Expanded(
                child: Column(
                  children: state.reviews.map((review) {
                    return _buildReviewRow(review);
                  }).toList(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReviewRow(Review review) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Image.asset(
            'assets/img/productdetail_star_icon-239c62.png',
            width: 11,
            height: 10,
          ),
          const SizedBox(width: 5),
          Text(
            '${review.stars}',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 1.33,
              color: Color(0xFF0C0D0D),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 12,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFEFEF),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: review.percentage,
                  child: Container(
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFCC866),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 50,
            child: Text(
              '${(review.percentage * 100).toInt()}%',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 9,
                fontWeight: FontWeight.w400,
                height: 1.78,
                color: Color(0xFF0C0D0D),
              ),
            ),
          ),
          SizedBox(
            width: 84,
            child: Text(
              '${review.count} đánh giá',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: FontWeight.w400,
                height: 1.33,
                color: Color(0xFF0C0D0D),
              ),
            ),
          ),
        ],
      ),
    );
  }


}
