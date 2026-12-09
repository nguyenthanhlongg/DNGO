import 'package:flutter/material.dart';

import 'seller_style.dart';

class SellerBottomNavigation extends StatelessWidget {
  const SellerBottomNavigation({
    super.key,
    required this.currentIndex,
    this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int>? onTap;

  static const _destinations = [
    (0, 'Trang chủ', Icons.home_outlined, Icons.home),
    (2, 'Đơn hàng', Icons.assignment_outlined, Icons.assignment),
    (1, 'Sản phẩm', Icons.inventory_2_outlined, Icons.inventory_2),
    (3, 'Doanh số', Icons.show_chart_rounded, Icons.show_chart_rounded),
    (4, 'Tài khoản', Icons.account_circle_outlined, Icons.account_circle),
  ];

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    elevation: 4,
    child: SafeArea(
      top: false,
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            for (final (index, label, outline, filled) in _destinations)
              Expanded(
                child: Semantics(
                  selected: index == currentIndex,
                  button: true,
                  child: InkWell(
                    onTap: () => onTap?.call(index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          index == currentIndex ? filled : outline,
                          size: 21,
                          color: index == currentIndex
                              ? sellerGreen
                              : sellerMuted,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            color: index == currentIndex
                                ? sellerGreen
                                : sellerMuted,
                            fontWeight: index == currentIndex
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
