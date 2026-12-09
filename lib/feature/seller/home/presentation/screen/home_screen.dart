import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/price_formatter.dart';
import '../../../../../core/widgets/seller_style.dart';
import '../../../main/presentation/cubit/seller_main_cubit.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

class SellerHomeScreen extends StatelessWidget {
  const SellerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SellerHomeCubit()..initializeHome(),
    child: const _SellerHomeView(),
  );
}

class _SellerHomeView extends StatelessWidget {
  const _SellerHomeView();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: sellerCanvas,
    body: BlocBuilder<SellerHomeCubit, SellerHomeState>(
      builder: (context, state) {
        final cubit = context.read<SellerHomeCubit>();
        final tabs = context.read<SellerMainCubit>();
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
                  Text(state.errorMessage!, textAlign: TextAlign.center),
                  TextButton(
                    onPressed: cubit.refreshData,
                    child: const Text('Thử lại'),
                  ),
                ],
              ),
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: cubit.refreshData,
          color: sellerGreen,
          child: ListView(
            padding: EdgeInsets.zero,
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              _storeHeader(state, cubit, () => tabs.changeTab(2)),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 9, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _metric(
                            'Doanh thu hôm nay',
                            PriceFormatter.formatPrice(
                              state.dailyOverview.revenue,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _metric(
                            'Đơn hàng hôm nay',
                            '${state.dailyOverview.orderCount} đơn',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    Material(
                      color: sellerAmber,
                      borderRadius: BorderRadius.circular(12),
                      child: ListTile(
                        visualDensity: VisualDensity.compact,
                        title: const Text(
                          'Cần xác nhận',
                          style: TextStyle(
                            color: Color(0xFF8C4700),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        subtitle: const Text('Đơn hàng mới'),
                        trailing: Text(
                          '${state.dailyOverview.pendingOrderCount}',
                          style: const TextStyle(
                            color: Color(0xFF8C4700),
                            fontSize: 27,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        onTap: () => tabs.changeTab(2),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Phân tích hiệu suất 7 ngày gần nhất',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    SellerPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _chart(state.weeklyRevenue),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: sellerGreen,
                            ),
                            onPressed: () => tabs.changeTab(3),
                            child: const Text('Xem phân tích chi tiết'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    SellerPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Quản lý sản phẩm & tồn kho',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 9),
                          Text(
                            '${state.productInfo.activeProducts} đang bán · ${state.productInfo.lowStockCount} sắp hết hàng',
                          ),
                          const SizedBox(height: 9),
                          FilledButton(
                            style: sellerPrimaryButton(),
                            onPressed: () => tabs.changeTab(1),
                            child: const Text('Chỉnh sửa sản phẩm'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Padding(
                      padding: EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Tài chính',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: _metric(
                            'Số tiền đang chờ',
                            PriceFormatter.formatPrice(
                              state.financeInfo.holdingAmount,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _metric(
                            'Đã thanh toán',
                            PriceFormatter.formatPrice(
                              state.financeInfo.paidAmount,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => tabs.changeTab(3),
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: sellerGreen,
                      ),
                      label: const Text('Xem Doanh thu & Tài chính'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  Widget _storeHeader(
    SellerHomeState state,
    SellerHomeCubit cubit,
    VoidCallback onOrders,
  ) {
    return ColoredBox(
      color: sellerGreen,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Xin chào,',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                        Text(
                          'GIAN HÀNG: ${state.shopName.toUpperCase()}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    tooltip: 'Đơn hàng mới',
                    onPressed: onOrders,
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white24,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.notifications_none_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SellerPanel(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Trạng thái quầy hàng',
                            style: TextStyle(color: sellerMuted, fontSize: 12),
                          ),
                          Text(
                            state.isStoreOpen
                                ? 'Quầy đang mở'
                                : 'Quầy đang đóng',
                            style: TextStyle(
                              color: state.isStoreOpen
                                  ? const Color(0xFF00875F)
                                  : sellerMuted,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: state.isStoreOpen,
                      activeTrackColor: const Color(0xFF0DA879),
                      activeThumbColor: Colors.white,
                      onChanged: (_) => cubit.toggleStoreStatus(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metric(String label, String value) => SellerPanel(
    padding: const EdgeInsets.all(11),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: sellerMuted, fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: sellerInk,
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );

  Widget _chart(Map<String, double> weeklyRevenue) {
    final maximum = weeklyRevenue.values.fold(0.0, math.max);
    return Container(
      height: 129,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFEBFAEF),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final entry in weeklyRevenue.entries)
            Expanded(
              child: Tooltip(
                message:
                    '${entry.key} • ${PriceFormatter.formatPrice(entry.value)}',
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Container(
                      width: 22,
                      height: maximum == 0
                          ? 2
                          : math.max(2, 80 * entry.value / maximum),
                      color: sellerGreen,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      entry.key,
                      style: const TextStyle(fontSize: 10, color: sellerMuted),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
