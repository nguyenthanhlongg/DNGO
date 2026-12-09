part of 'admin_workspace.dart';

class _AdminTaxes extends StatefulWidget {
  const _AdminTaxes({required this.api, required this.open});
  final MarketManagerService api;
  final _Open open;

  @override
  State<_AdminTaxes> createState() => _AdminTaxesState();
}

class _AdminTaxesState extends State<_AdminTaxes> {
  String _period = _currentMonth();

  @override
  Widget build(BuildContext context) => _AdminPage(
    title: 'Thu Thuế Gian Hàng',
    body: _Load<List<_Data>>(
      key: ValueKey(_period),
      load: () async =>
          _rows(await widget.api.request('taxes', query: {'month': _period})),
      builder: (context, entries, refresh) {
        final total = entries.fold<int>(
          0,
          (sum, row) => sum + _number(_map(row['receipt']), 'amount'),
        );
        final now = DateTime.parse('${_currentMonth()}-01');
        return Column(
          children: [
            ColoredBox(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
                child: _label(
                  'Tháng/Năm',
                  _dropdown(_period, {
                    for (var offset = 1; offset >= -23; offset--)
                      DateFormat('yyyy-MM').format(
                        DateTime(now.year, now.month + offset),
                      ): DateFormat(
                        "'Tháng' MM/yyyy",
                      ).format(DateTime(now.year, now.month + offset)),
                  }, (value) => setState(() => _period = value ?? _period)),
                ),
              ),
            ),
            Expanded(
              child: _list([
                if (entries.isEmpty)
                  const _Panel(child: Text('Chưa có gian hàng để thu thuế.')),
                for (final stall in entries)
                  _taxCard(
                    stall,
                    onPressed: () {
                      final receipt = _map(stall['receipt']);
                      if (receipt.isNotEmpty) {
                        _openInvoice(widget.open, receipt);
                      } else {
                        widget.open(
                          'Thu Thuế Gian Hàng',
                          (_) => _TaxForm(
                            api: widget.api,
                            open: widget.open,
                            stall: stall,
                            period: _period,
                            refresh: refresh,
                          ),
                        );
                      }
                    },
                  ),
              ]),
            ),
            _BottomAction(
              child: Column(
                children: [
                  _total('Tổng thu tháng này', total),
                  const SizedBox(height: 6),
                  TextButton.icon(
                    onPressed: () => widget.open(
                      'Lịch Sử Thu Thuế',
                      (_) => _TaxHistory(api: widget.api, open: widget.open),
                    ),
                    icon: const Icon(Icons.history, size: 18),
                    label: const Text('Xem lịch sử thu thuế'),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

Widget _taxCard(_Data stall, {required VoidCallback onPressed}) {
  final receipt = _map(stall['receipt']);
  final paid = receipt.isNotEmpty;
  return _Panel(
    child: InkWell(
      onTap: onPressed,
      child: Row(
        children: [
          const _Bubble(Icons.storefront_outlined),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _text(stall, 'owner'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: _ink,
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
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _money(
                  paid
                      ? _number(receipt, 'amount')
                      : _number(stall, 'monthly_tax'),
                ),
                style: const TextStyle(
                  color: _deepGreen,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              _badge(paid ? 'Đã thu' : 'Chưa thu', amber: !paid),
            ],
          ),
          const Icon(Icons.chevron_right, color: _muted, size: 19),
        ],
      ),
    ),
  );
}

Widget _total(String title, int amount) => _tile(
  color: _deepGreen,
  child: Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 12),
        ),
      ),
      const SizedBox(width: 5),
      Text(
        _money(amount),
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 17,
        ),
      ),
    ],
  ),
);

List<Widget> _stallInfo(_Data stall) => [
  _pair('Tên tiểu thương', _text(stall, 'owner')),
  _pair('Số gian hàng', _text(stall, 'stall_code')),
  _pair('Địa chỉ', _text(stall, 'dia_chi')),
];

class _TaxForm extends StatefulWidget {
  const _TaxForm({
    required this.api,
    required this.open,
    required this.stall,
    required this.period,
    required this.refresh,
  });
  final MarketManagerService api;
  final _Open open;
  final _Data stall;
  final String period;
  final VoidCallback refresh;

  @override
  State<_TaxForm> createState() => _TaxFormState();
}

class _TaxFormState extends State<_TaxForm> {
  late final _amount = TextEditingController(
    text: _number(widget.stall, 'monthly_tax').toString(),
  );
  final _note = TextEditingController();
  String _method = 'Tiền mặt';
  int get _value =>
      int.tryParse(_amount.text.replaceAll(RegExp(r'[. ,]'), '')) ?? 0;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_value <= 0) {
      _message(context, 'Nhập số tiền thu thực tế lớn hơn 0.');
      return;
    }
    final receipt = _map(
      await widget.api.request(
        'taxes',
        method: 'POST',
        body: {
          'stall_id': widget.stall['ma_gian_hang'],
          'month': widget.period,
          'amount': _value,
          'method': _method,
          'note': _note.text,
        },
      ),
    );
    if (!mounted) return;
    _message(context, 'Đã ghi nhận thu thuế.');
    widget.refresh();
    Navigator.of(context).pop();
    _openInvoice(widget.open, receipt);
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: _list([
          _heading('Thông tin gian hàng'),
          _Panel(
            child: Column(
              children: [
                ..._stallInfo(widget.stall),
                _pair(
                  'Thuế mặc định',
                  _money(_number(widget.stall, 'monthly_tax')),
                  emphasize: true,
                ),
              ],
            ),
          ),
          _heading('Thông tin thu thuế'),
          _Panel(
            child: Column(
              children: [
                _pair('Kỳ thu', _month(widget.period)),
                _input(
                  'Số tiền thu thực tế (VNĐ) *',
                  _amount,
                  icon: Icons.paid_outlined,
                  keyboard: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
                _label(
                  'Phương thức thanh toán *',
                  _dropdown(_method, const {
                    'Tiền mặt': 'Tiền mặt',
                    'Chuyển khoản': 'Chuyển khoản',
                  }, (value) => setState(() => _method = value ?? _method)),
                ),
                _input('Ghi chú', _note, hint: 'Nhập ghi chú', lines: 3),
              ],
            ),
          ),
        ]),
      ),
      _BottomAction(
        child: Column(
          children: [
            _pair('Tổng thu', _money(_value), emphasize: true),
            _Action('Xác Nhận Thu & Lưu', _save),
          ],
        ),
      ),
    ],
  );
}

class _TaxHistory extends StatefulWidget {
  const _TaxHistory({required this.api, required this.open});
  final MarketManagerService api;
  final _Open open;

  @override
  State<_TaxHistory> createState() => _TaxHistoryState();
}

class _TaxHistoryState extends State<_TaxHistory> {
  String _stall = '';
  String _monthFilter = '';
  String _year = '';
  String _query = '';

  Future<void> _export(List<_Data> rows) async {
    final table = [
      [
        'Mã hóa đơn',
        'Ngày thu',
        'Kỳ thu',
        'Gian hàng',
        'Tiểu thương',
        'Số tiền (VNĐ)',
        'Phương thức',
      ],
      for (final row in rows)
        [
          _text(row, 'id'),
          _date(_text(row, 'time'), 'dd/MM/yyyy'),
          _month(_text(row, 'month')),
          _text(_map(row['stall']), 'stall_code'),
          _text(_map(row['stall']), 'owner'),
          _text(row, 'amount'),
          _text(row, 'method'),
        ],
    ];
    await _download(context, 'bao-cao-thu-thue.csv', table);
  }

  @override
  Widget build(BuildContext context) => _Load<List<_Data>>(
    load: () async => _rows(await widget.api.request('taxes/history')),
    builder: (context, rows, _) {
      final stalls = {
        for (final row in rows)
          _text(_map(row['stall']), 'ma_gian_hang'): _text(
            _map(row['stall']),
            'stall_code',
          ),
      };
      final years = rows
          .map((row) => _text(row, 'month').split('-').first)
          .where((year) => year.isNotEmpty)
          .toSet();
      final filtered = rows.where((row) {
        final stall = _map(row['stall']);
        final month = _text(row, 'month');
        return (_stall.isEmpty || stall['ma_gian_hang'] == _stall) &&
            (_monthFilter.isEmpty || month.endsWith('-$_monthFilter')) &&
            (_year.isEmpty || month.startsWith('$_year-')) &&
            _matches(
              '${_text(stall, 'owner')} ${_text(stall, 'stall_code')} ${_text(row, 'id')}',
              _query,
            );
      }).toList();
      return Column(
        children: [
          ColoredBox(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _search(
                    'Tìm theo tên, mã gian hàng…',
                    (value) => setState(() => _query = value),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _dropdown(_stall, {
                          '': 'Gian hàng',
                          ...stalls,
                        }, (value) => setState(() => _stall = value ?? '')),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _dropdown(
                          _monthFilter,
                          {
                            '': 'Tháng',
                            for (var month = 1; month <= 12; month++)
                              '$month'.padLeft(2, '0'): '$month',
                          },
                          (value) => setState(() => _monthFilter = value ?? ''),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: _dropdown(_year, {
                          '': 'Năm',
                          for (final year in years) year: year,
                        }, (value) => setState(() => _year = value ?? '')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _list([
              if (filtered.isEmpty)
                const _Panel(child: Text('Không có giao dịch phù hợp.')),
              for (final receipt in filtered)
                _Panel(
                  child: InkWell(
                    onTap: () => _openInvoice(widget.open, receipt),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _badge(_date(_text(receipt, 'time'), 'dd/MM/yyyy')),
                            const Spacer(),
                            Text(
                              _money(_number(receipt, 'amount')),
                              style: const TextStyle(
                                color: _deepGreen,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _text(_map(receipt['stall']), 'owner'),
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        Text(
                          'Gian hàng: ${_text(_map(receipt['stall']), 'stall_code')}',
                          style: const TextStyle(color: _muted),
                        ),
                      ],
                    ),
                  ),
                ),
            ]),
          ),
          _BottomAction(
            child: Column(
              children: [
                _total(
                  'Tổng thu theo bộ lọc',
                  filtered.fold(0, (sum, row) => sum + _number(row, 'amount')),
                ),
                const SizedBox(height: 7),
                _primary(
                  'Xuất Báo Cáo',
                  filtered.isEmpty ? null : () => _export(filtered),
                  icon: Icons.download_outlined,
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

void _openInvoice(_Open open, _Data receipt) {
  open(
    'Hóa Đơn Thu Thuế',
    (_) => _Invoice(receipt: receipt),
    action: (context) => IconButton(
      tooltip: 'Sao chép hóa đơn',
      icon: const Icon(Icons.share_outlined),
      onPressed: () async {
        await Clipboard.setData(
          ClipboardData(
            text: _invoiceRows(
              receipt,
            ).map((line) => line.join(': ')).join('\n'),
          ),
        );
        if (context.mounted) {
          _message(context, 'Đã sao chép thông tin hóa đơn.');
        }
      },
    ),
  );
}

List<List<String>> _invoiceRows(_Data receipt) {
  final stall = _map(receipt['stall']);
  return [
    ['Mã hóa đơn', _text(receipt, 'id')],
    ['Chợ', _text(receipt, 'market_name')],
    ['Tên tiểu thương', _text(stall, 'owner')],
    ['Gian hàng', _text(stall, 'stall_code')],
    ['Địa chỉ', _text(stall, 'dia_chi')],
    ['Kỳ thu', _month(_text(receipt, 'month'))],
    ['Ngày thu', _date(_text(receipt, 'time'), 'dd/MM/yyyy')],
    ['Tổng cộng', _money(_number(receipt, 'amount'))],
    ['Phương thức thanh toán', _text(receipt, 'method')],
    ['Người thu', _text(receipt, 'collector')],
    if (_text(receipt, 'note').isNotEmpty) ['Ghi chú', _text(receipt, 'note')],
  ];
}

Future<void> _download(
  BuildContext context,
  String name,
  List<List<String>> rows,
) async {
  String quote(String value) {
    final safe = RegExp(r'^[\s]*[=+@-]').hasMatch(value) ? "'$value" : value;
    return '"${safe.replaceAll('"', '""')}"';
  }

  final contents =
      '\uFEFF${rows.map((row) => row.map(quote).join(',')).join('\r\n')}';
  if (!exports.download(name, contents)) {
    await Clipboard.setData(ClipboardData(text: contents));
    if (context.mounted) _message(context, 'Đã sao chép dữ liệu CSV.');
  }
}

class _Invoice extends StatelessWidget {
  const _Invoice({required this.receipt});
  final _Data receipt;

  @override
  Widget build(BuildContext context) {
    final rows = _invoiceRows(receipt);
    final title = 'Hóa đơn thu thuế #${_text(receipt, 'id')}';
    return Column(
      children: [
        Expanded(
          child: _list([
            _Panel(
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  const _Bubble(Icons.home_outlined),
                  const SizedBox(height: 10),
                  Text(
                    _text(receipt, 'market_name').toUpperCase(),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'HÓA ĐƠN THU THUẾ',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: _ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '#${_text(receipt, 'id')}',
                    style: const TextStyle(
                      color: _deepGreen,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _heading('Thông tin gian hàng'),
                  _tile(
                    child: Column(
                      children: [
                        ..._stallInfo(_map(receipt['stall'])),
                        _pair(
                          'Ngày thu',
                          _date(_text(receipt, 'time'), 'dd/MM/yyyy'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _heading('Chi tiết thu thuế'),
                  _tile(
                    child: Column(
                      children: [
                        _pair(
                          'Thuế gian hàng tháng ${_month(_text(receipt, 'month'))}',
                          _money(_number(receipt, 'amount')),
                        ),
                        _pair('Phí dịch vụ', _money(0)),
                        _total('Tổng cộng', _number(receipt, 'amount')),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  _heading('Phương thức thanh toán'),
                  _tile(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.payments_outlined,
                          color: _deepGreen,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(_text(receipt, 'method')),
                      ],
                    ),
                  ),
                  if (_text(receipt, 'note').isNotEmpty)
                    _pair('Ghi chú', _text(receipt, 'note')),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _tile(
                          child: Column(
                            children: [
                              const Text(
                                'Người thu',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _text(receipt, 'collector'),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _tile(
                          child: Column(
                            children: [
                              const Text(
                                'Người nộp',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                _text(_map(receipt['stall']), 'owner'),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _tile(
                    color: const Color(0xFFFFF3CB),
                    child: const Text(
                      'Phiếu thu được ghi nhận trong hệ thống quản lý chợ.',
                    ),
                  ),
                ],
              ),
            ),
          ]),
        ),
        _BottomAction(
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _download(context, '${_text(receipt, 'id')}.csv', rows),
                  icon: const Icon(Icons.download_outlined, size: 17),
                  label: const Text('Tải xuống'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _primary('In Hóa Đơn', () async {
                  if (!exports.printReceipt(title, rows)) {
                    await Clipboard.setData(
                      ClipboardData(
                        text:
                            '$title\n${rows.map((row) => row.join(': ')).join('\n')}',
                      ),
                    );
                    if (context.mounted) {
                      _message(context, 'Đã sao chép hóa đơn để in.');
                    }
                  }
                }, icon: Icons.print_outlined),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
