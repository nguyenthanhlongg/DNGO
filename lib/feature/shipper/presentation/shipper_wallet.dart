part of 'shipper_workspace.dart';

class _Wallet extends StatelessWidget {
  const _Wallet({
    required this.data,
    required this.open,
    required this.request,
    required this.refresh,
    required this.back,
  });
  final _Data data;
  final _OpenPage open;
  final _Request request;
  final Future<void> Function() refresh;
  final VoidCallback back;

  @override
  Widget build(BuildContext context) {
    final jobs = _rows(
      data['assigned'],
    ).where((job) => job['state'] == 'delivered').toList();
    final unpaid = jobs
        .where((job) => _int(job, 'cash') > 0 && job['settled'] != true)
        .toList();
    final settlements = _rows(data['settlements']);
    final income = jobs.fold(0, (sum, job) => sum + _int(job, 'fee'));
    final held = unpaid.fold(0, (sum, item) => sum + _int(item, 'cash'));
    return _Page(
      'Ví Shipper',
      action: IconButton(
        onPressed: refresh,
        icon: const Icon(Icons.refresh),
        tooltip: 'Làm mới',
      ),
      body: _list([
        _Card(
          color: _mint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _line(
                Icons.account_balance_wallet_outlined,
                'Thu nhập giao hàng demo',
                color: _green,
              ),
              Text(
                _cash(income),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: _textColor,
                ),
              ),
              const SizedBox(height: 8),
              _moneyRow('COD đang giữ', held),
            ],
          ),
        ),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading('Đối soát Thu hộ & Thanh toán'),
              _pill('${unpaid.length} đơn chờ nộp', color: _amber),
              const SizedBox(height: 8),
              for (final order in unpaid.take(3))
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _box(
                    _moneyRow('#${_str(order, 'id')}', _int(order, 'cash')),
                  ),
                ),
              _button(
                'Thanh toán COD',
                unpaid.isEmpty
                    ? null
                    : () => open(
                        _Settlement(
                          jobs: unpaid,
                          request: request,
                          refresh: refresh,
                          back: back,
                        ),
                      ),
                icon: Icons.payments_outlined,
              ),
            ],
          ),
        ),
        _tile(
          Icons.bar_chart_outlined,
          'Thống kê doanh thu',
          () => open(_Revenue(jobs: jobs, back: back)),
        ),
        _tile(
          Icons.account_balance_outlined,
          'Thông tin ngân hàng',
          () => open(
            _BankForm(
              profile: _map(data['profile']),
              request: request,
              refresh: refresh,
              back: back,
            ),
          ),
        ),
        _heading('Lịch sử giao dịch'),
        if (settlements.isEmpty && jobs.isEmpty)
          const _Card(
            child: Text(
              'Chưa có giao dịch. Thu nhập và COD sẽ xuất hiện sau khi giao đơn.',
            ),
          ),
        for (final payment in settlements)
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _moneyRow(
                  'Nộp COD · ${_str(payment, 'method')}',
                  _int(payment, 'amount'),
                ),
                _line(
                  Icons.schedule,
                  _date(_str(payment, 'time'), 'HH:mm · dd/MM/yyyy'),
                ),
              ],
            ),
          ),
        for (final order in jobs)
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _moneyRow('Phí giao #${_str(order, 'id')}', _int(order, 'fee')),
                _line(
                  Icons.schedule,
                  _date(_str(order, 'delivered_at'), 'HH:mm · dd/MM/yyyy'),
                ),
              ],
            ),
          ),
        _box(
          const Text(
            'Các khoản thu nhập và nộp COD dùng dữ liệu mô phỏng.',
            style: TextStyle(color: _muted, fontSize: 12),
          ),
        ),
      ]),
    );
  }
}

class _Settlement extends StatefulWidget {
  const _Settlement({
    required this.jobs,
    required this.request,
    required this.refresh,
    required this.back,
  });
  final List<_Data> jobs;
  final _Request request;
  final Future<void> Function() refresh;
  final VoidCallback back;

  @override
  State<_Settlement> createState() => _SettlementState();
}

class _SettlementState extends State<_Settlement> {
  late final Set<String> _selected = widget.jobs
      .map((job) => _str(job, 'id'))
      .toSet();
  String _method = 'Tiền mặt';

  Future<void> _save() async {
    final result = await widget.request(
      'settlements',
      method: 'POST',
      body: {'orders': _selected.toList(), 'method': _method},
    );
    await widget.refresh();
    if (!mounted) return;
    _toast(
      context,
      'Đã ghi nhận nộp COD ${_cash(_int(result, 'amount'))} trên server demo.',
    );
    widget.back();
  }

  @override
  Widget build(BuildContext context) {
    final amount = widget.jobs
        .where((job) => _selected.contains(job['id']))
        .fold(0, (sum, job) => sum + _int(job, 'cash'));
    return _Page(
      'Thanh toán COD',
      back: widget.back,
      white: true,
      body: _list([
        _Card(
          color: _mint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading('Tổng cần thanh toán'),
              Text(
                _cash(amount),
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${_selected.length} đơn đã chọn',
                style: const TextStyle(color: _muted),
              ),
            ],
          ),
        ),
        Row(
          children: [
            const Expanded(
              child: Text(
                'Danh sách đơn hàng',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            TextButton(
              onPressed: () => setState(() {
                if (_selected.length == widget.jobs.length) {
                  _selected.clear();
                } else {
                  _selected.addAll(widget.jobs.map((job) => _str(job, 'id')));
                }
              }),
              child: Text(
                _selected.length == widget.jobs.length
                    ? 'Bỏ chọn tất cả'
                    : 'Chọn tất cả',
              ),
            ),
          ],
        ),
        for (final job in widget.jobs)
          _Card(
            child: CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                '#${_str(job, 'id')}',
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                _cash(_int(job, 'cash')),
                style: const TextStyle(color: _green),
              ),
              value: _selected.contains(job['id']),
              onChanged: (value) => setState(() {
                final id = _str(job, 'id');
                if (value == true) {
                  _selected.add(id);
                } else {
                  _selected.remove(id);
                }
              }),
            ),
          ),
        _heading('Phương thức nộp tiền'),
        _Card(
          child: DropdownButtonFormField<String>(
            initialValue: _method,
            isExpanded: true,
            items: ['Tiền mặt', 'Chuyển khoản mô phỏng', 'Ví mô phỏng']
                .map(
                  (value) => DropdownMenuItem(value: value, child: Text(value)),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _method = value);
            },
          ),
        ),
      ]),
      footer: _Action(
        'Xác nhận nộp COD',
        _save,
        enabled: _selected.isNotEmpty,
        icon: Icons.check_circle_outline,
      ),
    );
  }
}

class _Revenue extends StatefulWidget {
  const _Revenue({required this.jobs, required this.back});
  final List<_Data> jobs;
  final VoidCallback back;

  @override
  State<_Revenue> createState() => _RevenueState();
}

class _RevenueState extends State<_Revenue> {
  int _period = 7;

  @override
  Widget build(BuildContext context) {
    final delivered = widget.jobs.where(
      (item) => _within(_str(item, 'delivered_at'), _period),
    );
    final totals = <String, int>{};
    final counts = <String, int>{};
    for (final order in delivered) {
      final day = _date(_str(order, 'delivered_at'), 'dd/MM');
      totals.update(
        day,
        (sum) => sum + _int(order, 'fee'),
        ifAbsent: () => _int(order, 'fee'),
      );
      counts.update(day, (count) => count + 1, ifAbsent: () => 1);
    }
    final now = DateTime.now().toUtc().add(const Duration(hours: 7));
    final days = List.generate(
      _period,
      (index) => DateFormat(
        'dd/MM',
      ).format(now.subtract(Duration(days: _period - 1 - index))),
    );
    final max = totals.values.fold(
      1,
      (highest, value) => highest > value ? highest : value,
    );
    return _Page(
      'Thống kê doanh thu',
      back: widget.back,
      body: _list([
        _Card(
          child: DropdownButtonFormField<int>(
            initialValue: _period,
            items: const [
              DropdownMenuItem(value: 7, child: Text('7 ngày gần nhất')),
              DropdownMenuItem(value: 30, child: Text('30 ngày gần nhất')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _period = value);
            },
          ),
        ),
        _Card(
          color: _mint,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading('Tổng doanh thu'),
              Text(
                _cash(totals.values.fold(0, (sum, value) => sum + value)),
                style: const TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w800,
                ),
              ),
              _line(
                Icons.inventory_2_outlined,
                '${delivered.length} đơn đã giao',
              ),
            ],
          ),
        ),
        _heading('Biểu đồ doanh thu'),
        _Card(
          child: SizedBox(
            height: 130,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final day in days)
                  Expanded(
                    child: Tooltip(
                      message: '$day · ${_cash(totals[day] ?? 0)}',
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: _period == 7 ? 3 : 1,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: 3 + (totals[day] ?? 0) / max * 95,
                              decoration: BoxDecoration(
                                color: totals.containsKey(day)
                                    ? _green
                                    : const Color(0xFFB8DBA8),
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ),
                            if (_period == 7) ...[
                              const SizedBox(height: 5),
                              Text(
                                day,
                                style: const TextStyle(
                                  fontSize: 9,
                                  color: _muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
        _heading('Chi tiết theo ngày'),
        if (totals.isEmpty)
          const _Card(child: Text('Chưa có doanh thu trong khoảng này.')),
        for (final day in days.reversed.where(totals.containsKey))
          _Card(child: _moneyRow('$day · ${counts[day]} đơn', totals[day]!)),
      ]),
    );
  }
}

class _Account extends StatelessWidget {
  const _Account({
    required this.profile,
    required this.market,
    required this.open,
    required this.back,
    required this.request,
    required this.api,
    required this.refresh,
    required this.logout,
    required this.wallet,
  });
  final _Data profile;
  final _Data market;
  final _OpenPage open;
  final VoidCallback back;
  final _Request request;
  final ShipperApi api;
  final Future<void> Function() refresh, logout;
  final VoidCallback wallet;

  @override
  Widget build(BuildContext context) => _Page(
    'Tài khoản',
    action: IconButton(
      tooltip: 'Chỉnh sửa hồ sơ',
      onPressed: () => _edit(),
      icon: const Icon(Icons.edit_outlined),
    ),
    body: _list([
      _Card(
        color: _mint,
        child: Row(
          children: [
            const CircleAvatar(
              radius: 25,
              backgroundColor: Colors.white,
              child: Icon(Icons.person_outline, size: 28, color: _green),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _heading(_str(profile, 'ten_nguoi_dung')),
                  Text(
                    _str(market, 'ten_cho').isEmpty
                        ? 'Chưa chọn chợ'
                        : _str(market, 'ten_cho'),
                    style: const TextStyle(color: _muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      _Card(
        child: SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'Sẵn sàng nhận đơn',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            profile['ready'] == true ? 'Đang hoạt động' : 'Tạm ngừng nhận đơn',
          ),
          value: profile['ready'] == true,
          onChanged: (value) async {
            try {
              await request('profile', method: 'PUT', body: {'ready': value});
              await refresh();
            } catch (error) {
              if (context.mounted) _toast(context, _error(error));
            }
          },
        ),
      ),
      _heading('Quản lý Tài khoản'),
      _tile(Icons.contacts_outlined, 'Thông tin cá nhân', _edit),
      _tile(
        Icons.account_balance_wallet_outlined,
        'Ví và lịch sử thanh toán',
        wallet,
      ),
      _tile(
        Icons.account_balance_outlined,
        'Thông tin thanh toán',
        () => open(
          _BankForm(
            profile: profile,
            request: request,
            refresh: refresh,
            back: back,
          ),
        ),
      ),
      _tile(
        Icons.lock_outline,
        'Thay đổi mật khẩu',
        () => open(_PasswordPage(request: request, back: back)),
      ),
      _tile(
        Icons.history,
        'Lịch sử đăng nhập',
        () => open(_ShipperSessions(api: api, back: back)),
      ),
      const SizedBox(height: 5),
      _button(
        'Đăng xuất',
        logout,
        icon: Icons.logout,
        outline: true,
        danger: true,
      ),
    ]),
  );

  void _edit() => open(
    _ProfilePage(
      profile: profile,
      request: request,
      refresh: refresh,
      back: back,
    ),
  );
}

Widget _field(
  String title,
  TextEditingController controller, {
  IconData? icon,
  TextInputType? keyboard,
  bool hide = false,
}) => Padding(
  padding: const EdgeInsets.only(bottom: 13),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: const TextStyle(color: _muted, fontSize: 12)),
      const SizedBox(height: 5),
      TextFormField(
        controller: controller,
        keyboardType: keyboard,
        obscureText: hide,
        decoration: InputDecoration(
          prefixIcon: icon == null ? null : Icon(icon, color: _green, size: 18),
        ),
      ),
    ],
  ),
);

class _ProfilePage extends StatefulWidget {
  const _ProfilePage({
    required this.profile,
    required this.request,
    required this.refresh,
    required this.back,
  });
  final _Data profile;
  final _Request request;
  final Future<void> Function() refresh;
  final VoidCallback back;

  @override
  State<_ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<_ProfilePage> {
  late final _name = TextEditingController(
    text: _str(widget.profile, 'ten_nguoi_dung'),
  );
  late final _email = TextEditingController(
    text: _str(widget.profile, 'email'),
  );
  late final _phone = TextEditingController(
    text: _str(widget.profile, 'phone'),
  );
  late final _address = TextEditingController(
    text: _str(widget.profile, 'address'),
  );

  @override
  void dispose() {
    for (final controller in [_name, _email, _phone, _address]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Page(
    'Quản lý thông tin',
    back: widget.back,
    body: _list([
      const Padding(
        padding: EdgeInsets.all(20),
        child: CircleAvatar(
          radius: 40,
          backgroundColor: Colors.white,
          child: Icon(Icons.account_circle_outlined, size: 42, color: _green),
        ),
      ),
      _heading('Thông tin cá nhân'),
      _Card(
        child: Column(
          children: [
            _field('Họ và tên', _name, icon: Icons.person_outline),
            _field(
              'Email',
              _email,
              icon: Icons.email_outlined,
              keyboard: TextInputType.emailAddress,
            ),
            _field(
              'Số điện thoại',
              _phone,
              icon: Icons.phone_outlined,
              keyboard: TextInputType.phone,
            ),
            _field('Địa chỉ', _address, icon: Icons.place_outlined),
          ],
        ),
      ),
    ]),
    footer: _Action('Cập nhật thông tin', () async {
      await widget.request(
        'profile',
        method: 'PUT',
        body: {
          'name': _name.text,
          'email': _email.text,
          'phone': _phone.text,
          'address': _address.text,
        },
      );
      await widget.refresh();
      if (!context.mounted) return;
      _toast(context, 'Đã cập nhật thông tin cá nhân.');
      widget.back();
    }, icon: Icons.check_circle_outline),
  );
}

class _BankForm extends StatefulWidget {
  const _BankForm({
    required this.profile,
    required this.request,
    required this.refresh,
    required this.back,
  });
  final _Data profile;
  final _Request request;
  final Future<void> Function() refresh;
  final VoidCallback back;

  @override
  State<_BankForm> createState() => _BankFormState();
}

class _BankFormState extends State<_BankForm> {
  late final _bank = TextEditingController(text: _str(widget.profile, 'bank'));
  late final _branch = TextEditingController(
    text: _str(widget.profile, 'bank_branch'),
  );
  late final _holder = TextEditingController(
    text: _str(widget.profile, 'bank_holder'),
  );
  late final _last4 = TextEditingController(
    text: _str(widget.profile, 'bank_last4'),
  );

  @override
  void dispose() {
    for (final controller in [_bank, _branch, _holder, _last4]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Page(
    'Thông tin Thanh toán',
    back: widget.back,
    body: _list([
      _Card(
        color: _mint,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading('Tài khoản hiện tại'),
            if (_str(widget.profile, 'bank').isEmpty)
              const Text('Chưa lưu tài khoản demo.')
            else ...[
              Text(
                _str(widget.profile, 'bank'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
              Text('•••• ${_str(widget.profile, 'bank_last4')}'),
              Text(_str(widget.profile, 'bank_holder')),
            ],
          ],
        ),
      ),
      _Card(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading('Chỉnh sửa thông tin'),
            _field(
              'Tên ngân hàng',
              _bank,
              icon: Icons.account_balance_outlined,
            ),
            _field('Chi nhánh', _branch),
            _field(
              'Bốn số cuối tài khoản',
              _last4,
              keyboard: TextInputType.number,
            ),
            _field('Tên chủ tài khoản', _holder, icon: Icons.person_outline),
          ],
        ),
      ),
      _box(
        color: _amber,
        _line(
          Icons.security_outlined,
          'Bản demo chỉ lưu bốn số cuối để hiển thị.',
        ),
      ),
    ]),
    footer: _Action('Lưu thay đổi', () async {
      await widget.request(
        'bank',
        method: 'PUT',
        body: {
          'bank': _bank.text,
          'branch': _branch.text,
          'holder': _holder.text,
          'last4': _last4.text,
        },
      );
      await widget.refresh();
      if (!context.mounted) return;
      _toast(context, 'Đã lưu thông tin thanh toán demo.');
      widget.back();
    }, icon: Icons.save_outlined),
  );
}

class _PasswordPage extends StatefulWidget {
  const _PasswordPage({required this.request, required this.back});
  final _Request request;
  final VoidCallback back;

  @override
  State<_PasswordPage> createState() => _PasswordPageState();
}

class _PasswordPageState extends State<_PasswordPage> {
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _repeat = TextEditingController();

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Page(
    'Thay đổi mật khẩu',
    back: widget.back,
    body: _list([
      _Card(
        child: Column(
          children: [
            _field(
              'Mật khẩu hiện tại',
              _current,
              hide: true,
              icon: Icons.lock_outline,
            ),
            _field('Mật khẩu mới', _new, hide: true, icon: Icons.lock_outline),
            _field(
              'Xác nhận mật khẩu mới',
              _repeat,
              hide: true,
              icon: Icons.lock_outline,
            ),
          ],
        ),
      ),
      _box(
        color: _amber,
        _line(
          Icons.info_outline,
          'Dùng ít nhất 8 ký tự, gồm chữ hoa, chữ thường, số và ký tự đặc biệt.',
        ),
      ),
    ]),
    footer: _Action('Đổi mật khẩu', () async {
      if (_repeat.text != _new.text) {
        _toast(context, 'Hai lần nhập mật khẩu mới chưa khớp.');
        return;
      }
      await widget.request(
        'password',
        method: 'PUT',
        body: {'current_password': _current.text, 'new_password': _new.text},
      );
      if (!context.mounted) return;
      _toast(context, 'Đã đổi mật khẩu.');
      widget.back();
    }),
  );
}

class _ShipperSessions extends StatefulWidget {
  const _ShipperSessions({required this.api, required this.back});
  final ShipperApi api;
  final VoidCallback back;

  @override
  State<_ShipperSessions> createState() => _ShipperSessionsState();
}

class _ShipperSessionsState extends State<_ShipperSessions> {
  late final _sessions = widget.api.request('sessions');

  @override
  Widget build(BuildContext context) => _Page(
    'Lịch sử đăng nhập',
    back: widget.back,
    body: FutureBuilder<Object?>(
      future: _sessions,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return _list([_Card(child: Text(_error(snapshot.error!)))]);
        }
        final sessions = _rows(snapshot.data);
        return _list([
          _heading('Phiên đăng nhập'),
          for (final session in sessions)
            _Card(
              child: Row(
                children: [
                  _bubble(Icons.devices_outlined),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _browser(_str(session, 'device')),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          _date(_str(session, 'time'), 'HH:mm · dd/MM/yyyy'),
                          style: const TextStyle(color: _muted, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  _pill(
                    session['current'] == true
                        ? 'Hiện tại'
                        : session['active'] == true
                        ? 'Đang hoạt động'
                        : 'Đã thoát',
                  ),
                ],
              ),
            ),
        ]);
      },
    ),
  );

  String _browser(String agent) {
    if (agent.contains('Edg/')) return 'Microsoft Edge';
    if (agent.contains('Chrome/')) return 'Chrome';
    if (agent.contains('Firefox/')) return 'Firefox';
    if (agent.contains('Safari/')) return 'Safari';
    return 'Thiết bị đăng nhập';
  }
}
