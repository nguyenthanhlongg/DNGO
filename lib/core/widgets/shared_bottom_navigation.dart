import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../config/route_name.dart';

class SharedBottomNavigation extends StatelessWidget {
  const SharedBottomNavigation({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int>? onTap;

  static const _destinations = [
    (RouteName.home, 'Trang chủ', 'add_home.svg'),
    (RouteName.productList, 'Món ăn', 'mon_an_icon.png'),
    (RouteName.cart, 'Giỏ hàng', 'user_personas_presentation-26cd3a.png'),
    (RouteName.ingredient, 'Nguyên liệu', 'ingredient.png'),
    (RouteName.user, 'Tài khoản', 'account_circle.svg'),
  ];

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 62,
          child: Row(
            children: [
              for (var index = 0; index < _destinations.length; index++)
                Expanded(child: _destination(context, index)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _destination(BuildContext context, int index) {
    final (route, label, asset) = _destinations[index];
    final selected = index == currentIndex;
    final isCart = index == 2;
    final isCurrentDestination =
        selected && (onTap != null || ModalRoute.of(context)?.settings.name == route);
    final color = selected ? const Color(0xFF008D12) : const Color(0xFF1B1B20);
    final path = 'assets/img/$asset';

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: isCurrentDestination
            ? null
            : () {
                if (onTap case final callback?) {
                  callback(index);
                } else {
                  final navigator = Navigator.of(context);
                  if (index == 2) {
                    navigator.pushNamed(route);
                  } else {
                    navigator.pushNamedAndRemoveUntil(route, (_) => false);
                  }
                }
              },
        child: ExcludeSemantics(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (asset.endsWith('.svg'))
                SvgPicture.asset(
                  path,
                  width: 23,
                  height: 23,
                  colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                )
              else
                Image.asset(
                  path,
                  height: isCart ? 44 : 23,
                  width: isCart ? 49 : 23,
                  fit: BoxFit.contain,
                  color: !isCart && selected ? color : null,
                ),
              if (!isCart) ...[
                const SizedBox(height: 3),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 10, color: color),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
