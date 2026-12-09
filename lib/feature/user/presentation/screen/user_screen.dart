import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/route_name.dart';
import '../../../../core/dependency/injection.dart';
import '../../../../core/services/auth/auth_service.dart';
import '../../../../core/widgets/buyer_loading.dart';
import '../../../buyer/order/presentation/order/cubit/order_cubit.dart';
import '../../../buyer/order/presentation/order/screen/order_status_summary.dart';
import '../cubit/user_cubit.dart';
import '../cubit/user_state.dart';

class UserScreen extends StatelessWidget {
  const UserScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => UserCubit(authService: getIt<AuthService>())..loadUserData()),
        BlocProvider(create: (_) => OrderCubit()..loadOrders()),
      ],
      child: const _UserView(),
    );
  }
}

class _UserView extends StatelessWidget {
  const _UserView();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<UserCubit, UserState>(
      listener: (context, state) {
        if (state.requiresLogin) {
          Navigator.pushNamedAndRemoveUntil(context, RouteName.login, (_) => false);
        } else if (state.errorMessage case final message?) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
        }
      },
      builder: (context, state) => Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: Colors.white,
          centerTitle: true,
          title: const Text('Tài khoản', style: TextStyle(fontWeight: FontWeight.w700)),
        ),
        body: state.isLoading
            ? const BuyerLoading(message: 'Đang tải thông tin người dùng…')
            : _body(context, state),
      ),
    );
  }

  Widget _body(BuildContext context, UserState state) {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          context.read<UserCubit>().loadUserData(),
          context.read<OrderCubit>().loadOrders(),
        ]);
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundImage: AssetImage(
                  state.userImage.isNotEmpty ? state.userImage : 'assets/img/user_profile_image.png',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(state.userName, style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
              IconButton(
                tooltip: 'Tài khoản của tôi',
                onPressed: () => _profile(context),
                icon: const Icon(Icons.settings_outlined, color: Color(0xFF173466)),
              ),
              IconButton(
                tooltip: 'Giỏ hàng',
                onPressed: () => Navigator.pushNamed(context, RouteName.cart),
                icon: const Icon(Icons.shopping_cart_outlined, color: Color(0xFF173466)),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListTile(
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: const Text('Đơn hàng của tôi', style: TextStyle(fontWeight: FontWeight.w700)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _orders(context),
          ),
          BlocBuilder<OrderCubit, OrderState>(
            builder: (context, value) {
              if (value is OrderLoaded) {
                return OrderStatusSummary(state: value, onSelect: (filter) => _orders(context, filter));
              }
              if (value is OrderFailure) {
                return TextButton(
                  onPressed: context.read<OrderCubit>().loadOrders,
                  child: const Text('Tải lại đơn hàng'),
                );
              }
              return const LinearProgressIndicator();
            },
          ),
          const SizedBox(height: 24),
          const Text('Tiện ích', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          _menu(Icons.person_outline, 'Tài khoản của tôi', () => _profile(context)),
          _menu(Icons.receipt_long_outlined, 'Đơn hàng', () => _orders(context)),
          _menu(Icons.shopping_bag_outlined, 'Giỏ hàng', () => Navigator.pushNamed(context, RouteName.cart)),
          _menu(Icons.chat_bubble_outline, 'Tin nhắn với người bán', () => Navigator.pushNamed(context, RouteName.chat)),
          const SizedBox(height: 22),
          Center(
            child: TextButton(
              onPressed: () async {
                await context.read<UserCubit>().logout();
                if (context.mounted) {
                  Navigator.pushNamedAndRemoveUntil(context, RouteName.login, (_) => false);
                }
              },
              style: TextButton.styleFrom(foregroundColor: const Color(0xFF008E20)),
              child: const Text('Đăng xuất'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _menu(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      dense: true,
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: 21, color: Colors.black87),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right, size: 19),
      onTap: onTap,
    );
  }

  Future<void> _orders(BuildContext context, [OrderFilterType filter = OrderFilterType.all]) async {
    await Navigator.pushNamed(context, RouteName.orderList, arguments: filter);
    if (context.mounted) await context.read<OrderCubit>().loadOrders();
  }

  Future<void> _profile(BuildContext context) async {
    await Navigator.pushNamed(context, RouteName.editProfile);
    if (context.mounted) await context.read<UserCubit>().loadUserData();
  }
}
