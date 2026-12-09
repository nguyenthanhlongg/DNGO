part of 'shipper_workspace.dart';

class _OrderList extends StatefulWidget {
  const _OrderList({
    required this.market,
    required this.available,
    required this.jobs,
    required this.initialAssigned,
    required this.changeMarket,
    required this.openJob,
    required this.refresh,
  });
  final _Data market;
  final List<_Data> available;
  final List<_Data> jobs;
  final bool initialAssigned;
  final VoidCallback changeMarket;
  final ValueChanged<_Data> openJob;
  final Future<void> Function() refresh;

  @override
  State<_OrderList> createState() => _OrderListState();
}

class _OrderListState extends State<_OrderList> {
  late bool _assigned = widget.initialAssigned;
  String _query = '';
  bool _filter = false;
  String _state = 'all';

  @override
  Widget build(BuildContext context) {
    final orders = (_assigned ? widget.jobs : widget.available).where(
      (row) =>
          _searchMatch(_str(row, 'id'), _query) &&
          (_state == 'all' || row['state'] == _state),
    );
    return _Page(
      _assigned ? 'Đơn hàng của tôi' : 'Đơn hàng khả dụng',
      subtitle: _marketBar(widget.market, widget.changeMarket),
      action: IconButton(
        tooltip: 'Tìm và lọc đơn',
        icon: const Icon(Icons.filter_alt_outlined),
        onPressed: () => setState(() => _filter = !_filter),
      ),
      body: Column(
        children: [
          ColoredBox(
            color: Colors.white,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _button(
                          'Có sẵn',
                          () => setState(() {
                            _assigned = false;
                            _state = 'all';
                          }),
                          outline: _assigned,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _button(
                          'Đã nhận',
                          () => setState(() => _assigned = true),
                          outline: !_assigned,
                        ),
                      ),
                    ],
                  ),
                  if (_filter) ...[
                    const SizedBox(height: 8),
                    TextField(
                      onChanged: (text) => setState(() => _query = text),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Tìm theo mã đơn',
                      ),
                    ),
                    if (_assigned)
                      Wrap(
                        spacing: 6,
                        children: [
                          for (final entry in {
                            'all': 'Tất cả',
                            'picking': 'Đang lấy',
                            'traveling': 'Đang giao',
                            'delivered': 'Đã giao',
                          }.entries)
                            ChoiceChip(
                              label: Text(entry.value),
                              selected: _state == entry.key,
                              onSelected: (_) =>
                                  setState(() => _state = entry.key),
                            ),
                        ],
                      ),
                  ],
                ],
              ),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: widget.refresh,
              child: ListView(
                padding: const EdgeInsets.all(14),
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  if (orders.isEmpty)
                    _Card(
                      child: Text(
                        _assigned
                            ? 'Chưa có đơn phù hợp trong danh sách của bạn.'
                            : 'Chưa có đơn khả dụng ở chợ này. Các đơn đã được người bán xác nhận sẽ xuất hiện tại đây.',
                      ),
                    ),
                  for (final order in orders)
                    _OrderCard(order: order, open: () => widget.openJob(order)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _jobState(_Data job) => switch (job['state']) {
  'picking' => 'Đang lấy hàng',
  'traveling' => 'Đang giao',
  'delivered' => 'Đã giao',
  _ => 'Có sẵn',
};

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.open});
  final _Data order;
  final VoidCallback open;

  @override
  Widget build(BuildContext context) {
    final groups = _rows(order['groups']);
    final isAvailable = order['state'] == 'available';
    final picked = (order['picked'] as List? ?? []).length;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _orderHeader(order),
          const SizedBox(height: 10),
          if (order['state'] == 'picking') ...[
            _box(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Tiến độ lấy hàng',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 7),
                  LinearProgressIndicator(
                    value: groups.isEmpty ? 1 : picked / groups.length,
                    color: _green,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$picked/${groups.length} gian hàng',
                    style: const TextStyle(color: _muted, fontSize: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
          if (isAvailable) ...[
            _heading('Lấy hàng tại ${groups.length} gian hàng'),
            for (final group in groups) _pickupGroup(group),
          ],
          _moneyRow('Tổng tiền hàng', _int(order, 'amount')),
          const SizedBox(height: 8),
          _button(
            isAvailable
                ? 'Xem và nhận đơn'
                : _jobState(order) == 'Đã giao'
                ? 'Xem đơn đã giao'
                : 'Tiếp tục đơn hàng',
            open,
            icon: isAvailable
                ? Icons.check_circle_outline
                : Icons.chevron_right,
          ),
        ],
      ),
    );
  }
}

Widget _orderHeader(_Data order) => Row(
  children: [
    _bubble(
      Icons.inventory_2_outlined,
      color: const Color(0xFF985B00),
      background: _amber,
    ),
    const SizedBox(width: 8),
    Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '#${_str(order, 'id')}',
            style: const TextStyle(
              color: _textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            _date(_str(order, 'created_at'), 'HH:mm · dd/MM/yyyy'),
            style: const TextStyle(color: _muted, fontSize: 11),
          ),
        ],
      ),
    ),
    _pill(
      _jobState(order),
      color: order['state'] == 'available' ? _amber : _mint,
    ),
  ],
);

Widget _moneyRow(String label, int amount) => Row(
  children: [
    Expanded(
      child: Text(label, style: const TextStyle(color: _muted, fontSize: 13)),
    ),
    const SizedBox(width: 8),
    Text(
      _cash(amount),
      style: const TextStyle(
        color: _green,
        fontSize: 16,
        fontWeight: FontWeight.w800,
      ),
    ),
  ],
);

Widget _pickupGroup(_Data group) => Padding(
  padding: const EdgeInsets.only(bottom: 7),
  child: _box(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.storefront_outlined, color: _blue, size: 18),
            const SizedBox(width: 7),
            Expanded(
              child: Text(
                _str(group, 'name'),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        if (_str(group, 'location').isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: Text(
              _str(group, 'location'),
              style: const TextStyle(color: _muted, fontSize: 11),
            ),
          ),
        for (final item in _rows(group['items']))
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _str(item, 'name'),
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '${_str(item, 'quantity')} ${_str(item, 'unit')}',
                  style: const TextStyle(fontSize: 12, color: _muted),
                ),
              ],
            ),
          ),
      ],
    ),
  ),
);

class _JobScreen extends StatefulWidget {
  const _JobScreen({
    required this.order,
    required this.request,
    required this.refresh,
    required this.back,
    required this.onAccept,
  });
  final _Data order;
  final _Request request;
  final Future<void> Function() refresh;
  final VoidCallback back, onAccept;

  @override
  State<_JobScreen> createState() => _JobScreenState();
}

class _JobScreenState extends State<_JobScreen> {
  late _Data _job = widget.order;
  bool _savingPickup = false;
  String _proof = '';
  bool _cashReceived = false;

  Future<void> _change(String action, {Map<String, Object?>? body}) async {
    final job = await widget.request(
      'orders/${_str(_job, 'id')}/$action',
      method: 'POST',
      body: body,
    );
    if (!mounted) return;
    setState(() => _job = job);
    await widget.refresh();
    if (!mounted) return;
    if (action == 'accept') widget.onAccept();
    if (action == 'deliver') _toast(context, 'Đã giao hàng thành công.');
    if (action == 'report') _toast(context, 'Đã lưu báo cáo cho đơn.');
  }

  Future<void> _pickup(String group, bool checked) async {
    setState(() => _savingPickup = true);
    try {
      await _change('pickup', body: {'group_id': group, 'checked': checked});
    } catch (error) {
      if (mounted) _toast(context, _error(error));
    } finally {
      if (mounted) setState(() => _savingPickup = false);
    }
  }

  Future<void> _report() async {
    final note = await showDialog<String>(
      context: context,
      builder: (_) => const _NoteDialog(),
    );
    if (note != null && note.isNotEmpty && mounted) {
      await _change('report', body: {'note': note});
    }
  }

  Future<void> _photo() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 900,
      maxHeight: 900,
      imageQuality: 65,
    );
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    final extension = file.name.split('.').last.toLowerCase();
    final type =
        file.mimeType ??
        {
          'jpeg': 'image/jpeg',
          'jpg': 'image/jpeg',
          'png': 'image/png',
          'webp': 'image/webp',
        }[extension];
    if (!{'image/jpeg', 'image/png', 'image/webp'}.contains(type) ||
        bytes.length > 220000) {
      _toast(context, 'Chọn ảnh JPG, PNG hoặc WEBP nhẹ hơn 220 KB.');
      return;
    }
    setState(() => _proof = 'data:$type;base64,${base64Encode(bytes)}');
  }

  @override
  Widget build(BuildContext context) {
    final groups = _rows(_job['groups']);
    final picked = (_job['picked'] as List? ?? []).toSet();
    final state = _str(_job, 'state');
    final recipient = _map(_job['recipient']);
    final cod = _job['cod'] == true;
    return _Page(
      state == 'traveling' ? 'Tuyến giao hàng' : 'Chi tiết đơn hàng',
      white: state == 'traveling',
      back: widget.back,
      body: _list([
        _Card(child: _orderHeader(_job)),
        if (_job['state'] != 'available')
          _Card(child: OrderTimeline(events: OrderActivity.parseList(_job['timeline']), expanded: false)),
        if (state == 'traveling') ...[
          _Card(
            color: const Color(0xFFE2E9FF),
            child: Column(
              children: [
                const Icon(Icons.map_outlined, size: 48, color: _blue),
                const SizedBox(height: 9),
                _heading('Điểm giao tiếp theo'),
                Text(_str(recipient, 'address'), textAlign: TextAlign.center),
              ],
            ),
          ),
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _heading(
                  _str(recipient, 'name').isEmpty
                      ? 'Khách hàng'
                      : _str(recipient, 'name'),
                ),
                _line(Icons.place_outlined, _str(recipient, 'address')),
                if (_str(recipient, 'phone').isNotEmpty)
                  _line(Icons.call_outlined, _str(recipient, 'phone')),
                Row(
                  children: [
                    Expanded(
                      child: _Action(
                        'Điều hướng',
                        () => _navigateAddress(
                          context,
                          _str(recipient, 'address'),
                        ),
                        icon: Icons.near_me_outlined,
                        outline: true,
                        enabled: _str(recipient, 'address').isNotEmpty,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _Action(
                        'Gọi khách',
                        () => _call(context, _str(recipient, 'phone')),
                        icon: Icons.call_outlined,
                        outline: true,
                        enabled: _str(recipient, 'phone').isNotEmpty,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        if (state == 'picking')
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _heading('Tiến độ lấy hàng'),
                LinearProgressIndicator(
                  value: groups.isEmpty ? 1 : picked.length / groups.length,
                  color: _green,
                ),
                const SizedBox(height: 6),
                Text(
                  '${picked.length}/${groups.length} gian hàng đã lấy',
                  style: const TextStyle(color: _muted),
                ),
              ],
            ),
          ),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading(
                state == 'picking'
                    ? 'Xác nhận từng gian hàng'
                    : 'Tóm tắt đơn hàng',
              ),
              for (final group in groups) ...[
                _pickupGroup(group),
                if (state == 'picking')
                  CheckboxListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Đã lấy hàng tại gian này'),
                    value: picked.contains(group['id']),
                    onChanged: _savingPickup
                        ? null
                        : (value) => _pickup(_str(group, 'id'), value == true),
                  ),
              ],
              _moneyRow('Tổng tiền hàng', _int(_job, 'amount')),
              const SizedBox(height: 4),
              _moneyRow('Phí giao hàng demo', _int(_job, 'fee')),
            ],
          ),
        ),
        if (state == 'traveling')
          _Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _heading('Xác nhận giao hàng'),
                if (cod)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('Đã thu COD ${_cash(_int(_job, 'amount'))}'),
                    value: _cashReceived,
                    onChanged: (value) =>
                        setState(() => _cashReceived = value == true),
                  ),
                _Action(
                  _proof.isEmpty
                      ? 'Thêm ảnh minh chứng'
                      : 'Đã chọn ảnh · Đổi ảnh',
                  _photo,
                  icon: Icons.photo_camera_outlined,
                  outline: true,
                ),
              ],
            ),
          ),
        if (state == 'delivered')
          _Card(
            color: _mint,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _line(
                  Icons.check_circle_outline,
                  'Đã giao lúc ${_date(_str(_job, 'delivered_at'), 'HH:mm · dd/MM/yyyy')}',
                  color: _green,
                ),
                if (_job['proof'] == true) const Text('Đã lưu ảnh minh chứng.'),
              ],
            ),
          ),
        if (_str(_job, 'note').isNotEmpty)
          _Card(
            color: _amber,
            child: _line(Icons.report_outlined, _str(_job, 'note')),
          ),
        if (state != 'available' && state != 'delivered')
          _Action(
            'Báo cáo vấn đề',
            _report,
            icon: Icons.report_outlined,
            outline: true,
          ),
      ]),
      footer: switch (state) {
        'available' => _Action(
          'Nhận đơn hàng này',
          () => _change('accept'),
          icon: Icons.check_circle_outline,
        ),
        'picking' => _Action(
          'Bắt đầu giao hàng',
          () => _change('start'),
          icon: Icons.local_shipping_outlined,
          enabled:
              !_savingPickup &&
              groups.every((item) => picked.contains(item['id'])),
        ),
        'traveling' => _Action(
          'Đánh dấu đã giao',
          () => _change(
            'deliver',
            body: {'collect_cash': _cashReceived, 'proof': _proof},
          ),
          icon: Icons.check_circle_outline,
          enabled: !cod || _cashReceived,
        ),
        _ => null,
      },
    );
  }
}

class _NoteDialog extends StatefulWidget {
  const _NoteDialog();

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  String _note = '';

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Báo cáo vấn đề'),
    content: TextField(
      onChanged: (text) => setState(() => _note = text.trim()),
      maxLines: 3,
      maxLength: 400,
      decoration: const InputDecoration(hintText: 'Mô tả vấn đề của đơn hàng'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Hủy'),
      ),
      FilledButton(
        onPressed: _note.isEmpty ? null : () => Navigator.pop(context, _note),
        child: const Text('Lưu báo cáo'),
      ),
    ],
  );
}

Future<void> _navigateAddress(BuildContext context, String address) async {
  if (address.isEmpty) return;
  final uri = Uri.https('www.google.com', '/maps/dir/', {
    'api': '1',
    'destination': address,
  });
  if (!await launchUrl(uri, mode: LaunchMode.externalApplication) &&
      context.mounted) {
    _toast(context, 'Không thể mở ứng dụng bản đồ.');
  }
}

Future<void> _call(BuildContext context, String phone) async {
  if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(phone)) return;
  if (!await launchUrl(Uri(scheme: 'tel', path: phone)) && context.mounted) {
    _toast(context, 'Thiết bị này không hỗ trợ cuộc gọi.');
  }
}

class _MarketMap extends StatelessWidget {
  const _MarketMap({
    required this.market,
    required this.stalls,
    required this.jobs,
    required this.changeMarket,
    required this.openOrder,
  });
  final _Data market;
  final List<_Data> stalls;
  final List<_Data> jobs;
  final VoidCallback changeMarket;
  final ValueChanged<_Data> openOrder;

  @override
  Widget build(BuildContext context) {
    final active = jobs.where(
      (job) =>
          job['market_id'] == market['ma_cho'] && job['state'] != 'delivered',
    );
    return _Page(
      'Bản đồ Định vị Chợ',
      subtitle: _marketBar(market, changeMarket),
      body: _list([
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading('Sơ đồ gian hàng'),
              _box(
                color: _mint,
                _line(
                  Icons.arrow_downward,
                  'Lối vào khu lấy hàng',
                  color: _green,
                ),
              ),
              const SizedBox(height: 8),
              if (stalls.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Text(
                    'Chợ này chưa có sơ đồ gian hàng trên server demo.',
                  ),
                ),
              if (stalls.isNotEmpty)
                GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: stalls.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 7,
                    mainAxisSpacing: 7,
                    mainAxisExtent: 87,
                  ),
                  itemBuilder: (context, index) {
                    final stall = stalls[index];
                    return _box(
                      color: stall['open'] == true
                          ? _soft
                          : const Color(0xFFFFE2E4),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _str(stall, 'name'),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '${_str(stall, 'code')} · ${stall['open'] == true ? 'Mở' : 'Đóng'}',
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: _muted, fontSize: 11),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              const SizedBox(height: 8),
              _box(
                color: const Color(0xFFFFE2E4),
                _line(Icons.arrow_upward, 'Lối ra khu giao hàng', color: _red),
              ),
            ],
          ),
        ),
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _heading(_str(market, 'ten_cho')),
              _line(Icons.place_outlined, _str(market, 'dia_chi')),
              _line(Icons.access_time, _str(market, 'hours')),
              _Action(
                'Mở đường đến chợ',
                () => _navigateAddress(context, _str(market, 'dia_chi')),
                icon: Icons.near_me_outlined,
                outline: true,
              ),
            ],
          ),
        ),
        _heading('Các đơn trên tuyến'),
        if (active.isEmpty)
          const _Card(child: Text('Chưa có điểm giao trong chợ đã chọn.')),
        for (final job in active)
          _tile(
            Icons.local_shipping_outlined,
            '#${_str(job, 'id')}',
            () => openOrder(job),
            detail: _jobState(job),
          ),
      ]),
    );
  }
}
