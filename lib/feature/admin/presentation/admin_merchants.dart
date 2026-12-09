part of 'admin_workspace.dart';

class _AdminMerchants extends StatefulWidget {
  const _AdminMerchants({required this.api, required this.open});
  final MarketManagerService api;
  final _Open open;

  @override
  State<_AdminMerchants> createState() => _AdminMerchantsState();
}

class _AdminMerchantsState extends State<_AdminMerchants> {
  String _query = '';
  String _status = '';

  Future<List<_Data>> _load() async {
    final sellers = await widget.api.getSellers(limit: 100);
    if (!sellers.success) throw StateError('Missing seller data');
    final list = [...sellers.sellers];
    for (var page = 2; page <= sellers.pagination.totalPages; page++) {
      final next = await widget.api.getSellers(page: page, limit: 100);
      if (!next.success) throw StateError('Missing seller page');
      list.addAll(next.sellers);
    }
    final market = _map(await widget.api.request('map'));
    final stalls = {
      for (final stall in _rows(market['stores']))
        _text(stall, 'ma_gian_hang'): stall,
    };
    return list.map((seller) {
      final stallId = seller.gianHang.firstOrNull?.maGianHang;
      return <String, dynamic>{
        'name': seller.tenNguoiDung,
        'phone': seller.sdt,
        'address': seller.diaChi,
        'active': seller.isActive,
        'stall': stalls[stallId],
      };
    }).toList();
  }

  @override
  Widget build(BuildContext context) => _Load<List<_Data>>(
    load: _load,
    builder: (context, sellers, refresh) {
      final matches = sellers.where((seller) {
        final stall = _map(seller['stall']);
        return (_status.isEmpty ||
                (seller['active'] == true) == (_status == 'open')) &&
            _matches(
              '${_text(seller, 'name')} ${_text(stall, 'stall_code')} ${_text(stall, 'ten_gian_hang')}',
              _query,
            );
      }).toList();
      return _AdminPage(
        title: 'Quản lý Tiểu thương',
        body: Column(
          children: [
            ColoredBox(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    _search(
                      'Tìm theo tên, số gian hàng…',
                      (value) => setState(() => _query = value),
                    ),
                    const SizedBox(height: 8),
                    _dropdown(_status, const {
                      '': 'Tất cả',
                      'open': 'Hoạt động',
                      'closed': 'Tạm nghỉ',
                    }, (value) => setState(() => _status = value ?? '')),
                  ],
                ),
              ),
            ),
            Expanded(
              child: _list([
                if (matches.isEmpty)
                  const _Panel(
                    child: Text('Không tìm thấy tiểu thương phù hợp.'),
                  ),
                for (final seller in matches) _sellerCard(seller),
              ]),
            ),
          ],
        ),
        footer: _primary(
          'Thêm Tiểu thương Mới',
          () => _openMerchantForm(widget.open, widget.api, refresh),
          icon: Icons.add,
        ),
      );
    },
  );

  Widget _sellerCard(_Data seller) {
    final stall = _map(seller['stall']);
    final active = seller['active'] == true;
    final name = _text(seller, 'name');
    return _Panel(
      child: InkWell(
        onTap: () => widget.open(
          'Thông tin tiểu thương',
          (_) => _list([
            _Panel(
              child: Column(
                children: [
                  _PanelTitle(Icons.account_circle_outlined, name),
                  _pair('Số điện thoại', _text(seller, 'phone')),
                  _pair('Địa chỉ', _text(seller, 'address')),
                  _pair('Gian hàng', _text(stall, 'stall_code')),
                  _pair('Loại hàng', _text(stall, 'category')),
                  _pair(
                    'Thuế mặc định',
                    _money(_number(stall, 'monthly_tax')),
                    emphasize: true,
                  ),
                  _pair('Ghi chú', _text(stall, 'note')),
                ],
              ),
            ),
          ]),
        ),
        child: Row(
          children: [
            const _Bubble(Icons.account_circle_outlined),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: _ink,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Gian hàng: ${_text(stall, 'stall_code')}',
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            _badge(active ? 'Hoạt động' : 'Tạm nghỉ', positive: active),
            const Icon(Icons.chevron_right, color: _muted, size: 19),
          ],
        ),
      ),
    );
  }
}

void _openMerchantForm(
  _Open open,
  MarketManagerService api,
  VoidCallback refresh,
) {
  open(
    'Thêm Tiểu thương Mới',
    (_) => _MerchantForm(api: api, refresh: refresh),
  );
}

class _MerchantForm extends StatefulWidget {
  const _MerchantForm({required this.api, required this.refresh});
  final MarketManagerService api;
  final VoidCallback refresh;

  @override
  State<_MerchantForm> createState() => _MerchantFormState();
}

class _MerchantFormState extends State<_MerchantForm> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _code = TextEditingController();
  final _tax = TextEditingController(text: '500000');
  final _note = TextEditingController();
  String? _category;

  @override
  void dispose() {
    for (final controller in [_name, _address, _phone, _code, _tax, _note]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final amount = int.tryParse(_tax.text.replaceAll(RegExp(r'[. ,]'), ''));
    if (_category == null || amount == null || amount <= 0) {
      _message(context, 'Vui lòng chọn loại hàng và nhập số tiền thuế hợp lệ.');
      return;
    }
    await widget.api.request(
      'sellers',
      method: 'POST',
      body: {
        'ten_nguoi_dung': _name.text,
        'dia_chi': _address.text,
        'sdt': _phone.text,
        'stall_code': _code.text,
        'category': _category,
        'monthly_tax': amount,
        'note': _note.text,
      },
    );
    if (!mounted) return;
    _message(context, 'Đã thêm tiểu thương.');
    widget.refresh();
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => _Load<_Data>(
    load: () async => _map(await widget.api.request('market')),
    builder: (context, market, _) => Column(
      children: [
        Expanded(
          child: Form(
            key: _form,
            child: _list([
              _Panel(
                child: Column(
                  children: [
                    _input(
                      'Tên tiểu thương *',
                      _name,
                      hint: 'Nhập tên đầy đủ',
                      icon: Icons.person_outline,
                      required: true,
                    ),
                    _input(
                      'Địa chỉ *',
                      _address,
                      hint: 'Nhập địa chỉ',
                      icon: Icons.place_outlined,
                      required: true,
                    ),
                    _input(
                      'Số điện thoại *',
                      _phone,
                      hint: 'Nhập số điện thoại',
                      icon: Icons.call_outlined,
                      keyboard: TextInputType.phone,
                      required: true,
                    ),
                    _input(
                      'Số gian hàng *',
                      _code,
                      hint: 'Ví dụ A-01',
                      icon: Icons.storefront_outlined,
                      required: true,
                    ),
                    _label(
                      'Loại hàng hóa *',
                      _dropdown(
                        _category,
                        {
                          for (final item
                              in (market['categories'] as List? ?? [])
                                  .whereType<String>())
                            item: item,
                        },
                        (value) => setState(() => _category = value),
                        hint: 'Chọn loại hàng hóa',
                      ),
                    ),
                    _input(
                      'Tiền thuế mặc định mỗi tháng (VNĐ) *',
                      _tax,
                      icon: Icons.paid_outlined,
                      keyboard: TextInputType.number,
                      required: true,
                    ),
                    _input(
                      'Ghi chú',
                      _note,
                      hint: 'Nhập ghi chú bổ sung',
                      lines: 3,
                    ),
                  ],
                ),
              ),
            ]),
          ),
        ),
        _BottomAction(child: _Action('Lưu & Thêm', _save, icon: Icons.check)),
      ],
    ),
  );
}

class _BottomAction extends StatelessWidget {
  const _BottomAction({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
      child: child,
    ),
  );
}

class _AdminLedger extends StatefulWidget {
  const _AdminLedger({required this.api});
  final MarketManagerService api;

  @override
  State<_AdminLedger> createState() => _AdminLedgerState();
}

class _AdminLedgerState extends State<_AdminLedger> {
  final _note = TextEditingController();
  String _query = '';
  String _category = '';
  String? _selected;
  String? _status;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _select(_Data stall) => setState(() {
    _selected = _text(stall, 'ma_gian_hang');
    _status = _text(stall, 'tinh_trang');
  });

  bool _isOpen(_Data stall) => stall['tinh_trang'] == 'dang_mo_cua';

  @override
  Widget build(BuildContext context) => _AdminPage(
    title: 'Cập nhật Sổ chợ',
    body: _Load<_Data>(
      load: () async => _map(await widget.api.request('map')),
      builder: (context, data, refresh) {
        final stalls = _rows(data['stores']);
        final openCount = stalls.where(_isOpen).length;
        final options = {
          for (final stall in stalls)
            _text(stall, 'ma_gian_hang'):
                '${_text(stall, 'stall_code')} · ${_text(stall, 'owner')}',
        };
        final filtered = stalls
            .where(
              (stall) =>
                  (_category.isEmpty || stall['category'] == _category) &&
                  _matches(
                    '${_text(stall, 'stall_code')} ${_text(stall, 'owner')} ${_text(stall, 'ten_gian_hang')}',
                    _query,
                  ),
            )
            .toList();
        final dates = _rows(data['journal']);
        final today = _date(
          DateTime.now().toUtc().toIso8601String(),
          'yyyy-MM-dd',
        );
        final updates = dates.where(
          (row) => _date(_text(row, 'time'), 'yyyy-MM-dd') == today,
        );
        return Column(
          children: [
            Expanded(
              child: _list([
                _Panel(
                  child: Row(
                    children: [
                      Expanded(
                        child: _metric('${stalls.length}', 'Tổng gian hàng'),
                      ),
                      Expanded(
                        child: _metric(
                          '$openCount',
                          'Đang mở',
                          color: _deepGreen,
                        ),
                      ),
                      Expanded(
                        child: _metric(
                          '${stalls.length - openCount}',
                          'Đã đóng',
                          color: _red,
                        ),
                      ),
                    ],
                  ),
                ),
                _Panel(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _heading('Lọc theo loại hàng'),
                      _search(
                        'Tìm gian hàng…',
                        (value) => setState(() => _query = value),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 2,
                        children: [
                          for (final group in [
                            '',
                            ...stalls
                                .map((stall) => _text(stall, 'category'))
                                .where((name) => name.isNotEmpty)
                                .toSet(),
                          ])
                            ChoiceChip(
                              label: Text(
                                group.isEmpty ? 'Tất cả' : group,
                                style: const TextStyle(fontSize: 11),
                              ),
                              selected: _category == group,
                              showCheckmark: false,
                              onSelected: (_) =>
                                  setState(() => _category = group),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                _heading(
                  'Sơ đồ gian hàng',
                  trailing: Row(
                    children: [
                      _badge('Mở'),
                      const SizedBox(width: 4),
                      _badge('Đóng', positive: false),
                    ],
                  ),
                ),
                _Panel(child: _grid(data, filtered)),
                _heading('Cập nhật trạng thái'),
                _Panel(
                  child: Column(
                    children: [
                      _label(
                        'Chọn gian hàng',
                        _dropdown(_selected, options, (value) {
                          _select(
                            stalls.firstWhere(
                              (stall) => stall['ma_gian_hang'] == value,
                            ),
                          );
                        }, hint: 'Chọn gian hàng'),
                      ),
                      _label(
                        'Trạng thái mới',
                        _dropdown(
                          _status,
                          const {
                            'dang_mo_cua': 'Đang mở',
                            'tam_nghi': 'Đã đóng',
                          },
                          (value) => setState(() => _status = value),
                          hint: 'Chọn trạng thái',
                        ),
                      ),
                      _input(
                        'Ghi chú',
                        _note,
                        hint: 'Nhập ghi chú về cập nhật',
                        lines: 2,
                      ),
                    ],
                  ),
                ),
                _heading('Nhật ký cập nhật hôm nay'),
                _Panel(
                  child: Column(
                    children: [
                      if (updates.isEmpty)
                        const Text(
                          'Chưa có cập nhật hôm nay.',
                          style: TextStyle(color: _muted),
                        ),
                      for (final row in updates.take(12))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: _tile(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _date(_text(row, 'time'), 'HH:mm'),
                                  style: const TextStyle(
                                    color: _deepGreen,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    '${_text(_map(row['stall']), 'stall_code')} · ${_text(_map(row['stall']), 'owner')} · ${_isOpen(_map(row['stall'])) ? 'Mở cửa' : 'Đóng cửa'}'
                                    '${_text(row, 'note').isEmpty ? '' : '\n${_text(row, 'note')}'}',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ]),
            ),
            _BottomAction(
              child: _Action('Lưu Cập Nhật', () async {
                if (_selected == null || _status == null) {
                  _message(context, 'Chọn gian hàng và trạng thái mới.');
                  return;
                }
                await widget.api.request(
                  'stalls/$_selected',
                  method: 'PUT',
                  body: {'status': _status, 'note': _note.text},
                );
                if (!context.mounted) return;
                _note.clear();
                _message(context, 'Đã cập nhật Sổ chợ.');
                refresh();
              }, icon: Icons.save_outlined),
            ),
          ],
        );
      },
    ),
  );

  Widget _grid(_Data data, List<_Data> stalls) {
    if (stalls.isEmpty) return const Text('Không tìm thấy gian hàng.');
    final grid = _map(data['grid']);
    final columns = _number(grid, 'columns').clamp(1, 10).toInt();
    final rows = _number(grid, 'rows').clamp(1, 20).toInt();
    final positions = <int, _Data>{};
    final extra = <_Data>[];
    for (final stall in stalls) {
      final row = stall['grid_row'];
      final column = stall['grid_col'];
      if (_query.isEmpty &&
          _category.isEmpty &&
          row is int &&
          column is int &&
          row >= 0 &&
          row < rows &&
          column >= 0 &&
          column < columns &&
          !positions.containsKey(row * columns + column)) {
        positions[row * columns + column] = stall;
      } else {
        extra.add(stall);
      }
    }
    final tiles = <_Data?>[
      if (positions.isNotEmpty)
        for (var index = 0; index < rows * columns; index++) positions[index],
      ...extra,
    ];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: tiles.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisExtent: 60,
        crossAxisSpacing: 8,
        mainAxisSpacing: 8,
      ),
      itemBuilder: (_, index) {
        final stall = tiles[index];
        if (stall == null) {
          return _tile(
            child: const Center(
              child: Text('—', style: TextStyle(color: _muted)),
            ),
          );
        }
        final selected = stall['ma_gian_hang'] == _selected;
        return Material(
          color: _isOpen(stall) ? _paleGreen : _paleRed,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
            side: selected
                ? const BorderSide(color: _deepGreen, width: 2)
                : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(9),
            onTap: () => _select(stall),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _text(stall, 'stall_code'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  _isOpen(stall) ? 'Mở' : 'Đóng',
                  style: const TextStyle(color: _muted, fontSize: 11),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
