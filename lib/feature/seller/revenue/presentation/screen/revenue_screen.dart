import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/utils/price_formatter.dart';
import '../../../../../core/widgets/buyer_loading.dart';
import '../../../../../core/widgets/seller_style.dart';
import '../../../main/presentation/cubit/seller_main_cubit.dart';
import '../cubit/revenue_cubit.dart';
import '../cubit/revenue_state.dart';

class SellerRevenueScreen extends StatelessWidget {
  const SellerRevenueScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SellerRevenueCubit(),
    child: const SellerRevenueView(),
  );
}

class SellerRevenueView extends StatefulWidget {
  const SellerRevenueView({super.key});

  @override
  State<SellerRevenueView> createState() => _SellerRevenueViewState();
}

class _SellerRevenueViewState extends State<SellerRevenueView> {
  final _history = GlobalKey();
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final tabs = context.watch<SellerMainCubit?>();
    final cubit = context.read<SellerRevenueCubit>();
    return Scaffold(
      backgroundColor: sellerCanvas,
      body: Column(
        children: [
          SellerTopBar(
            'Doanh thu & Tài chính',
            center: true,
            onBack: tabs == null
                ? Navigator.of(context).maybePop
                : () => tabs.changeTab(0),
          ),
          Expanded(
            child: BlocBuilder<SellerRevenueCubit, SellerRevenueState>(
              builder: (context, state) {
                if (state.isLoading)
                  return const BuyerLoading(message: 'Đang tải doanh thu…');
                if (state.errorMessage case final message?) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(message, textAlign: TextAlign.center),
                        TextButton(
                          onPressed: cubit.loadRevenue,
                          child: const Text('Thử lại'),
                        ),
                      ],
                    ),
                  );
                }
                return RefreshIndicator(
                  onRefresh: cubit.loadRevenue,
                  color: sellerGreen,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(15, 10, 15, 22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _choice(
                                'Đang chờ',
                                state.selectedBalanceTab == BalanceTab.pending,
                                () =>
                                    cubit.selectBalanceTab(BalanceTab.pending),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: _choice(
                                'Đã thanh toán',
                                state.selectedBalanceTab == BalanceTab.paid,
                                () => cubit.selectBalanceTab(BalanceTab.paid),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _balance(state),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            for (final (filter, name) in const [
                              (DateFilter.today, 'Hôm nay'),
                              (DateFilter.week, '7 ngày'),
                              (DateFilter.month, '30 ngày'),
                            ])
                              Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 2,
                                  ),
                                  child: _choice(
                                    name,
                                    state.selectedDateFilter == filter,
                                    () => cubit.selectDateFilter(filter),
                                  ),
                                ),
                              ),
                            IconButton(
                              tooltip: 'Khoảng ngày tùy chọn',
                              icon: const Icon(
                                Icons.calendar_month_outlined,
                                size: 19,
                              ),
                              onPressed: () async {
                                final now = DateTime.now();
                                final range = await showDateRangePicker(
                                  context: context,
                                  firstDate: DateTime(2020),
                                  lastDate: now,
                                  initialDateRange: DateTimeRange(
                                    start:
                                        state.customStartDate ??
                                        now.subtract(const Duration(days: 6)),
                                    end: state.customEndDate ?? now,
                                  ),
                                );
                                if (range != null && mounted)
                                  cubit.setCustomDateRange(
                                    range.start,
                                    range.end,
                                  );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 9),
                        FilledButton(
                          style: sellerPrimaryButton(),
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Yêu cầu đối soát'),
                              content: const Text(
                                'Bản demo chưa kết nối dịch vụ đối soát. Bạn có thể xem danh sách đơn trong lịch sử giao dịch.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Đóng'),
                                ),
                              ],
                            ),
                          ),
                          child: const Text('Yêu cầu Đối soát'),
                        ),
                        const SizedBox(height: 9),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: sellerAmber,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            dense: true,
                            leading: const Icon(
                              Icons.schedule,
                              color: Color(0xFFA85800),
                            ),
                            title: Text(
                              'Chu kỳ đối soát mẫu: ${state.nextSettlementCycle}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF854500),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 9),
                        SellerPanel(
                          padding: EdgeInsets.zero,
                          child: ListTile(
                            dense: true,
                            title: const Text(
                              'Lịch sử Đối soát',
                              style: TextStyle(fontWeight: FontWeight.w800),
                            ),
                            subtitle: const Text(
                              'Xem giao dịch theo trạng thái',
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              final anchor = _history.currentContext;
                              if (anchor != null)
                                Scrollable.ensureVisible(
                                  anchor,
                                  duration: const Duration(milliseconds: 260),
                                );
                            },
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Biểu đồ Doanh thu',
                                style: TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                            _choice(
                              'Cột',
                              state.chartType == ChartType.column,
                              () => cubit.selectChartType(ChartType.column),
                            ),
                            const SizedBox(width: 4),
                            _choice(
                              'Đường',
                              state.chartType == ChartType.line,
                              () => cubit.selectChartType(ChartType.line),
                            ),
                          ],
                        ),
                        const SizedBox(height: 7),
                        SellerPanel(child: _chart(state)),
                        const SizedBox(height: 15),
                        Text(
                          'Lịch sử Giao dịch',
                          key: _history,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          onChanged: (value) => setState(
                            () => _query = value.trim().toLowerCase(),
                          ),
                          decoration: sellerSearchDecoration(
                            'Tìm mã đơn hàng…',
                          ),
                        ),
                        const SizedBox(height: 8),
                        _transactions(state),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _choice(String name, bool selected, VoidCallback onTap) => TextButton(
    style: TextButton.styleFrom(
      backgroundColor: selected ? sellerGreen : Colors.white,
      foregroundColor: selected ? Colors.white : sellerMuted,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      minimumSize: const Size(0, 36),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
    onPressed: onTap,
    child: Text(
      name,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 12),
    ),
  );

  Widget _balance(SellerRevenueState state) {
    final pending = state.selectedBalanceTab == BalanceTab.pending;
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: sellerGreen,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            pending
                ? 'Số tiền đơn đang chờ thanh toán'
                : 'Số tiền đơn đã thanh toán',
            style: const TextStyle(color: Colors.white, fontSize: 13),
          ),
          const SizedBox(height: 5),
          Text(
            PriceFormatter.formatPrice(
              pending ? state.pendingBalance : state.paidBalance,
            ),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 30,
            ),
          ),
        ],
      ),
    );
  }

  Widget _chart(SellerRevenueState state) => Container(
    height: 135,
    padding: const EdgeInsets.all(9),
    decoration: BoxDecoration(
      color: const Color(0xFFEBFAEF),
      borderRadius: BorderRadius.circular(10),
    ),
    child: state.dailyRevenue.isEmpty
        ? const Center(child: Text('Không có dữ liệu'))
        : CustomPaint(
            size: Size.infinite,
            painter: _RevenueChart(
              state.dailyRevenue.values.toList(),
              state.chartType,
            ),
          ),
  );

  Widget _transactions(SellerRevenueState state) {
    final items = state.filteredTransactions
        .where((item) => item.orderId.toLowerCase().contains(_query))
        .toList();
    if (items.isEmpty)
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: Text('Không có giao dịch phù hợp')),
      );
    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: SellerPanel(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '#${item.orderId.replaceFirst('#', '')}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.status == BalanceTab.paid
                              ? 'Đã thanh toán'
                              : 'Đang chờ',
                          style: const TextStyle(color: sellerMuted),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    PriceFormatter.formatPrice(item.totalValue),
                    style: const TextStyle(
                      color: sellerGreen,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _RevenueChart extends CustomPainter {
  const _RevenueChart(this.values, this.type);

  final List<double> values;
  final ChartType type;

  @override
  void paint(Canvas canvas, Size size) {
    final maxValue = values.fold(1.0, math.max);
    final step = size.width / values.length;
    final paint = Paint()
      ..color = const Color(0xFF4E91E9)
      ..strokeWidth = 2;
    final points = [
      for (var i = 0; i < values.length; i++)
        Offset(
          (i + .5) * step,
          size.height * (1 - values[i].clamp(0, maxValue) / maxValue),
        ),
    ];
    if (type == ChartType.column) {
      for (final point in points) {
        canvas.drawRect(
          Rect.fromLTRB(
            point.dx - step * .36,
            point.dy,
            point.dx + step * .36,
            size.height,
          ),
          paint,
        );
      }
    } else {
      for (var i = 1; i < points.length; i++) {
        canvas.drawLine(points[i - 1], points[i], paint);
      }
      for (final point in points) canvas.drawCircle(point, 2.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RevenueChart oldDelegate) =>
      oldDelegate.type != type || oldDelegate.values != values;
}
