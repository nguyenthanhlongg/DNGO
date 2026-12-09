import 'package:flutter/material.dart';
import '../../../../buyer/home/presentation/screen/home_screen.dart';
import '../../../../buyer/product/presentation/screen/product_screen.dart';
import '../../../../buyer/ingredient/presentation/ingredient/screen/ingredient_screen.dart';
import '../../../../user/presentation/screen/user_screen.dart';
import '../../../../buyer/cart/presentation/screen/cart_page.dart';
import '../../../../../core/widgets/shared_bottom_navigation.dart';
import '../../../../../core/widgets/cart_badge_icon.dart';

/// Main Screen với IndexedStack để giữ state của các trang
class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  int _accountVersion = 0;

  void _onTabTapped(int index) {
    setState(() {
      _currentIndex = index;
      if (index == 4) _accountVersion++;
    });
    if (index == 2) {
      refreshCartBadge();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const HomeScreen(),
          const ProductScreen(),
          const CartPage(),
          const IngredientScreen(),
          if (_currentIndex == 4 || _accountVersion > 0 || widget.initialIndex == 4)
            UserScreen(key: ValueKey(_accountVersion))
          else
            const SizedBox.shrink(),
        ],
      ),
      bottomNavigationBar: SharedBottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
      ),
    );
  }
}
