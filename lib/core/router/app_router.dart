import '../../feature/shipper/presentation/shipper_workspace.dart';
import '../theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../feature/buyer/ingredient/presentation/ingredient_detail/screen/ingredient_detail_page.dart';
import '../../feature/buyer/ingredient/presentation/category_ingredient/screen/category_ingredient_screen.dart';
import '../../feature/buyer/shops/presentation/screen/all_shops_screen.dart';
import '../../feature/buyer/shop/presentation/shop_page.dart';
import '../../feature/buyer/shop/presentation/shop_cubit.dart';
import '../../feature/seller/ingredient/presentation/cubit/ingredient_state.dart';
import '../../feature/seller/ingredient/add/presentation/screen/add_ingredient_screen.dart';
import '../../feature/seller/ingredient/update/presentation/screen/update_ingredient_screen.dart';
import '../../feature/seller/user/presentation/screen/seller_user_screen.dart';
import '../../feature/seller/main/presentation/screen/seller_main_screen.dart';
import '../../feature/seller/order/presentation/screen/order_screen.dart';
import '../../feature/seller/revenue/presentation/screen/revenue_screen.dart';
import '../../feature/admin/map/update/presentation/screen/update_stall_screen.dart';
import '../models/market_map_model.dart';
import '../../feature/admin/presentation/admin_workspace.dart';
import '../../feature/admin/market/presentation/screen/market_info_screen.dart';
import '../config/route_name.dart';
import '../widgets/shared_bottom_navigation.dart';
import '../widgets/seller_bottom_navigation.dart';
import '../../feature/buyer/search/presentation/screen/search_result_screen.dart';
import '../../feature/splash/presentation/screen/splash_page.dart';
import '../../feature/login/presentation/screen/login_page.dart';
import '../../feature/signup/presentation/screen/signup_page.dart';
import '../../feature/buyer/main/presentation/screen/main_screen.dart';
import '../../feature/buyer/productdetail/presentation/screen/productdetail_screen.dart';
import '../../feature/buyer/menudetail/presentation/screen/menudetail_screen.dart';
import '../../feature/buyer/review/presentation/screen/review_page.dart';
import '../../feature/buyer/cart/presentation/screen/cart_page.dart';
import '../../feature/buyer/payment/presentation/screen/payment_page.dart';
import '../../feature/buyer/order/presentation/order_detail/screen/order_detail_page.dart';
import '../../feature/buyer/order/presentation/order/screen/order_page.dart';
import '../../feature/buyer/order/presentation/order/cubit/order_cubit.dart';
import '../../feature/buyer/search/presentation/screen/search_screen.dart';
import '../../feature/buyer/product/presentation/screen/category_product_screen.dart';
import '../../feature/chat/presentation/screen/chat_hub_screen.dart';
import '../../feature/user/presentation/edit_profile/screen/edit_profile_page.dart';

/// Quản lý navigation và routing của ứng dụng
/// Sử dụng onGenerateRoute để tạo route động
class AppRouter {
  AppRouter._();

  /// Global navigator key to access navigator without context
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Generate route based on route settings
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RouteName.splash:
        return _buildRoute(settings, const SplashPage());

      case RouteName.main:
        final args = settings.arguments as int?;
        return _buildRoute(settings, MainScreen(initialIndex: args ?? 0));

      case RouteName.home:
        return _buildRoute(settings, const MainScreen(initialIndex: 0));

      case RouteName.login:
        return _buildRoute(settings, const LoginPage());

      case RouteName.ingredient:
        return _buildRoute(settings, const MainScreen(initialIndex: 3));

      case RouteName.ingredientDetail:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildRoute(
          settings,
          IngredientDetailPage(
            maNguyenLieu: args?['maNguyenLieu'],
            ingredientName: args?['name'] ?? '',
            ingredientImage: args?['image'] ?? '',
            price: args?['price'] ?? '',
            unit: args?['unit'],
            shopName: args?['shopName'],
          ),
        );

      case RouteName.register:
        return _buildRoute(settings, const SignUpPage());

      case RouteName.productList:
        return _buildRoute(settings, const MainScreen(initialIndex: 1));

      case RouteName.productDetail:
        return _buildRoute(settings, const ProductDetailScreen());

      case RouteName.menuDetail:
        return _buildRoute(settings, const MenuDetailScreen());

      case RouteName.user:
        return _buildRoute(settings, const MainScreen(initialIndex: 4));

      case RouteName.reviews:
        return _buildRoute(settings, const ReviewPage());

      case RouteName.cart:
        return _buildRoute(settings, const CartPage());

      case RouteName.payment:
      case RouteName.checkout:
        return _buildRoute(settings, const PaymentPage());

      case RouteName.orderDetail:
        return _buildRoute(
          settings,
          OrderDetailPage(orderId: settings.arguments as String?),
        );

      case RouteName.orderList:
        return _buildRoute(
          settings,
          OrderPage(initialFilter: settings.arguments as OrderFilterType? ?? OrderFilterType.all),
        );

      case RouteName.search:
        return _buildRoute(settings, const SearchScreen());

      case RouteName.productSearch:
        return _buildRoute(
          settings,
          SearchResultScreen(searchQuery: settings.arguments as String? ?? ''),
        );

      case RouteName.chat:
        return _buildRoute(settings, const ChatHubScreen());

      case RouteName.categoryProducts:
        final args = settings.arguments as Map<String, String>?;
        return _buildRoute(
          settings,
          CategoryProductScreen(
            categoryId: args?['categoryId'] ?? '',
            categoryName: args?['categoryName'] ?? 'Danh mục',
          ),
        );

      case RouteName.categoryIngredients:
        final args = settings.arguments as Map<String, dynamic>?;
        return _buildRoute(
          settings,
          CategoryIngredientScreen(
            categoryId: args?['categoryId']?.toString() ?? '',
            categoryName: args?['categoryName']?.toString() ?? 'Danh mục',
          ),
        );

      case RouteName.allShops:
        return _buildRoute(settings, const AllShopsScreen());

      case RouteName.profile:
        return _buildRoute(settings, const EditProfilePage());

      case RouteName.editProfile:
        return _buildRoute(settings, const EditProfilePage());

      case RouteName.shop:
        final shopId = settings.arguments as String? ?? '';
        return _buildRoute(
          settings,
          BlocProvider(
            create: (_) => ShopCubit(),
            child: ShopPage(shopId: shopId),
          ),
        );

      // Seller Routes
      case RouteName.sellerMain:
      case RouteName.sellerHome:
        final initialIndex = settings.arguments as int? ?? 0;
        return _buildRoute(settings, SellerMainScreen(initialIndex: initialIndex));

      case RouteName.sellerAddIngredient:
        return _buildRoute(settings, const AddIngredientScreen());

      case RouteName.sellerUpdateIngredient:
        final ingredient = settings.arguments as SellerIngredient;
        return _buildRoute(settings, UpdateIngredientScreen(ingredient: ingredient));

      case RouteName.sellerUser:
        return _buildRoute(settings, const SellerUserScreen());

      case RouteName.sellerOrder:
        return _buildRoute(settings, const SellerOrderScreen());

      case RouteName.sellerRevenue:
        return _buildRoute(settings, const SellerRevenueScreen());

      case RouteName.shipperHome:
        return _buildRoute(settings, const ShipperWorkspace());

      // Admin Routes
      case RouteName.adminHome:
        return _buildRoute(settings, const AdminWorkspace());

      case RouteName.adminMap:
        return _buildRoute(settings, const AdminWorkspace(initialTab: 2));

      case RouteName.adminUpdateStall:
        final store = settings.arguments as MapStoreInfo?;
        return _buildRoute(settings, UpdateStallScreen(store: store));

      case RouteName.adminSellerManagement:
        return _buildRoute(settings, const AdminWorkspace(initialTab: 1));

      case RouteName.adminUser:
        return _buildRoute(settings, const AdminWorkspace(initialTab: 4));

      case RouteName.adminMarketInfo:
        return _buildRoute(settings, const MarketInfoScreen());

      default:
        return _buildRoute(settings, const _NotFoundScreen());
    }
  }

  static MaterialPageRoute _buildRoute(RouteSettings settings, Widget page) {
    final route = settings.name;
    final tab = switch (route) {
      RouteName.shop ||
      RouteName.ingredientDetail ||
      RouteName.allShops => 3,
      RouteName.orderList ||
      RouteName.orderDetail ||
      RouteName.profile ||
      RouteName.editProfile ||
      RouteName.reviews => 4,
      RouteName.productDetail => 1,
      RouteName.cart || RouteName.payment || RouteName.checkout => 2,
      RouteName.search || RouteName.productSearch => -1,
      _ => null,
    };
    final sellerTab = switch (page) {
      AddIngredientScreen() || UpdateIngredientScreen() => 1,
      SellerOrderScreen() => 2,
      SellerRevenueScreen() => 3,
      SellerUserScreen() => 4,
      _ => null,
    };
    final mobileLayout = sellerTab != null ||
        page is SellerMainScreen ||
        tab != null ||
        page is MainScreen ||
        page is LoginPage ||
        page is SignUpPage ||
        page is SplashPage ||
        page is CategoryProductScreen ||
        page is CategoryIngredientScreen ||
        page is MenuDetailScreen;

    return MaterialPageRoute(
      settings: settings,
      builder: (context) {
        if (!mobileLayout) return page;
        final screen = sellerTab != null
            ? Scaffold(
                body: page,
                bottomNavigationBar: SellerBottomNavigation(
                  currentIndex: sellerTab,
                  onTap: (index) => Navigator.of(context).pushNamedAndRemoveUntil(
                    RouteName.sellerMain,
                    (_) => false,
                    arguments: index,
                  ),
                ),
              )
            : tab == null
            ? page
            : Scaffold(
                body: page,
                bottomNavigationBar: SharedBottomNavigation(currentIndex: tab),
              );
        return ColoredBox(
          color: const Color(0xFFF3F3F3),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: page is MainScreen ? 880 : 460),
              child: LayoutBuilder(
                builder: (context, constraints) => MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    size: Size(constraints.maxWidth, constraints.maxHeight),
                  ),
                  child: SizedBox.expand(child: Theme(data: AppTheme.lightTheme, child: screen)),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  static Future<T?> navigateTo<T>(BuildContext context, String routeName, {Object? arguments}) {
    return Navigator.pushNamed<T>(context, routeName, arguments: arguments);
  }

  static Future<T?> navigateAndRemoveUntil<T>(BuildContext context, String routeName, {Object? arguments}) {
    return Navigator.pushNamedAndRemoveUntil<T>(context, routeName, (route) => false, arguments: arguments);
  }

  static Future<T?> navigateAndReplace<T>(BuildContext context, String routeName, {Object? arguments}) {
    return Navigator.pushReplacementNamed<T, void>(context, routeName, arguments: arguments);
  }

  static void goBack(BuildContext context, {Object? result}) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context, result);
    }
  }
}

class _NotFoundScreen extends StatelessWidget {
  const _NotFoundScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('404')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text('Không tìm thấy trang', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => AppRouter.goBack(context),
              icon: const Icon(Icons.home),
              label: const Text('Về trang chủ'),
            ),
          ],
        ),
      ),
    );
  }
}
