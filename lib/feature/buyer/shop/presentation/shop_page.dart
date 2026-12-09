import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/route_name.dart';
import '../../../../core/utils/price_formatter.dart';
import '../../../../core/widgets/buyer_loading.dart';
import 'shop_cubit.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key, required this.shopId});

  final String shopId;

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  static const _green = Color(0xFF3B8310);
  String? _category;

  @override
  void initState() {
    super.initState();
    context.read<ShopCubit>().loadShop(widget.shopId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: BlocBuilder<ShopCubit, ShopState>(
          builder: (context, state) => switch (state) {
            ShopLoaded() => _shop(state),
            ShopFailure(:final errorMessage) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(errorMessage, textAlign: TextAlign.center),
                      TextButton(
                        onPressed: () => context.read<ShopCubit>().loadShop(widget.shopId),
                        child: const Text('Thử lại'),
                      ),
                    ],
                  ),
                ),
              ),
            _ => const BuyerLoading(message: 'Đang tải gian hàng…'),
          },
        ),
      ),
    );
  }

  Widget _shop(ShopLoaded state) {
    final shop = state.shopInfo;
    final categories = state.products
        .map((product) => product.categoryName)
        .where((name) => name.isNotEmpty)
        .toSet();
    final products = state.products
        .where((product) => _category == null || product.categoryName == _category)
        .toList();

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
            child: Stack(
              children: [
                AspectRatio(
                  aspectRatio: 2.05,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 2, child: _galleryPhoto('shop_header_banner.png')),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: _galleryPhoto('shop_seller_1.png')),
                            const SizedBox(height: 6),
                            Expanded(child: _galleryPhoto('shop_seller_2.png')),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 5,
                  left: 5,
                  child: IconButton.filled(
                    tooltip: 'Quay lại',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                    ),
                    onPressed: () {
                      final navigator = Navigator.of(context);
                      if (navigator.canPop()) {
                        navigator.pop();
                      } else {
                        navigator.pushReplacementNamed(RouteName.ingredient);
                      }
                    },
                    icon: const Icon(Icons.arrow_back, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
            child: Column(
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 23,
                      backgroundColor: const Color(0xFF9097A1),
                      foregroundColor: Colors.white,
                      child: Text(
                        shop.shopName.isEmpty ? '?' : shop.shopName[0].toUpperCase(),
                        style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        shop.shopName,
                        style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                      ),
                    ),
                    Text(shop.shopRating.toStringAsFixed(1)),
                    const Icon(Icons.star, color: Color(0xFFF7C400), size: 20),
                    const SizedBox(width: 6),
                    Text('${shop.reviewCount} đánh giá', style: const TextStyle(fontSize: 12)),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('${shop.productCount} sản phẩm'),
                    PopupMenuButton<String>(
                      tooltip: 'Danh mục',
                      onSelected: (value) => setState(() => _category = value.isEmpty ? null : value),
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: '', child: Text('Tất cả')),
                        for (final category in categories)
                          PopupMenuItem(value: category, child: Text(category)),
                      ],
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                        child: Row(
                          children: [
                            Text(_category ?? 'Danh mục'),
                            const SizedBox(width: 6),
                            const Icon(Icons.expand_more, size: 21),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(
          child: SizedBox(height: 18, child: ColoredBox(color: Color(0xFFF4F3F3))),
        ),
        if (products.isEmpty)
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Chưa có sản phẩm trong danh mục này')),
            ),
          ),
        SliverList.builder(
          itemCount: products.length,
          itemBuilder: (context, index) => _product(products[index], shop.shopName),
        ),
      ],
    );
  }

  Widget _galleryPhoto(String asset) => Image.asset('assets/img/$asset', fit: BoxFit.cover);

  Widget _product(ShopProduct product, String shopName) {
    final image = product.productImage;
    final money = PriceFormatter.formatPrice(product.price);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: InkWell(
                  onTap: () => _openProduct(product, shopName),
                  child: AspectRatio(
                    aspectRatio: 1.25,
                    child: image == null || image.isEmpty
                        ? const Icon(Icons.shopping_basket_outlined)
                        : Image.network(
                            image,
                            fit: BoxFit.contain,
                            errorBuilder: (_, _, _) => const Icon(Icons.shopping_basket_outlined),
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () => _openProduct(product, shopName),
                      child: Text(
                        product.productName,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(shopName, style: const TextStyle(fontSize: 12)),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                money,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: Color(0xFFD61D16),
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              if (product.badge.isNotEmpty)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFA7777),
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    product.badge,
                                    style: const TextStyle(fontSize: 10, color: Colors.white),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        FilledButton(
                          onPressed: () => _buy(product),
                          style: FilledButton.styleFrom(
                            backgroundColor: _green,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          ),
                          child: const Text('Mua ngay'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1, color: Color(0xFFE9E9E9)),
      ],
    );
  }

  void _openProduct(ShopProduct product, String shopName) {
    Navigator.pushNamed(
      context,
      RouteName.ingredientDetail,
      arguments: {
        'maNguyenLieu': product.productId,
        'maGianHang': product.shopId,
        'name': product.productName,
        'image': product.productImage ?? '',
        'price': PriceFormatter.formatPrice(product.price),
        'unit': product.unit,
        'shopName': shopName,
      },
    );
  }

  void _buy(ShopProduct product) {
    Navigator.pushNamed(
      context,
      RouteName.payment,
      arguments: {
        'isBuyNow': true,
        'maNguyenLieu': product.productId,
        'tenNguyenLieu': product.productName,
        'maGianHang': product.shopId,
        'hinhAnh': product.productImage,
        'gia': product.price.toString(),
        'soLuong': 1,
      },
    );
  }
}
