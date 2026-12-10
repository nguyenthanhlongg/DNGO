import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/config/route_name.dart';
import '../../../../../core/services/home_state_service.dart';
import '../../../../commerce/domain/order_use_cases.dart';
import '../../../../../core/dependency/injection.dart';
import '../../../../../core/models/buyer_order_model.dart';
import '../../../../../core/widgets/buyer_catalog_style.dart';
import '../../../../../core/widgets/home/chat_message_widget.dart';
import '../../../../../core/widgets/home/typing_indicator.dart';
import '../../../../../core/widgets/market_selector.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: HomeStateService.getOrCreateHomeCubit(),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatefulWidget {
  const _HomeView();

  @override
  State<_HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<_HomeView> {
  static const _popular = [
    ('Canh chua cá bông lau', 'MA15', 'catalog/dish-15.webp'),
    ('Thịt kho trứng cút', 'MA10', 'catalog/dish-09.webp'),
    ('Salad trộn dầu mè', 'MA08', 'catalog/dish-06.webp'),
  ];

  final _search = TextEditingController();
  final _scroll = ScrollController();
  late Future<OrderListResponse> _orders;
  String? _regionId;
  String? _market;
  bool _showChat = false;

  @override
  void initState() {
    super.initState();
    _orders = getIt<OrderUseCases>().buyerOrders();
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _find(String query) {
    final term = query.trim();
    Navigator.pushNamed(
      context,
      term.isEmpty ? RouteName.search : RouteName.productSearch,
      arguments: term.isEmpty ? null : term,
    );
  }

  void _ask() {
    if (!_showChat) setState(() => _showChat = true);
    final query = _search.text.trim();
    if (query.isNotEmpty) {
      _search.clear();
      context.read<HomeCubit>().sendMessage(query);
      FocusScope.of(context).unfocus();
    } else {
      context.read<HomeCubit>().sendMessage('Hôm nay nên nấu món gì?');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: catalogCanvas,
      body: SafeArea(
        child: BlocConsumer<HomeCubit, HomeState>(
          listenWhen: (before, after) =>
              before.chatMessages != after.chatMessages ||
              before.isTyping != after.isTyping,
          listener: (_, state) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_showChat && _scroll.hasClients) {
                _scroll.animateTo(
                  _scroll.position.maxScrollExtent,
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOut,
                );
              }
            });
          },
          builder: (context, state) => _showChat ? _chat(state) : _dashboard(),
        ),
      ),
    );
  }

  Widget _dashboard() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Trang chủ',
                style: TextStyle(
                  color: catalogInk,
                  fontSize: 23,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Expanded(
              child: Align(
                alignment: Alignment.centerRight,
                child: MarketSelector(
                  compact: true,
                  selectedRegionMa: _regionId,
                  selectedMarket: _market,
                  onRegionSelected: (id, _) => setState(() {
                    _regionId = id;
                    _market = null;
                  }),
                  onMarketSelected: (_, name) => setState(() => _market = name),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _hero(),
        const SizedBox(height: 14),
        _activeDelivery(),
        const SizedBox(height: 18),
        CatalogHeading(
          'Gợi ý hôm nay',
          action: TextButton(
            onPressed: () =>
                Navigator.pushNamed(context, RouteName.productList),
            style: TextButton.styleFrom(foregroundColor: catalogGreen),
            child: const Text('Xem món ăn'),
          ),
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 600 ? 3 : 2;
            final width = (constraints.maxWidth - (columns - 1) * 12) / columns;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (name, id, asset) in _popular)
                  SizedBox(width: width, child: _dish(name, id, asset)),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _hero() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: ColoredBox(
        color: catalogMint,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 570;
            final compact = constraints.maxWidth < 320;
            final introduction = Padding(
              padding: EdgeInsets.all(wide ? 26 : (compact ? 14 : 18)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Hôm nay nấu gì?',
                    style: TextStyle(
                      color: catalogInk,
                      fontSize: wide ? 36 : 29,
                      height: 1.10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Tìm món ngon, chọn nguyên liệu tươi từ chợ.',
                    style: TextStyle(color: catalogMuted, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  CatalogSearchButton(
                    label: compact
                        ? 'Tìm món ăn, nguyên liệu'
                        : 'Tìm món ăn hoặc nguyên liệu',
                    onTap: () => _find(''),
                  ),
                  const SizedBox(height: 9),
                  FilledButton.icon(
                    onPressed: _ask,
                    icon: const Icon(Icons.auto_awesome_outlined, size: 18),
                    style: FilledButton.styleFrom(
                      backgroundColor: catalogGreen,
                      foregroundColor: Colors.white,
                    ),
                    label: const Text('Gợi ý bằng AI'),
                  ),
                ],
              ),
            );
            const photo = CatalogPhoto(
              'assets/img/catalog/home-market.webp',
              placeholder: Icons.shopping_basket_outlined,
            );
            return wide
                ? Row(
                    children: [
                      Expanded(flex: 5, child: introduction),
                      const Expanded(
                        flex: 4,
                        child: SizedBox(height: 244, child: photo),
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: compact ? 90 : 115, child: photo),
                      introduction,
                    ],
                  );
          },
        ),
      ),
    );
  }

  Widget _dish(String name, String id, String asset) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => Navigator.pushNamed(
          context,
          RouteName.productDetail,
          arguments: id,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AspectRatio(
              aspectRatio: 1.65,
              child: CatalogPhoto(
                'assets/img/$asset',
                placeholder: Icons.restaurant_outlined,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                name,
                style: const TextStyle(
                  color: catalogInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chat(HomeState state) {
    final messages = state.chatMessages.skipWhile((message) => message.isBot);
    return Column(
      children: [
        ListTile(
          leading: IconButton(
            tooltip: 'Về trang chủ',
            icon: const Icon(Icons.arrow_back_rounded, color: catalogGreen),
            onPressed: () => setState(() => _showChat = false),
          ),
          title: const Text(
            'Gợi ý món ăn',
            style: TextStyle(color: catalogInk, fontWeight: FontWeight.w800),
          ),
        ),
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.all(16),
            children: [
              for (final message in messages)
                ChatMessageWidget(
                  message: message,
                  onOptionTap: context.read<HomeCubit>().selectOption,
                  onMenuSelected: context.read<HomeCubit>().sendMessage,
                ),
              if (state.isTyping) const TypingIndicator(),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _search,
                  onSubmitted: (_) => _ask(),
                  textInputAction: TextInputAction.send,
                  decoration: const InputDecoration(
                    hintText: 'Bạn muốn nấu món gì?',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Gửi',
                onPressed: state.isTyping ? null : _ask,
                color: catalogGreen,
                icon: const Icon(Icons.send_outlined),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _activeDelivery() {
    return FutureBuilder<OrderListResponse>(
      future: _orders,
      builder: (context, snapshot) {
        final active = snapshot.data?.items
            .where((order) => order.tinhTrangDonHang == 'dang_giao')
            .firstOrNull;
        if (active == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 2),
          child: OutlinedButton.icon(
            onPressed: () async {
              await Navigator.pushNamed(
                context,
                RouteName.orderDetail,
                arguments: active.maDonHang,
              );
              if (mounted) setState(() => _orders = getIt<OrderUseCases>().buyerOrders());
            },
            icon: const Icon(Icons.local_shipping_outlined),
            label: Text('Đang giao · #${active.maDonHang}'),
            style: OutlinedButton.styleFrom(
              foregroundColor: catalogGreen,
              backgroundColor: Colors.white,
              side: const BorderSide(color: catalogBorder),
            ),
          ),
        );
      },
    );
  }
}
