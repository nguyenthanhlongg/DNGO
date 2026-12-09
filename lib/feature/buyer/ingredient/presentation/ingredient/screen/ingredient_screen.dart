import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../../core/widgets/buyer_catalog_style.dart';
import '../cubit/ingredient_cubit.dart';
import '../cubit/ingredient_state.dart';
import '../../../../../../core/widgets/cart_badge_icon.dart';
import '../../../../../../core/widgets/market_selector.dart';
import '../../../../../../core/widgets/buyer_loading.dart';
import '../../../../../../core/config/route_name.dart';
import '../../../../../../core/router/app_router.dart';

class IngredientScreen extends StatelessWidget {
  const IngredientScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => IngredientCubit()..loadIngredientData(),
      child: const _IngredientView(),
    );
  }
}

class _IngredientView extends StatefulWidget {
  const _IngredientView();

  @override
  State<_IngredientView> createState() => _IngredientViewState();
}

class _IngredientViewState extends State<_IngredientView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<IngredientCubit>().loadMoreProducts();
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9); // Load khi scroll đến 90%
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: catalogCanvas,
      body: BlocBuilder<IngredientCubit, IngredientState>(
        builder: (context, state) {
          if (state is IngredientLoading) {
            return const BuyerLoading(message: 'Đang tải nguyên liệu...');
          }

          if (state is IngredientError) {
            return Center(child: Text(state.message));
          }

          if (state is IngredientLoaded) {
            return _buildIngredientContent(context, state);
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildIngredientContent(BuildContext context, IngredientLoaded state) {
    return SafeArea(
      child: Column(
        children: [
          _buildHeader(context, state),
          Expanded(child: _buildScrollableContent(context, state)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, IngredientLoaded state) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 0),
      child: Column(
        children: [
          const CatalogHeading(
            'Nguyên liệu',
            action: CartBadgeIcon(iconSize: 25),
          ),
          const SizedBox(height: 8),
          CatalogSearchButton(
            label: 'Tìm thịt, rau, hải sản…',
            onTap: () => Navigator.pushNamed(context, RouteName.search),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: _buildMarketSelector(context, state),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketSelector(BuildContext context, IngredientLoaded state) {
    return MarketSelector(
      compact: true,
      selectedRegion: state.selectedRegion,
      selectedRegionMa: state.selectedRegionMa,
      selectedMarket: state.selectedMarket,
      selectedMarketMa: state.selectedMarketMa,
      onRegionSelected: (maKhuVuc, tenKhuVuc) {
        // Khi chọn khu vực, chưa load nguyên liệu
        // Chờ user chọn chợ
        context.read<IngredientCubit>().selectRegion(maKhuVuc, tenKhuVuc);
      },
      onMarketSelected: (maCho, tenCho) {
        // Khi chọn chợ, load nguyên liệu theo chợ đó
        context.read<IngredientCubit>().loadIngredientsByMarket(maCho, tenCho);
      },
    );
  }

  Widget _buildScrollableContent(BuildContext context, IngredientLoaded state) {
    return RefreshIndicator(
      onRefresh: () => context.read<IngredientCubit>().refreshData(),
      color: const Color(0xFF00B40F),
      child: SingleChildScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _buildCategorySection(context, state),
            const SizedBox(height: 24),
            _buildShopsSection(context, state),
            const SizedBox(height: 20),
            _buildProductsSection(context, state),

            // Loading indicator khi đang load more
            if (state.isLoadingMore)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF00B40F),
                  ),
                ),
              ),

            // Thông báo khi hết sản phẩm
            if (!state.hasMoreProducts && state.products.isNotEmpty)
              const Padding(
                padding: EdgeInsets.all(16.0),
                child: Center(
                  child: Text(
                    'Đã hiển thị tất cả sản phẩm',
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontSize: 14,
                      color: Color(0xFF8E8E93),
                    ),
                  ),
                ),
              ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(BuildContext context, IngredientLoaded state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CatalogHeading('Danh mục'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final category in [
                ...state.categories,
                ...state.additionalCategories,
              ])
                if (category.maNhomNguyenLieu case final id?)
                  ActionChip(
                    label: Text(category.name),
                    labelStyle: const TextStyle(
                      color: catalogGreen,
                      fontWeight: FontWeight.w700,
                    ),
                    backgroundColor: catalogMint,
                    side: BorderSide.none,
                    onPressed: () => AppRouter.navigateTo(
                      context,
                      RouteName.categoryIngredients,
                      arguments: {
                        'categoryId': id,
                        'categoryName': category.name,
                      },
                    ),
                  ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShopsSection(BuildContext context, IngredientLoaded state) {
    if (state.shops.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          CatalogHeading(
            'Gian hàng',
            action: TextButton(
              onPressed: () =>
                  AppRouter.navigateTo(context, RouteName.allShops),
              style: TextButton.styleFrom(foregroundColor: catalogGreen),
              child: const Text('Xem tất cả'),
            ),
          ),
          const SizedBox(height: 5),
          SizedBox(
            height: 132,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth >= 560
                    ? (constraints.maxWidth - 24) / 3
                    : 146.0;
                return ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: state.shops.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final shop = state.shops[index];
                    return SizedBox(
                      width: width,
                      child: _card(
                        onTap: () => AppRouter.navigateTo(
                          context,
                          RouteName.shop,
                          arguments: shop.id,
                        ),
                        children: [
                          Expanded(
                            child: CatalogPhoto(
                              shop.imagePath ?? '',
                              placeholder: Icons.storefront_outlined,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(9),
                            child: Text(
                              shop.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: catalogInk,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsSection(BuildContext context, IngredientLoaded state) {
    final wide = MediaQuery.sizeOf(context).width >= 620;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Column(
        children: [
          const CatalogHeading('Nguyên liệu tại chợ'),
          const SizedBox(height: 10),
          if (state.products.isEmpty)
            const Text('Chưa có nguyên liệu tại chợ này'),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: wide ? 3 : 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: wide ? 225 : 202,
            ),
            itemCount: state.products.length,
            itemBuilder: (context, index) =>
                _buildProductItem(context, state.products[index]),
          ),
        ],
      ),
    );
  }

  Widget _buildProductItem(BuildContext context, Product product) {
    return _card(
      onTap: () => AppRouter.navigateTo(
        context,
        RouteName.ingredientDetail,
        arguments: {
          'maNguyenLieu': product.maNguyenLieu,
          'name': product.name,
          'image': product.imagePath,
          'price': product.price,
        },
      ),
      children: [
        Expanded(
          child: CatalogPhoto(
            product.imagePath,
            placeholder: Icons.eco_outlined,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 10, 7),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: catalogInk,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                product.price,
                style: const TextStyle(
                  color: catalogGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const Text(
                'Chọn gian hàng ›',
                style: TextStyle(color: catalogMuted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _card({required VoidCallback onTap, required List<Widget> children}) =>
      Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: catalogBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      );
}
