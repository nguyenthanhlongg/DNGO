import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import '../config/app_config.dart';
import '../models/order_activity.dart';
import '../services/auth/simple_auth_helper.dart';

class OrderTimeline extends StatelessWidget {
  const OrderTimeline({super.key, required this.events, this.expanded = true});

  final List<OrderActivity> events;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    if (events.isEmpty) return const SizedBox.shrink();
    return ExpansionTile(
      initiallyExpanded: expanded,
      shape: const Border(),
      collapsedShape: const Border(),
      tilePadding: const EdgeInsets.symmetric(horizontal: 13),
      childrenPadding: const EdgeInsets.only(bottom: 5),
      leading: const Icon(Icons.timeline_outlined),
      title: const Text(
        'Lịch sử đơn hàng',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
      children: [for (final event in events) _ActivityTile(event: event)],
    );
  }
}

class OrderNotificationsButton extends StatelessWidget {
  const OrderNotificationsButton({
    super.key,
    required this.role,
    this.openOrder,
  });
  final String role;
  final ValueChanged<String>? openOrder;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: const Icon(Icons.notifications_outlined),
    tooltip: 'Thông báo đơn hàng',
    onPressed: () async {
      final orderId = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        showDragHandle: true,
        builder: (_) => FractionallySizedBox(
          heightFactor: .72,
          child: _Notifications(role: role, canOpenOrder: openOrder != null),
        ),
      );
      if (context.mounted && orderId != null) openOrder?.call(orderId);
    },
  );
}

class _Notifications extends StatefulWidget {
  const _Notifications({required this.role, required this.canOpenOrder});
  final String role;
  final bool canOpenOrder;

  @override
  State<_Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<_Notifications> {
  late Future<List<OrderActivity>> _events = _load();

  Future<List<OrderActivity>> _load() async {
    final token = await getToken();
    if (token == null) throw StateError('Missing session');
    final uri = Uri.parse('${AppConfig.baseUrl}/${widget.role}/notifications');
    final response = await http
        .get(uri, headers: {'Authorization': 'Bearer $token'})
        .timeout(const Duration(seconds: 10));
    final data = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode != 200 || data is! Map || data['success'] != true) {
      throw StateError('Cannot load notifications');
    }
    return OrderActivity.parseList(data['data']);
  }

  void _refresh() => setState(() => _events = _load());

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(18, 0, 8, 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Thông báo đơn hàng',
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            IconButton(
              onPressed: _refresh,
              icon: const Icon(Icons.refresh),
              tooltip: 'Làm mới thông báo',
            ),
          ],
        ),
      ),
      Expanded(
        child: FutureBuilder<List<OrderActivity>>(
          future: _events,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(
                child: TextButton(
                  onPressed: _refresh,
                  child: const Text('Không tải được thông báo. Thử lại'),
                ),
              );
            }
            final events = snapshot.data ?? [];
            if (events.isEmpty) {
              return const Center(child: Text('Chưa có thông báo đơn hàng.'));
            }
            return ListView.separated(
              itemCount: events.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final event = events[index];
                return _ActivityTile(
                  event: event,
                  showOrder: true,
                  onTap: widget.canOpenOrder && event.orderId.isNotEmpty
                      ? () => Navigator.of(context).pop(event.orderId)
                      : null,
                );
              },
            );
          },
        ),
      ),
    ],
  );
}

class _ActivityTile extends StatelessWidget {
  const _ActivityTile({
    required this.event,
    this.showOrder = false,
    this.onTap,
  });
  final OrderActivity event;
  final bool showOrder;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final title = event.title.isEmpty ? 'Cập nhật đơn hàng' : event.title;
    final detail = [
      if (showOrder) '#${event.orderId}',
      if (event.time != null)
        DateFormat('HH:mm · dd/MM/yyyy').format(event.time!.toLocal()),
      if (event.note.isNotEmpty) event.note,
    ];
    final icon = switch (event.kind) {
      'cancelled' => Icons.cancel_outlined,
      'delivery_failed' => Icons.warning_amber_rounded,
      'shipping' => Icons.local_shipping_outlined,
      'delivered' => Icons.check_circle_outline,
      'picked_up' || 'accepted' => Icons.inventory_2_outlined,
      _ => Icons.receipt_long_outlined,
    };
    return ListTile(
      dense: true,
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title),
      subtitle: detail.isEmpty ? null : Text(detail.join('\n')),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
