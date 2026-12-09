class OrderActivity {
  const OrderActivity({
    required this.orderId,
    required this.title,
    required this.kind,
    required this.note,
    this.time,
  });

  final String orderId;
  final String title;
  final String kind;
  final String note;
  final DateTime? time;

  static List<OrderActivity> parseList(Object? value) {
    if (value is! List) return const [];
    return [
      for (final item in value.whereType<Map<String, dynamic>>())
        OrderActivity(
          orderId: item['order_id']?.toString() ?? '',
          title: item['title']?.toString() ?? '',
          kind: item['kind']?.toString() ?? '',
          note: item['note']?.toString() ?? '',
          time: DateTime.tryParse(item['time']?.toString() ?? ''),
        ),
    ];
  }
}
