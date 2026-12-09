import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/widgets/buyer_loading.dart';
import '../cubit/search_cubit.dart';
import '../cubit/search_state.dart';
import '../../../../../core/widgets/search_result_card.dart';
import '../../../../../core/widgets/ingredient_grid_card.dart';
import '../../../../../core/config/route_name.dart';
import '../../../../../core/router/app_router.dart';

/// Search result screen displaying search results
class SearchResultScreen extends StatelessWidget {
  final String searchQuery;
  
  const SearchResultScreen({super.key, required this.searchQuery});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SearchCubit()..search(searchQuery),
      child: _SearchResultScreenView(searchQuery: searchQuery),
    );
  }
}

enum _SearchFilter { all, dishes, ingredients, stalls }

class _SearchResultScreenView extends StatefulWidget {
  final String searchQuery;
  
  const _SearchResultScreenView({required this.searchQuery});

  @override
  State<_SearchResultScreenView> createState() => _SearchResultScreenViewState();
}

class _SearchResultScreenViewState extends State<_SearchResultScreenView> {
  _SearchFilter _filter = _SearchFilter.all;


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1C1C1E)),
          onPressed: () => Navigator.pop(context),
        ),
        title: InkWell(
          onTap: () => Navigator.pushNamed(context, RouteName.search),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFB4B4B4)),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const Icon(Icons.search, size: 18, color: Color(0xFF008BD2)),
                const SizedBox(width: 6),
                Expanded(child: Text(widget.searchQuery, maxLines: 1, overflow: TextOverflow.ellipsis)),
              ],
            ),
          ),
        ),
        actions: [
          PopupMenuButton<_SearchFilter>(
            tooltip: 'Lọc kết quả',
            onSelected: (value) => setState(() => _filter = value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: _SearchFilter.all, child: Text('Tất cả')),
              PopupMenuItem(value: _SearchFilter.dishes, child: Text('Món ăn')),
              PopupMenuItem(value: _SearchFilter.ingredients, child: Text('Nguyên liệu')),
              PopupMenuItem(value: _SearchFilter.stalls, child: Text('Gian hàng')),
            ],
            child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Icon(Icons.tune, color: Color(0xFF008BD2)),
            ),
          ),
        ],
      ),
      body: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          if (state is SearchLoading) {
            return _buildLoadingView();
          } else if (state is SearchSuccess) {
            return _buildSuccessView(context, state);
          } else if (state is SearchEmpty) {
            return _buildEmptyView(state.query);
          } else if (state is SearchError) {
            return _buildErrorView(context, state.message);
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }

  Widget _buildLoadingView() {
    return const BuyerLoading(
              message: 'Đang tải...',
            );
  }

  Widget _buildSuccessView(BuildContext context, SearchSuccess state) {
    final showStalls = _filter == _SearchFilter.all || _filter == _SearchFilter.stalls;
    final showDishes = _filter == _SearchFilter.all || _filter == _SearchFilter.dishes;
    final showIngredients = _filter == _SearchFilter.all || _filter == _SearchFilter.ingredients;
    final count = (showStalls ? state.data.stalls.length : 0) +
        (showDishes ? state.data.dishes.length : 0) +
        (showIngredients ? state.data.ingredients.length : 0);
    if (count == 0) return _buildEmptyView(widget.searchQuery);
    return ListView(
      children: [
        // Header
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Tìm thấy $count kết quả',
            style: const TextStyle(
              fontFamily: 'Roboto',
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Color(0xFF8E8E93),
            ),
          ),
        ),

        // Gian hàng
        if (showStalls && state.data.stalls.isNotEmpty) ...[
          _buildSectionHeader('Gian hàng (${state.data.stalls.length})'),
          ...state.data.stalls.map((stall) => SearchResultCard(
                title: stall.name,
                subtitle: 'Gian hàng',
                imageUrl: stall.image,
                defaultIcon: Icons.store,
                onTap: () {
                  AppRouter.navigateTo(
                    context,
                    RouteName.shop,
                    arguments: stall.id,
                  );
                },
              )),
          const SizedBox(height: 16),
        ],

        // Món ăn
        if (showDishes && state.data.dishes.isNotEmpty) ...[
          _buildSectionHeader('Món ăn (${state.data.dishes.length})'),
          ...state.data.dishes.map((dish) => SearchResultCard(
                title: dish.name,
                subtitle: 'Món ăn',
                imageUrl: dish.image,
                defaultIcon: Icons.restaurant,
                onTap: () {
                  AppRouter.navigateTo(
                    context,
                    RouteName.productDetail,
                    arguments: dish.id,
                  );
                },
              )),
          const SizedBox(height: 16),
        ],

        // Nguyên liệu
        if (showIngredients && state.data.ingredients.isNotEmpty) ...[
          _buildSectionHeader('Nguyên liệu (${state.data.ingredients.length})'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.86,
              children: [
                for (final ingredient in state.data.ingredients)
                  IngredientGridCard(
                    name: ingredient.name,
                    imagePath: ingredient.image,
                    onTap: () => AppRouter.navigateTo(
                      context,
                      RouteName.ingredientDetail,
                      arguments: {
                        'maNguyenLieu': ingredient.id,
                        'name': ingredient.name,
                        'image': ingredient.image ?? '',
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Color(0xFF00B40F),
        ),
      ),
    );
  }

  Widget _buildEmptyView(String query) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Không tìm thấy kết quả cho "$query"',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Thử tìm kiếm với từ khóa khác',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 14,
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 80,
            color: Colors.red[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Đã có lỗi xảy ra',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Roboto',
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<SearchCubit>().search(widget.searchQuery);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00B40F),
              foregroundColor: Colors.white,
            ),
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

}
