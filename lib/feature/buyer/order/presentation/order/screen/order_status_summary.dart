import 'package:flutter/material.dart';

import '../cubit/order_cubit.dart';

class OrderStatusSummary extends StatelessWidget {
  const OrderStatusSummary({
    super.key,
    required this.state,
    required this.onSelect,
  });

  final OrderLoaded state;
  final ValueChanged<OrderFilterType> onSelect;

  @override
  Widget build(BuildContext context) {
    final statuses = [
      (OrderFilterType.pending, 'Chờ xác nhận', state.pendingCount),
      (OrderFilterType.processing, 'Đang xử lý', state.processingCount),
      (OrderFilterType.shipping, 'Đang giao', state.shippingCount),
      (OrderFilterType.delivered, 'Giao thành công', state.deliveredCount),
    ];
    return Material(
      color: const Color(0xFFE8FCDD),
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: [
          for (final (filter, label, count) in statuses)
            Expanded(
              child: InkWell(
                onTap: () => onSelect(filter),
                child: Container(
                  color: state.filterType == filter ? const Color(0xFFC8F4B5) : null,
                  padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 10),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('$count', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      SizedBox(
                        height: 26,
                        child: Center(
                          child: Text(
                            label,
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontSize: 10, color: Color(0xFF137126)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
