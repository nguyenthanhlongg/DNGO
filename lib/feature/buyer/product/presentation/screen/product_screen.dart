import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/config/app_config.dart';
import '../../../../../core/config/route_name.dart';
import '../../../../../core/widgets/buyer_catalog_style.dart';
import '../../../../../core/widgets/buyer_loading.dart';
import '../cubit/product_cubit.dart';
import '../cubit/product_state.dart';

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ProductCubit()..loadProductData(),
    child: const ProductView(),
  );
}

class ProductView extends StatefulWidget {
  const ProductView({super.key});

  @override
  State<ProductView> createState() => _ProductViewState();
}

class _ProductViewState extends State<ProductView> {
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_loadMore);
  }

  void _loadMore() {
    if (_scroll.position.extentAfter < 240) {
      context.read<ProductCubit>().loadMoreProducts();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: catalogCanvas,
    body: SafeArea(
      child: BlocBuilder<ProductCubit, ProductState>(
        builder: (context, state) {
          final cubit = context.read<ProductCubit>();
          return switch (state) {
            ProductLoaded() => _catalog(state, cubit),
            ProductError(:final message, :final requiresLogin) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: requiresLogin
                        ? () => Navigator.pushNamed(context, RouteName.login)
                        : cubit.loadProductData,
                    child: Text(requiresLogin ? 'Đăng nhập' : 'Thử lại'),
                  ),
                ],
              ),
            ),
            _ => const BuyerLoading(message: 'Đang tải món ăn…'),
          };
        },
      ),
    ),
  );

  Widget _catalog(ProductLoaded state, ProductCubit cubit) {
    final wide = MediaQuery.sizeOf(context).width >= 620;
    return RefreshIndicator(
      onRefresh: cubit.refreshData,
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Món ăn',
                    style: TextStyle(
                      color: catalogInk,
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  CatalogSearchButton(
                    label: 'Tìm món ăn, ví dụ Bún bò Huế',
                    onTap: () => Navigator.pushNamed(context, RouteName.search),
                  ),
                  const SizedBox(height: 20),
                  const CatalogHeading('Danh mục'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final category in state.categories)
                        ActionChip(
                          label: Text(category.tenDanhMucMonAn),
                          labelStyle: const TextStyle(
                            color: catalogGreen,
                            fontWeight: FontWeight.w700,
                          ),
                          backgroundColor: catalogMint,
                          side: BorderSide.none,
                          onPressed: () => Navigator.pushNamed(
                            context,
                            RouteName.categoryProducts,
                            arguments: {
                              'categoryId': category.maDanhMucMonAn,
                              'categoryName': category.tenDanhMucMonAn,
                            },
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const CatalogHeading('Tất cả món ăn'),
                ],
              ),
            ),
          ),
          if (state.monAnList.isEmpty)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Chưa có món ăn nào')),
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
            sliver: SliverGrid.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: wide ? 3 : 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                mainAxisExtent: wide ? 220 : 191,
              ),
              itemCount: state.monAnList.length,
              itemBuilder: (context, index) =>
                  _DishCard(state.monAnList[index]),
            ),
          ),
          if (state.isLoadingMore)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: BuyerLoadingSmall(size: 28)),
              ),
            ),
        ],
      ),
    );
  }
}

class _DishCard extends StatelessWidget {
  const _DishCard(this.dish);

  final MonAnWithImage dish;

  @override
  Widget build(BuildContext context) {
    final metadata = [
      if (dish.cookTime case final minutes?) '$minutes phút',
      if (dish.servings case final servings?) '$servings người',
    ].join(' · ');
    final image = dish.imageUrl;
    final source =
        image.isEmpty || image.startsWith('http') || image.startsWith('assets/')
        ? image
        : '${AppConfig.imageBaseUrl}${image.startsWith('/') ? '' : '/'}$image';

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
        side: const BorderSide(color: catalogBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          RouteName.productDetail,
          arguments: dish.monAn.maMonAn,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: CatalogPhoto(
                source,
                placeholder: Icons.restaurant_outlined,
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dish.monAn.tenMonAn,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: catalogInk,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (metadata.isNotEmpty)
                    Text(
                      metadata,
                      maxLines: 1,
                      style: const TextStyle(color: catalogMuted, fontSize: 12),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
