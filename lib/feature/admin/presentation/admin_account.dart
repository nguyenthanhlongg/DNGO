part of 'admin_workspace.dart';

class _AdminAccount extends StatelessWidget {
  const _AdminAccount({
    required this.api,
    required this.open,
    required this.logout,
  });
  final MarketManagerService api;
  final _Open open;
  final VoidCallback logout;

  @override
  Widget build(BuildContext context) => _AdminPage(
    title: 'Quản Lý Thông Tin',
    body: _Load<List<_Data>>(
      load: () async => (await Future.wait([
        api.request('profile'),
        api.request('market'),
      ])).map(_map).toList(),
      builder: (_, data, refresh) => _ProfileForm(
        api: api,
        open: open,
        logout: logout,
        profile: data.first,
        market: data.last,
      ),
    ),
  );
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({
    required this.api,
    required this.open,
    required this.logout,
    required this.profile,
    required this.market,
  });
  final MarketManagerService api;
  final _Open open;
  final VoidCallback logout;
  final _Data profile;
  final _Data market;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  late final _name = TextEditingController(
    text: _text(widget.profile, 'ten_nguoi_dung'),
  );
  late final _phone = TextEditingController(text: _text(widget.profile, 'sdt'));
  late final _email = TextEditingController(
    text: _text(widget.profile, 'email'),
  );
  late String _savedName = _text(widget.profile, 'ten_nguoi_dung');
  final _form = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    super.dispose();
  }

  void _password() =>
      widget.open('Thay Đổi Mật Khẩu', (_) => _PasswordForm(api: widget.api));

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final profile = _map(
      await widget.api.request(
        'profile',
        method: 'PUT',
        body: {'name': _name.text, 'phone': _phone.text, 'email': _email.text},
      ),
    );
    if (!mounted) return;
    setState(() => _savedName = _text(profile, 'ten_nguoi_dung'));
    _message(context, 'Đã cập nhật thông tin.');
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: Form(
          key: _form,
          child: _list([
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 22),
              child: CircleAvatar(
                radius: 42,
                backgroundColor: _deepGreen,
                foregroundColor: Colors.white,
                child: Icon(Icons.account_circle_outlined, size: 45),
              ),
            ),
            _heading('Thông tin tài khoản'),
            _Panel(
              child: Column(
                children: [
                  _pair('Tên quản lý', _savedName),
                  _pair('Chợ', _text(widget.market, 'ten_cho')),
                ],
              ),
            ),
            _heading('Thông tin cá nhân'),
            _Panel(
              child: Column(
                children: [
                  _input('Tên đầy đủ', _name, required: true),
                  _input(
                    'Số điện thoại',
                    _phone,
                    keyboard: TextInputType.phone,
                    required: true,
                  ),
                  _input(
                    'Email',
                    _email,
                    keyboard: TextInputType.emailAddress,
                    required: true,
                  ),
                ],
              ),
            ),
            _heading('Thông tin công việc'),
            _Panel(
              child: Column(
                children: [
                  _pair(
                    'Mã nhân viên',
                    _text(widget.profile, 'employee_code'),
                    emphasize: true,
                  ),
                  _pair(
                    'Ngày gia nhập',
                    _date(_text(widget.profile, 'joined_at'), 'dd/MM/yyyy'),
                  ),
                  _pair('Quyền hạn', 'Quản lý chợ', emphasize: true),
                ],
              ),
            ),
            _heading('Cài đặt nhanh'),
            _Panel(
              child: Column(
                children: [
                  _shortcut(Icons.lock_outline, 'Thay đổi mật khẩu', _password),
                  const Divider(height: 10),
                  _shortcut(
                    Icons.history,
                    'Lịch sử đăng nhập',
                    () => widget.open(
                      'Lịch sử đăng nhập',
                      (_) => _SessionHistory(
                        api: widget.api,
                        changePassword: _password,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ]),
        ),
      ),
      _BottomAction(
        child: Column(
          children: [
            _Action('Cập nhật thông tin', _save),
            const SizedBox(height: 5),
            _logoutButton(widget.logout),
          ],
        ),
      ),
    ],
  );

  Widget _shortcut(IconData icon, String title, VoidCallback onTap) => ListTile(
    contentPadding: EdgeInsets.zero,
    leading: _Bubble(icon),
    title: Text(title, style: const TextStyle(fontSize: 13)),
    trailing: const Icon(Icons.chevron_right, size: 18, color: _muted),
    onTap: onTap,
  );
}

class _PasswordForm extends StatefulWidget {
  const _PasswordForm({required this.api});
  final MarketManagerService api;

  @override
  State<_PasswordForm> createState() => _PasswordFormState();
}

class _PasswordFormState extends State<_PasswordForm> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _confirmation = TextEditingController();
  final _form = GlobalKey<FormState>();
  final _visible = [false, false, false];
  List<bool> get _rules => [
    _new.text.length >= 8,
    RegExp(r'[A-Z]').hasMatch(_new.text) &&
        RegExp(r'[a-z]').hasMatch(_new.text),
    RegExp(r'\d').hasMatch(_new.text),
    RegExp(r'[^A-Za-z0-9\s]').hasMatch(_new.text),
  ];

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    if (_rules.contains(false)) {
      _message(context, 'Mật khẩu mới chưa đáp ứng yêu cầu.');
      return;
    }
    if (_new.text != _confirmation.text) {
      _message(context, 'Xác nhận mật khẩu không khớp.');
      return;
    }
    await widget.api.request(
      'password',
      method: 'PUT',
      body: {'current_password': _current.text, 'new_password': _new.text},
    );
    if (!mounted) return;
    _message(context, 'Đã đổi mật khẩu.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    const labels = [
      'Ít nhất 8 ký tự',
      'Có chữ hoa và chữ thường',
      'Có ít nhất 1 chữ số',
      r'Có ký tự đặc biệt (@, #, $, …)',
    ];
    final rules = _rules;
    return Column(
      children: [
        Expanded(
          child: Form(
            key: _form,
            child: _list([
              _Panel(
                child: Column(
                  children: [
                    _passwordField(0, 'Mật khẩu hiện tại *', _current),
                    _passwordField(1, 'Mật khẩu mới *', _new),
                    _passwordField(2, 'Xác nhận mật khẩu mới *', _confirmation),
                  ],
                ),
              ),
              _Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _heading('Yêu cầu mật khẩu'),
                    for (var index = 0; index < labels.length; index++)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Icon(
                              rules[index] ? Icons.check_circle : Icons.cancel,
                              color: rules[index] ? _deepGreen : _red,
                              size: 17,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                labels[index],
                                style: TextStyle(
                                  color: rules[index] ? _deepGreen : _red,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              _tile(
                color: const Color(0xFFFFF0C2),
                child: const Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFF875209),
                      size: 22,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Sử dụng mật khẩu mạnh và giữ kín mật khẩu tài khoản.',
                        style: TextStyle(
                          color: Color(0xFF704409),
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ),
        _BottomAction(child: _Action('Đổi Mật Khẩu', _save)),
      ],
    );
  }

  Widget _passwordField(
    int index,
    String label,
    TextEditingController controller,
  ) => _input(
    label,
    controller,
    icon: Icons.lock_outline,
    required: true,
    obscure: !_visible[index],
    onChanged: index == 1 ? (_) => setState(() {}) : null,
    toggle: () => setState(() => _visible[index] = !_visible[index]),
  );
}

class _SessionHistory extends StatelessWidget {
  const _SessionHistory({required this.api, required this.changePassword});
  final MarketManagerService api;
  final VoidCallback changePassword;

  String _client(String source) {
    if (source.contains('Edg/')) return 'Microsoft Edge';
    if (source.contains('Chrome/')) return 'Google Chrome';
    if (source.contains('Firefox/')) return 'Mozilla Firefox';
    if (source.contains('Safari/')) return 'Safari';
    return 'Trình duyệt';
  }

  String _device(String source) {
    for (final device in [
      'iPhone',
      'iPad',
      'Android',
      'Windows',
      'Macintosh',
      'Linux',
    ]) {
      if (source.contains(device)) {
        return device == 'Macintosh' ? 'Máy Mac' : device;
      }
    }
    return 'Thiết bị đăng nhập';
  }

  Future<void> _revoke(BuildContext context, VoidCallback refresh) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hủy tất cả phiên khác?'),
        content: const Text('Các thiết bị khác sẽ phải đăng nhập lại.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Giữ lại'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hủy các phiên khác'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    try {
      await api.request('sessions/others', method: 'DELETE');
      if (!context.mounted) return;
      _message(context, 'Đã hủy tất cả phiên khác.');
      refresh();
    } catch (error) {
      if (context.mounted) _message(context, _error(error));
    }
  }

  @override
  Widget build(BuildContext context) => _Load<List<_Data>>(
    load: () async => _rows(await api.request('sessions')),
    builder: (context, sessions, refresh) {
      final others = sessions.where((row) => row['current'] != true);
      return Column(
        children: [
          Expanded(
            child: _list([
              _Panel(
                child: Column(
                  children: [
                    _heading('Phiên Đăng nhập Hiện tại'),
                    for (final current in sessions.where(
                      (row) => row['current'] == true,
                    ))
                      _session(current),
                  ],
                ),
              ),
              _Panel(
                child: Column(
                  children: [
                    _heading('Hoạt động Gần đây'),
                    if (others.isEmpty)
                      const Text(
                        'Chưa có phiên đăng nhập khác.',
                        style: TextStyle(color: _muted),
                      ),
                    for (final other in others)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _session(other),
                      ),
                  ],
                ),
              ),
              _tile(
                color: _paleRed,
                child: const Text(
                  'Hủy các phiên khác sẽ đăng xuất tài khoản khỏi những thiết bị đó.',
                  style: TextStyle(color: _red, fontSize: 12),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: _red,
                  side: const BorderSide(color: _red),
                ),
                onPressed: others.any((row) => row['revoked'] != true)
                    ? () => _revoke(context, refresh)
                    : null,
                icon: const Icon(Icons.logout, size: 17),
                label: const Text('Hủy tất cả phiên khác'),
              ),
            ]),
          ),
          _BottomAction(child: _primary('Đổi Mật Khẩu', changePassword)),
        ],
      );
    },
  );

  Widget _session(_Data row) {
    final current = row['current'] == true;
    final revoked = row['revoked'] == true;
    final source = _text(row, 'device');
    return _tile(
      color: current ? _paleGreen : _field,
      child: Row(
        children: [
          Icon(
            Icons.devices_outlined,
            color: revoked ? _red : _deepGreen,
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _device(source),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  _client(source),
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
                Text(
                  _date(_text(row, 'time'), 'dd/MM/yyyy HH:mm'),
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
          _badge(
            current
                ? 'Hiện tại'
                : revoked
                ? 'Đã hủy'
                : 'Đang hoạt động',
            positive: !revoked,
          ),
        ],
      ),
    );
  }
}
