import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../../core/config/route_name.dart';
import '../../../core/services/auth/simple_auth_helper.dart';
import '../../../core/services/market_manager_service.dart';
import 'admin_export.dart'
    if (dart.library.html) 'admin_export_web.dart'
    as exports;

part 'admin_merchants.dart';
part 'admin_taxes.dart';
part 'admin_account.dart';

const _green = Color(0xFF48A94B);
const _deepGreen = Color(0xFF2D7933);
const _ink = Color(0xFF192230);
const _muted = Color(0xFF596C85);
const _paper = Color(0xFFF2F5F8);
const _field = Color(0xFFF4F7FA);
const _paleGreen = Color(0xFFE5F4E7);
const _paleRed = Color(0xFFFFE2E2);
const _red = Color(0xFFBC2D37);

typedef _Data = Map<String, dynamic>;
typedef _Open =
    void Function(String title, WidgetBuilder body, {WidgetBuilder? action});

_Data _map(Object? value) => value is _Data ? value : <String, dynamic>{};
List<_Data> _rows(Object? value) =>
    value is List ? value.whereType<_Data>().toList() : [];
String _text(_Data row, String key) => row[key]?.toString() ?? '';
int _number(_Data row, String key) => (row[key] as num?)?.toInt() ?? 0;
String _money(int value) =>
    '${NumberFormat.decimalPattern('vi').format(value)} VNĐ';
String _date(String value, String pattern) {
  final date = DateTime.tryParse(value);
  if (date == null) return '—';
  return DateFormat(
    pattern,
  ).format(date.isUtc ? date.add(const Duration(hours: 7)) : date);
}

String _month(String value) => _date('$value-01', 'MM/yyyy');
String _currentMonth() => DateFormat(
  'yyyy-MM',
).format(DateTime.now().toUtc().add(const Duration(hours: 7)));
String _error(Object error) => error is MarketManagerException
    ? error.message
    : 'Không thể kết nối máy chủ. Vui lòng thử lại.';
bool _matches(String text, String query) {
  String normalize(String value) =>
      _removeDiacritics(value.trim().toLowerCase()).replaceAll('đ', 'd');
  return normalize(text).contains(normalize(query));
}

String _removeDiacritics(String input) {
  const groups = [
    'aàáạảãâầấậẩẫăằắặẳẵ',
    'eèéẹẻẽêềếệểễ',
    'iìíịỉĩ',
    'oòóọỏõôồốộổỗơờớợởỡ',
    'uùúụủũưừứựửữ',
    'yỳýỵỷỹ',
  ];
  for (final group in groups) {
    input = input.replaceAll(RegExp('[${group.substring(1)}]'), group[0]);
  }
  return input;
}

class AdminWorkspace extends StatefulWidget {
  const AdminWorkspace({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  State<AdminWorkspace> createState() => _AdminWorkspaceState();
}

class _AdminWorkspaceState extends State<AdminWorkspace> {
  final _api = MarketManagerService();
  var _navigator = GlobalKey<NavigatorState>();
  late int _tab = widget.initialTab;

  void _select(int index) {
    if (_tab == index) {
      _navigator.currentState?.popUntil((route) => route.isFirst);
      return;
    }
    setState(() {
      _tab = index;
      _navigator = GlobalKey<NavigatorState>();
    });
  }

  void _open(String title, WidgetBuilder body, {WidgetBuilder? action}) {
    _navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (context) => _AdminPage(
          title: title,
          back: () => Navigator.of(context).pop(),
          action: action?.call(context),
          body: body(context),
        ),
      ),
    );
  }

  Future<void> _logout() async {
    try {
      await _api.request('sessions/current', method: 'DELETE');
    } catch (_) {
      // Clear local authentication even when the demo API is offline.
    }
    await logOut();
    if (!mounted) return;
    Navigator.of(
      context,
    ).pushNamedAndRemoveUntil(RouteName.login, (_) => false);
  }

  Widget _root() => switch (_tab) {
    0 => _AdminHome(api: _api, select: _select, open: _open, logout: _logout),
    1 => _AdminMerchants(api: _api, open: _open),
    2 => _AdminLedger(api: _api),
    3 => _AdminTaxes(api: _api, open: _open),
    _ => _AdminAccount(api: _api, open: _open, logout: _logout),
  };

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xFFE9EDF1),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Theme(
            data: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(seedColor: _deepGreen),
              scaffoldBackgroundColor: _paper,
              filledButtonTheme: FilledButtonThemeData(
                style: FilledButton.styleFrom(
                  backgroundColor: _deepGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                  minimumSize: const Size(0, 45),
                ),
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: _field,
                hintStyle: const TextStyle(color: _muted, fontSize: 13),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 13,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            child: Scaffold(
              resizeToAvoidBottomInset: false,
              body: Navigator(
                key: _navigator,
                onGenerateRoute: (_) => MaterialPageRoute<void>(
                  builder: (_) =>
                      KeyedSubtree(key: ValueKey(_tab), child: _root()),
                ),
              ),
              bottomNavigationBar: SafeArea(
                top: false,
                child: BottomNavigationBar(
                  type: BottomNavigationBarType.fixed,
                  backgroundColor: Colors.white,
                  elevation: 0,
                  selectedItemColor: _deepGreen,
                  unselectedItemColor: _muted,
                  selectedFontSize: 10,
                  unselectedFontSize: 10,
                  currentIndex: _tab,
                  onTap: _select,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.home_outlined),
                      activeIcon: Icon(Icons.home),
                      label: 'Trang chủ',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.group_outlined),
                      activeIcon: Icon(Icons.group),
                      label: 'Tiểu thương',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.menu_book_outlined),
                      activeIcon: Icon(Icons.menu_book),
                      label: 'Sổ chợ',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.payments_outlined),
                      activeIcon: Icon(Icons.payments),
                      label: 'Thuế',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.account_circle_outlined),
                      activeIcon: Icon(Icons.account_circle),
                      label: 'Cá nhân',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AdminPage extends StatelessWidget {
  const _AdminPage({
    required this.title,
    required this.body,
    this.footer,
    this.back,
    this.action,
  });
  final String title;
  final Widget body;
  final Widget? footer;
  final Widget? action;
  final VoidCallback? back;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      backgroundColor: _green,
      foregroundColor: Colors.white,
      automaticallyImplyLeading: false,
      centerTitle: true,
      leading: back == null ? null : BackButton(onPressed: back),
      title: Text(
        title,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
      ),
      actions: [if (action != null) action!],
    ),
    body: body,
    bottomNavigationBar: footer == null
        ? null
        : ColoredBox(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: footer,
            ),
          ),
  );
}

class _AdminHome extends StatelessWidget {
  const _AdminHome({
    required this.api,
    required this.select,
    required this.open,
    required this.logout,
  });
  final MarketManagerService api;
  final ValueChanged<int> select;
  final _Open open;
  final VoidCallback logout;

  @override
  Widget build(BuildContext context) => _AdminPage(
    title: 'Trang chủ quản lý chợ',
    body: _Load<_Data>(
      load: () async => _map(await api.request('market')),
      builder: (context, market, refresh) {
        final stalls = _number(market, 'stall_count');
        return _list([
          Container(
            padding: const EdgeInsets.all(12),
            color: _deepGreen,
            child: Row(
              children: [
                const Icon(
                  Icons.account_circle_outlined,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_text(market, 'manager_name')} · ${_text(market, 'ten_cho')}',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Panel(
                  child: _homeMetric(
                    Icons.groups_outlined,
                    _number(market, 'open_count'),
                    'Gian hàng đang mở',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Panel(
                  child: _homeMetric(
                    Icons.shopping_bag_outlined,
                    _number(market, 'order_count'),
                    'Đơn hàng hôm nay',
                  ),
                ),
              ),
            ],
          ),
          _Panel(
            color: _deepGreen,
            child: Row(
              children: [
                const _Bubble(Icons.paid_outlined, light: true),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Tổng thu thuế tháng',
                        style: TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      Text(
                        _money(_number(market, 'tax_total')),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _Panel(
            child: Column(
              children: [
                const _PanelTitle(Icons.menu_book_outlined, 'Quản lý Sổ chợ'),
                _primary('Cập nhật Sổ chợ', () => select(2)),
              ],
            ),
          ),
          _Panel(
            child: Column(
              children: [
                const _PanelTitle(
                  Icons.storefront_outlined,
                  'Quản lý Tiểu thương',
                ),
                _tile(
                  child: Row(
                    children: [
                      Text(
                        '$stalls',
                        style: const TextStyle(
                          color: _deepGreen,
                          fontWeight: FontWeight.w800,
                          fontSize: 24,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text('Gian hàng', style: TextStyle(color: _muted)),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _primary(
                  'Thêm tiểu thương mới',
                  () => _openMerchantForm(open, api, refresh),
                ),
              ],
            ),
          ),
          _Panel(
            color: _deepGreen,
            child: Column(
              children: [
                const _PanelTitle(
                  Icons.payments_outlined,
                  'Thu thuế gian hàng',
                  light: true,
                ),
                _tile(
                  color: Colors.white24,
                  child: Center(
                    child: Text(
                      '${_number(market, 'pending_count')}/$stalls gian hàng chưa thu',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                _primary('Thu thuế ngay', () => select(3), light: true),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ListTile(
            onTap: () => select(1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            tileColor: Colors.white,
            title: const Text(
              'Xem danh sách tiểu thương',
              style: TextStyle(color: _deepGreen, fontSize: 13),
            ),
            trailing: const Icon(
              Icons.arrow_forward,
              color: _deepGreen,
              size: 18,
            ),
          ),
          const SizedBox(height: 8),
          _logoutButton(logout),
        ]);
      },
    ),
  );
}

Widget _homeMetric(IconData icon, int number, String label) => Row(
  children: [
    _Bubble(icon),
    const SizedBox(width: 8),
    Expanded(child: _metric('$number', label)),
  ],
);

Widget _metric(String value, String label, {Color color = _ink}) => Column(
  mainAxisSize: MainAxisSize.min,
  children: [
    Text(
      value,
      style: TextStyle(color: color, fontSize: 24, fontWeight: FontWeight.w800),
    ),
    const SizedBox(height: 3),
    Text(
      label,
      textAlign: TextAlign.center,
      style: const TextStyle(color: _muted, fontSize: 11),
    ),
  ],
);

class _Load<T> extends StatefulWidget {
  const _Load({super.key, required this.load, required this.builder});
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, VoidCallback refresh)
  builder;

  @override
  State<_Load<T>> createState() => _LoadState<T>();
}

class _LoadState<T> extends State<_Load<T>> {
  late Future<T> _future = widget.load();

  void refresh() {
    if (mounted) setState(() => _future = widget.load());
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: _future,
    builder: (context, snapshot) {
      if (snapshot.connectionState != ConnectionState.done &&
          !snapshot.hasData) {
        return const Center(child: CircularProgressIndicator());
      }
      if (snapshot.hasError) {
        final expired =
            snapshot.error is MarketManagerException &&
            (snapshot.error as MarketManagerException).statusCode == 401;
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(_error(snapshot.error!), textAlign: TextAlign.center),
                const SizedBox(height: 10),
                _primary(
                  expired ? 'Đăng nhập lại' : 'Thử lại',
                  expired
                      ? () async {
                          await logOut();
                          if (context.mounted) {
                            Navigator.of(
                              context,
                              rootNavigator: true,
                            ).pushNamedAndRemoveUntil(
                              RouteName.login,
                              (_) => false,
                            );
                          }
                        }
                      : refresh,
                ),
              ],
            ),
          ),
        );
      }
      return widget.builder(context, snapshot.data as T, refresh);
    },
  );
}

Widget _list(List<Widget> children) => ListView(
  padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
  children: children,
);

class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.color = Colors.white});
  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [
        BoxShadow(
          color: Color(0x12192E43),
          blurRadius: 9,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: child,
  );
}

class _Bubble extends StatelessWidget {
  const _Bubble(this.icon, {this.light = false});
  final IconData icon;
  final bool light;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: 20,
    backgroundColor: light ? Colors.white24 : _paleGreen,
    foregroundColor: light ? Colors.white : _deepGreen,
    child: Icon(icon, size: 20),
  );
}

class _PanelTitle extends StatelessWidget {
  const _PanelTitle(this.icon, this.title, {this.light = false});
  final IconData icon;
  final String title;
  final bool light;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(
      children: [
        _Bubble(icon, light: light),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: light ? Colors.white : _ink,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _heading(String text, {Widget? trailing}) => Padding(
  padding: const EdgeInsets.only(bottom: 9),
  child: Row(
    children: [
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            color: _ink,
            fontWeight: FontWeight.w800,
            fontSize: 15,
          ),
        ),
      ),
      if (trailing != null) trailing,
    ],
  ),
);

Widget _tile({required Widget child, Color color = _field}) => Container(
  width: double.infinity,
  padding: const EdgeInsets.all(11),
  decoration: BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(9),
  ),
  child: child,
);

Widget _primary(
  String text,
  VoidCallback? onPressed, {
  IconData? icon,
  bool light = false,
}) => SizedBox(
  width: double.infinity,
  child: FilledButton(
    onPressed: onPressed,
    style: light
        ? FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: _deepGreen,
          )
        : null,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 17), const SizedBox(width: 8)],
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  ),
);

Widget _logoutButton(VoidCallback logout) => TextButton.icon(
  onPressed: logout,
  style: TextButton.styleFrom(
    backgroundColor: _paleRed,
    foregroundColor: _red,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    minimumSize: const Size.fromHeight(44),
  ),
  icon: const Icon(Icons.logout, size: 17),
  label: const Text('Đăng xuất'),
);

Widget _badge(String text, {bool positive = true, bool amber = false}) =>
    Container(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
      decoration: BoxDecoration(
        color: amber
            ? const Color(0xFFFFF0C2)
            : positive
            ? _paleGreen
            : _paleRed,
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: amber
              ? const Color(0xFF875209)
              : positive
              ? _deepGreen
              : _red,
          fontSize: 11,
        ),
      ),
    );

Widget _search(String hint, ValueChanged<String> onChanged) => TextField(
  onChanged: onChanged,
  decoration: InputDecoration(
    hintText: hint,
    prefixIcon: const Icon(Icons.search, color: _muted, size: 19),
  ),
);

Widget _input(
  String label,
  TextEditingController controller, {
  String? hint,
  IconData? icon,
  bool required = false,
  int lines = 1,
  TextInputType? keyboard,
  bool obscure = false,
  VoidCallback? toggle,
  ValueChanged<String>? onChanged,
}) => _label(
  label,
  TextFormField(
    controller: controller,
    onChanged: onChanged,
    maxLines: lines,
    keyboardType: keyboard,
    obscureText: obscure,
    validator: required
        ? (value) => value == null || value.trim().isEmpty
              ? 'Vui lòng nhập $label'
              : null
        : null,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, size: 18, color: _deepGreen),
      suffixIcon: toggle == null
          ? null
          : IconButton(
              onPressed: toggle,
              tooltip: obscure ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
              icon: Icon(
                obscure
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
                size: 18,
              ),
            ),
    ),
  ),
);

Widget _label(String title, Widget field) => Padding(
  padding: const EdgeInsets.only(bottom: 13),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(color: _ink, fontSize: 12)),
      const SizedBox(height: 6),
      field,
    ],
  ),
);

Widget _dropdown(
  String? current,
  Map<String, String> options,
  ValueChanged<String?> changed, {
  String? hint,
}) => DropdownButtonFormField<String>(
  key: ValueKey(current),
  initialValue: options.containsKey(current) ? current : null,
  isExpanded: true,
  hint: hint == null ? null : Text(hint, overflow: TextOverflow.ellipsis),
  icon: const Icon(Icons.keyboard_arrow_down, color: _muted, size: 20),
  items: options.entries
      .map(
        (entry) => DropdownMenuItem(
          value: entry.key,
          child: Text(
            entry.value,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13),
          ),
        ),
      )
      .toList(),
  onChanged: options.isEmpty ? null : changed,
);

Widget _pair(String label, String value, {bool emphasize = false}) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 7),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: Text(label, style: const TextStyle(color: _muted, fontSize: 12)),
      ),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          value.isEmpty ? '—' : value,
          textAlign: TextAlign.end,
          style: TextStyle(
            color: emphasize ? _deepGreen : _ink,
            fontSize: 13,
            fontWeight: emphasize ? FontWeight.w800 : FontWeight.w500,
          ),
        ),
      ),
    ],
  ),
);

void _message(BuildContext context, String message) => ScaffoldMessenger.of(
  context,
).showSnackBar(SnackBar(content: Text(message)));

class _Action extends StatefulWidget {
  const _Action(this.label, this.run, {this.icon});
  final String label;
  final Future<void> Function() run;
  final IconData? icon;

  @override
  State<_Action> createState() => _ActionState();
}

class _ActionState extends State<_Action> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) => _primary(
    _busy ? 'Đang xử lý…' : widget.label,
    _busy
        ? null
        : () async {
            setState(() => _busy = true);
            try {
              await widget.run();
            } catch (error) {
              if (context.mounted) _message(context, _error(error));
            } finally {
              if (mounted) setState(() => _busy = false);
            }
          },
    icon: widget.icon,
  );
}
