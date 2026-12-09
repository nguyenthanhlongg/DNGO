import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/config/route_name.dart';
import '../../../core/models/order_activity.dart';
import '../../../core/widgets/order_activity_widgets.dart';
import '../../../core/services/auth/simple_auth_helper.dart';
import '../shipper_api.dart';

part 'shipper_orders.dart';
part 'shipper_wallet.dart';

const _green = Color(0xFF337D03);
const _textColor = Color(0xFF172130);
const _muted = Color(0xFF546580);
const _background = Color(0xFFF3F5F8);
const _mint = Color(0xFFDEFFC9);
const _soft = Color(0xFFF4F6F8);
const _blue = Color(0xFF245FC7);
const _amber = Color(0xFFFFF1BF);
const _red = Color(0xFFB42735);

typedef _Data = Map<String, dynamic>;
_Data _map(Object? value) => value is _Data ? value : {};
List<_Data> _rows(Object? value) =>
    value is List ? value.whereType<_Data>().toList() : [];
String _str(_Data value, String field) => value[field]?.toString() ?? '';
int _int(_Data value, String field) => (value[field] as num?)?.toInt() ?? 0;
String _cash(int amount) =>
    '${NumberFormat.decimalPattern('vi').format(amount)}đ';
String _error(Object error) => error is ShipperException
    ? error.message
    : 'Không thể kết nối máy chủ. Vui lòng thử lại.';
DateTime? _localTime(String value) {
  if (value.isEmpty) return null;
  final normalized = value.replaceFirst(' ', 'T');
  final date = DateTime.tryParse(
    RegExp(r'(Z|[+-]\d\d:\d\d)$').hasMatch(normalized)
        ? normalized
        : '${normalized}Z',
  );
  return date?.toUtc().add(const Duration(hours: 7));
}

String _date(String value, String format) {
  final date = _localTime(value);
  return date == null ? '—' : DateFormat(format).format(date);
}

bool _searchMatch(String text, String search) {
  const accents = [
    'aàáạảãâầấậẩẫăằắặẳẵ',
    'eèéẹẻẽêềếệểễ',
    'iìíịỉĩ',
    'oòóọỏõôồốộổỗơờớợởỡ',
    'uùúụủũưừứựửữ',
    'yỳýỵỷỹ',
    'dđ',
  ];
  String normalize(String value) {
    value = value.trim().toLowerCase();
    for (final group in accents) {
      value = value.replaceAll(RegExp('[${group.substring(1)}]'), group[0]);
    }
    return value;
  }

  return normalize(text).contains(normalize(search));
}

class ShipperWorkspace extends StatefulWidget {
  const ShipperWorkspace({super.key});

  @override
  State<ShipperWorkspace> createState() => _ShipperWorkspaceState();
}

class _ShipperWorkspaceState extends State<ShipperWorkspace> {
  final _api = ShipperApi();
  final _snapshot = ValueNotifier<_Data>({});
  var _navigator = GlobalKey<NavigatorState>();
  int _tab = 0;
  String _failure = '';
  bool _loading = true;
  bool _initialAssigned = false;

  _Data get _profile => _map(_snapshot.value['profile']);
  String get _marketId => _str(_profile, 'market_id');
  _Data get _market =>
      _rows(
        _snapshot.value['markets'],
      ).where((row) => row['ma_cho'] == _marketId).firstOrNull ??
      {};

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _snapshot.dispose();
    super.dispose();
  }

  Future<_Data> _request(
    String path, {
    String method = 'GET',
    Map<String, Object?>? body,
  }) async {
    try {
      return _map(await _api.request(path, method: method, body: body));
    } on ShipperException catch (error) {
      if (error.code == 401 && mounted) await _leave();
      rethrow;
    }
  }

  Future<void> _refresh() async {
    try {
      final data = await _request('workspace');
      if (!mounted) return;
      _snapshot.value = data;
      setState(() {
        _loading = false;
        _failure = '';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _failure = _error(error);
      });
    }
  }

  Future<void> _leave({bool revoke = false}) async {
    if (revoke) {
      try {
        await _api.request('sessions/current', method: 'DELETE');
      } catch (_) {}
    }
    await logOut();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(RouteName.login, (_) => false);
    }
  }

  void _open(Widget page) => _navigator.currentState!.push(
    MaterialPageRoute<void>(builder: (_) => page),
  );

  void _pop() => _navigator.currentState?.maybePop();

  void _select(int index, {bool assigned = false}) {
    if (_tab == index && (_tab != 1 || _initialAssigned == assigned)) {
      _navigator.currentState?.popUntil((route) => route.isFirst);
      return;
    }
    setState(() {
      _tab = index;
      _initialAssigned = assigned;
      _navigator = GlobalKey<NavigatorState>();
    });
  }

  void _chooseMarket({bool toMap = false}) {
    _open(
      _MarketPicker(
        markets: _rows(_snapshot.value['markets']),
        selected: _marketId,
        back: _pop,
        choose: (id) async {
          await _request('market', method: 'PUT', body: {'id': id});
          await _refresh();
          if (!mounted) return;
          _pop();
          if (toMap) _select(3);
        },
      ),
    );
  }

  void _openOrder(_Data order) => _open(
    _JobScreen(
      order: order,
      request: _request,
      refresh: _refresh,
      back: _pop,
      onAccept: () => _select(1, assigned: true),
    ),
  );

  Widget _root(_Data data) {
    if (_marketId.isEmpty && _tab < 4) {
      return _MarketPicker(
        markets: _rows(data['markets']),
        selected: '',
        choose: (id) async {
          await _request('market', method: 'PUT', body: {'id': id});
          await _refresh();
        },
      );
    }
    final available = _rows(data['available']);
    final jobs = _rows(data['assigned']);
    return switch (_tab) {
      0 => _ShipperHome(
        profile: _profile,
        market: _market,
        available: available,
        jobs: jobs,
        changeMarket: _chooseMarket,
        openOrder: _openOrder,
        orders: () => _select(1),
        assigned: () => _select(1, assigned: true),
        map: () => _select(3),
        wallet: () => _select(2),
        refresh: _refresh,
      ),
      1 => _OrderList(
        market: _market,
        available: available,
        jobs: jobs,
        initialAssigned: _initialAssigned,
        changeMarket: _chooseMarket,
        openJob: _openOrder,
        refresh: _refresh,
      ),
      2 => _Wallet(
        data: data,
        open: _open,
        request: _request,
        refresh: _refresh,
        back: _pop,
      ),
      3 => _MarketMap(
        market: _market,
        stalls: _rows(data['stalls']),
        jobs: jobs,
        changeMarket: () => _chooseMarket(toMap: true),
        openOrder: _openOrder,
      ),
      _ => _Account(
        profile: _profile,
        market: _market,
        open: _open,
        back: _pop,
        request: _request,
        api: _api,
        refresh: _refresh,
        logout: () => _leave(revoke: true),
        wallet: () => _select(2),
      ),
    };
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: const Color(0xFFE9EEF3),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Theme(
          data: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: _green),
            scaffoldBackgroundColor: _background,
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: _soft,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 13,
                vertical: 12,
              ),
            ),
          ),
          child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: _loading
                ? const Center(child: CircularProgressIndicator())
                : _failure.isNotEmpty && _snapshot.value.isEmpty
                ? _Page(
                    'Shipper',
                    body: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(_failure, textAlign: TextAlign.center),
                            const SizedBox(height: 10),
                            _button('Thử lại', _refresh),
                          ],
                        ),
                      ),
                    ),
                  )
                : Navigator(
                    key: _navigator,
                    onGenerateRoute: (_) => MaterialPageRoute<void>(
                      builder: (_) => ValueListenableBuilder<_Data>(
                        valueListenable: _snapshot,
                        builder: (_, data, _) => _root(data),
                      ),
                    ),
                  ),
            bottomNavigationBar: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              elevation: 0,
              backgroundColor: Colors.white,
              currentIndex: _tab,
              onTap: _select,
              selectedItemColor: _green,
              unselectedItemColor: _muted,
              selectedFontSize: 10,
              unselectedFontSize: 10,
              items: const [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home_outlined),
                  activeIcon: Icon(Icons.home),
                  label: 'Trang chủ',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.list_alt_outlined),
                  label: 'Đơn hàng',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.account_balance_wallet_outlined),
                  label: 'Ví',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.map_outlined),
                  label: 'Bản đồ',
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.account_circle_outlined),
                  label: 'Tài khoản',
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

typedef _Request =
    Future<_Data> Function(
      String path, {
      String method,
      Map<String, Object?>? body,
    });
typedef _OpenPage = void Function(Widget page);

class _Page extends StatelessWidget {
  const _Page(
    this.title, {
    required this.body,
    this.back,
    this.action,
    this.footer,
    this.subtitle,
    this.white = false,
  });
  final String title;
  final Widget body;
  final VoidCallback? back;
  final Widget? action;
  final Widget? footer;
  final Widget? subtitle;
  final bool white;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: back == null ? null : BackButton(onPressed: back),
      automaticallyImplyLeading: false,
      backgroundColor: white ? Colors.white : _green,
      foregroundColor: white ? _textColor : Colors.white,
      centerTitle: back != null,
      title: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
      ),
      actions: [if (action != null) action!],
      bottom: subtitle == null
          ? null
          : PreferredSize(
              preferredSize: const Size.fromHeight(50),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                child: subtitle!,
              ),
            ),
    ),
    body: body,
    bottomNavigationBar: footer == null
        ? null
        : ColoredBox(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 7, 14, 9),
              child: footer,
            ),
          ),
  );
}

Widget _list(List<Widget> children) => ListView(
  padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
  children: children,
);

class _Card extends StatelessWidget {
  const _Card({required this.child, this.color = Colors.white});
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(13),
      boxShadow: const [
        BoxShadow(
          color: Color(0x1518283C),
          blurRadius: 8,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: child,
  );
}

Widget _line(IconData icon, String text, {Color color = _muted}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 3),
  child: Row(
    children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 7),
      Expanded(
        child: Text(text, style: TextStyle(color: color, fontSize: 12)),
      ),
    ],
  ),
);

Widget _heading(String text) => Padding(
  padding: const EdgeInsets.only(bottom: 8),
  child: Text(
    text,
    style: const TextStyle(
      color: _textColor,
      fontWeight: FontWeight.w800,
      fontSize: 15,
    ),
  ),
);

Widget _box(Widget child, {Color color = _soft}) => Container(
  width: double.infinity,
  padding: const EdgeInsets.all(10),
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(9),
  ),
  child: child,
);

Widget _pill(String text, {Color color = _mint}) => DecoratedBox(
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(9),
  ),
  child: Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    child: Text(text, style: const TextStyle(fontSize: 11, color: _textColor)),
  ),
);

Widget _bubble(
  IconData icon, {
  Color color = _green,
  Color background = _mint,
}) => CircleAvatar(
  radius: 18,
  backgroundColor: background,
  foregroundColor: color,
  child: Icon(icon, size: 19),
);

Widget _button(
  String text,
  VoidCallback? tap, {
  IconData? icon,
  bool outline = false,
  bool danger = false,
}) {
  final child = Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (icon != null) ...[Icon(icon, size: 17), const SizedBox(width: 6)],
      Flexible(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
    ],
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  return SizedBox(
    width: double.infinity,
    child: outline
        ? OutlinedButton(
            onPressed: tap,
            style: OutlinedButton.styleFrom(
              foregroundColor: danger ? _red : _green,
              minimumSize: const Size(0, 44),
              shape: shape,
            ),
            child: child,
          )
        : FilledButton(
            onPressed: tap,
            style: FilledButton.styleFrom(
              backgroundColor: danger ? _red : _green,
              foregroundColor: Colors.white,
              minimumSize: const Size(0, 44),
              shape: shape,
            ),
            child: child,
          ),
  );
}

Widget _marketBar(_Data market, VoidCallback tap) => InkWell(
  onTap: tap,
  child: _box(
    color: Colors.white30,
    Row(
      children: [
        const Icon(Icons.storefront_outlined, size: 17, color: Colors.white),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            _str(market, 'ten_cho'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const Icon(Icons.keyboard_arrow_down, color: Colors.white),
      ],
    ),
  ),
);

void _toast(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

class _Action extends StatefulWidget {
  const _Action(
    this.label,
    this.run, {
    this.icon,
    this.enabled = true,
    this.outline = false,
  });
  final String label;
  final Future<void> Function() run;
  final IconData? icon;
  final bool enabled;
  final bool outline;

  @override
  State<_Action> createState() => _ActionState();
}

class _ActionState extends State<_Action> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => _button(
    _busy ? 'Đang xử lý…' : widget.label,
    _busy || !widget.enabled
        ? null
        : () async {
            setState(() => _busy = true);
            try {
              await widget.run();
            } catch (error) {
              if (context.mounted) _toast(context, _error(error));
            } finally {
              if (mounted) setState(() => _busy = false);
            }
          },
    icon: widget.icon,
    outline: widget.outline,
  );
}

Widget _tile(
  IconData icon,
  String title,
  VoidCallback tap, {
  String? detail,
  Color color = _green,
}) => _Card(
  child: InkWell(
    onTap: tap,
    child: Row(
      children: [
        _bubble(icon, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (detail != null)
                Text(
                  detail,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
              Text(
                title,
                style: TextStyle(
                  fontSize: detail == null ? 14 : 22,
                  fontWeight: FontWeight.w800,
                  color: _textColor,
                ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right, color: _muted, size: 19),
      ],
    ),
  ),
);

class _MarketPicker extends StatefulWidget {
  const _MarketPicker({
    required this.markets,
    required this.selected,
    required this.choose,
    this.back,
  });
  final List<_Data> markets;
  final Future<void> Function(String id) choose;
  final String selected;
  final VoidCallback? back;

  @override
  State<_MarketPicker> createState() => _MarketPickerState();
}

class _MarketPickerState extends State<_MarketPicker> {
  String _query = '';
  bool _near = true;

  @override
  Widget build(BuildContext context) {
    final matches = widget.markets
        .where(
          (item) => _searchMatch(
            '${_str(item, 'ten_cho')} ${_str(item, 'dia_chi')}',
            _query,
          ),
        )
        .toList();
    if (_near) {
      matches.sort((a, b) => (a['distance'] as num).compareTo(b['distance'] as num));
    }
    return _Page(
      'Chọn chợ giao hàng',
      back: widget.back,
      body: Column(
        children: [
          ColoredBox(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  TextField(
                    onChanged: (value) => setState(() => _query = value),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.search),
                      hintText: 'Tìm tên chợ hoặc địa chỉ…',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      ChoiceChip(
                        label: const Text('Gần nhất'),
                        selected: _near,
                        onSelected: (value) => setState(() => _near = value),
                      ),
                      const SizedBox(width: 7),
                      ChoiceChip(
                        label: const Text('Tất cả chợ'),
                        selected: !_near,
                        onSelected: (_) => setState(() => _near = false),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _list([
              if (matches.isEmpty)
                const _Card(child: Text('Không tìm thấy chợ phù hợp.')),
              for (final market in matches)
                _Card(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _heading(_str(market, 'ten_cho')),
                      _pill(
                        _str(market, 'ma_cho') == widget.selected
                            ? 'Đang chọn'
                            : 'Điểm lấy hàng',
                      ),
                      const SizedBox(height: 5),
                      _line(Icons.place_outlined, _str(market, 'dia_chi')),
                      _line(Icons.schedule, _str(market, 'hours')),
                      _line(
                        Icons.near_me_outlined,
                        '${_str(market, 'distance').replaceAll('.', ',')} km · dữ liệu demo',
                        color: _blue,
                      ),
                      const SizedBox(height: 6),
                      _Action(
                        'Chọn chợ',
                        () => widget.choose(_str(market, 'ma_cho')),
                        icon: Icons.check,
                      ),
                    ],
                  ),
                ),
            ]),
          ),
        ],
      ),
    );
  }
}

class _ShipperHome extends StatefulWidget {
  const _ShipperHome({
    required this.profile,
    required this.market,
    required this.available,
    required this.jobs,
    required this.changeMarket,
    required this.openOrder,
    required this.orders,
    required this.assigned,
    required this.map,
    required this.wallet,
    required this.refresh,
  });
  final _Data profile;
  final _Data market;
  final List<_Data> available;
  final List<_Data> jobs;
  final VoidCallback changeMarket;
  final ValueChanged<_Data> openOrder;
  final VoidCallback orders, assigned, map, wallet;
  final Future<void> Function() refresh;

  @override
  State<_ShipperHome> createState() => _ShipperHomeState();
}

class _ShipperHomeState extends State<_ShipperHome> {
  int _days = 1;

  @override
  Widget build(BuildContext context) {
    final delivered = widget.jobs.where(
      (job) =>
          job['state'] == 'delivered' &&
          _within(_str(job, 'delivered_at'), _days),
    );
    final cash = widget.jobs
        .where((job) => job['settled'] != true)
        .fold(0, (sum, item) => sum + _int(item, 'cash'));
    return _Page(
      'Trang chủ Shipper',
      subtitle: _marketBar(widget.market, widget.changeMarket),
      action: Row(mainAxisSize: MainAxisSize.min, children: [
        OrderNotificationsButton(
          role: 'shipper',
          openOrder: (id) {
            final order = [...widget.available, ...widget.jobs].where((item) => item['id'] == id).firstOrNull;
            if (order != null) widget.openOrder(order);
          },
        ),
        IconButton(onPressed: widget.refresh, icon: const Icon(Icons.refresh), tooltip: 'Làm mới'),
      ]),
      body: _list([
        _Card(
          color: _mint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Xin chào,',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
              const SizedBox(height: 4),
              Text(
                _str(widget.profile, 'ten_nguoi_dung'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
            ],
          ),
        ),
        _heading('Bộ lọc thời gian'),
        Wrap(
          spacing: 7,
          children: [
            for (final entry in {
              1: 'Hôm nay',
              7: '7 ngày',
              30: '30 ngày',
            }.entries)
              ChoiceChip(
                label: Text(entry.value),
                selected: _days == entry.key,
                onSelected: (_) => setState(() => _days = entry.key),
              ),
          ],
        ),
        const SizedBox(height: 6),
        _tile(
          Icons.schedule,
          '${widget.available.length}',
          widget.orders,
          detail: 'Đơn hàng đang chờ',
        ),
        _tile(
          Icons.local_shipping_outlined,
          '${widget.jobs.where((job) => ['picking', 'traveling'].contains(job['state'])).length}',
          widget.assigned,
          detail: 'Đang lấy hàng hoặc đang giao',
          color: _blue,
        ),
        _tile(
          Icons.check_circle_outline,
          '${delivered.length}',
          widget.assigned,
          detail: 'Đã hoàn thành',
        ),
        _tile(
          Icons.account_balance_wallet_outlined,
          _cash(cash),
          widget.wallet,
          detail: 'Tiền COD đang giữ',
          color: _red,
        ),
        _heading('Thao tác nhanh'),
        _tile(Icons.inventory_2_outlined, 'Nhận đơn hàng mới', widget.orders),
        _tile(Icons.map_outlined, 'Xem bản đồ chợ', widget.map),
        _tile(
          Icons.near_me_outlined,
          'Bắt đầu tuyến giao hàng',
          widget.assigned,
        ),
        if (widget.available.isNotEmpty) ...[
          _heading('Đơn hàng mới gần đây'),
          for (final order in widget.available.take(3))
            _tile(
              Icons.shopping_bag_outlined,
              '#${_str(order, 'id')} · ${_cash(_int(order, 'amount'))}',
              () => widget.openOrder(order),
            ),
        ],
      ]),
    );
  }
}

bool _within(String time, int days) {
  final date = _localTime(time);
  if (date == null) return false;
  final now = DateTime.now().toUtc().add(const Duration(hours: 7));
  final midnight = DateTime.utc(now.year, now.month, now.day);
  return !date.isBefore(midnight.subtract(Duration(days: days - 1)));
}
