import '../../../../../../core/widgets/order_activity_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../cubit/order_cubit.dart';
import '../../../../../../core/config/route_name.dart';
import 'order_status_summary.dart';
import '../../../../../../core/widgets/buyer_loading.dart';

/// Màn hình đơn hàng
/// 
/// Chức năng:
/// - Hiển thị danh sách đơn hàng
/// - Lọc đơn hàng theo trạng thái
/// - Xem chi tiết đơn hàng
/// - Quản lý thông tin người dùng
class OrderPage extends StatelessWidget {
  const OrderPage({super.key, this.initialFilter = OrderFilterType.all});

  final OrderFilterType initialFilter;

  static const String routeName = '/orders';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => OrderCubit(initialFilter: initialFilter)..loadOrders(),
      child: const OrderView(),
    );
  }
}

/// View của màn hình đơn hàng
class OrderView extends StatefulWidget {
  const OrderView({super.key});

  @override
  State<OrderView> createState() => _OrderViewState();
}

class _OrderViewState extends State<OrderView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            _buildHeader(context),

            Expanded(
              child: BlocBuilder<OrderCubit, OrderState>(
                builder: (context, state) {
                  if (state is OrderLoading) {
                    return const BuyerLoading(
              message: 'Đang tải đơn hàng...',
            );
                  }

                  if (state is OrderLoaded) {
                    return _buildContent(context, state);
                  }

                  if (state is OrderFailure) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 64,
                            color: Color(0xFFFF0000),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            state.errorMessage,
                            style: const TextStyle(
                              fontFamily: 'Roboto',
                              fontSize: 16,
                              color: Color(0xFF666666),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return const SizedBox.shrink();
                },
              ),
            ),
            
            
          ],
        ),
      ),
    );
  }

  /// Header
  Widget _buildHeader(BuildContext context) {
    return AppBar(
      title: const Text('Đơn hàng của tôi'),
      centerTitle: true,
      backgroundColor: Colors.white,
      actions: [
        OrderNotificationsButton(
          role: 'buyer',
          openOrder: (id) async {
            await Navigator.pushNamed(context, RouteName.orderDetail, arguments: id);
            if (context.mounted) context.read<OrderCubit>().loadOrders();
          },
        ),
        IconButton(
          tooltip: 'Tải lại đơn hàng',
          onPressed: context.read<OrderCubit>().loadOrders,
          icon: const Icon(Icons.refresh),
        ),
      ],
    );
  }

  /// Content
  Widget _buildContent(BuildContext context, OrderLoaded state) {
    return RefreshIndicator(
      onRefresh: context.read<OrderCubit>().loadOrders,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          
          // Status filter tabs
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: OrderStatusSummary(
              state: state,
              onSelect: (filter) => context.read<OrderCubit>().filterOrders(
                state.filterType == filter ? OrderFilterType.all : filter,
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Recent orders section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00B40F).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Icon(
                    Icons.history,
                    color: Color(0xFF00B40F),
                    size: 18,
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Gần đây',
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: Color(0xFF202020),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Orders list
          if (state.orders.isEmpty)
            _buildEmptyState()
          else
            ...state.orders.map((order) => _buildOrderCard(context, order)),
          
          const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  /// Empty state
  Widget _buildEmptyState() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.shopping_bag_outlined,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Chưa có đơn hàng nào',
            style: TextStyle(
              fontFamily: 'Roboto',
              fontWeight: FontWeight.w600,
              fontSize: 16,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  /// Order card
  Widget _buildOrderCard(BuildContext context, Order order) {
    return GestureDetector(
      onTap: () async {
        await Navigator.pushNamed(context, RouteName.orderDetail, arguments: order.orderId);
        if (context.mounted) await context.read<OrderCubit>().loadOrders();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFE8FCDD),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order ID and Status row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Order ID
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF00B40F).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Icon(
                        Icons.receipt_long,
                        size: 16,
                        color: Color(0xFF00B40F),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      order.orderId,
                      style: const TextStyle(
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: Color(0xFF202020),
                      ),
                    ),
                  ],
                ),
                
                // Status badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order.status).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    order.status.displayName,
                    style: TextStyle(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: _getStatusColor(order.status),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Date row
            Row(
              children: [
                Icon(
                  Icons.access_time,
                  size: 14,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Text(
                  _formatDateTime(order.orderDate),
                  style: TextStyle(
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w400,
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Divider
            Container(
              height: 1,
              color: Colors.black.withValues(alpha: 0.08),
            ),
            
            const SizedBox(height: 12),
            
            // Payment status row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      order.isPaid ? Icons.check_circle : Icons.pending,
                      size: 16,
                      color: order.isPaid ? const Color(0xFF00B40F) : Colors.orange,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      order.paymentStatusDisplay,
                      style: TextStyle(
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                        color: order.isPaid ? const Color(0xFF00B40F) : Colors.orange,
                      ),
                    ),
                  ],
                ),
                
                // Total amount
                Text(
                  '${_formatPrice(order.totalAmount)}đ',
                  style: const TextStyle(
                    fontFamily: 'Roboto',
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: Color(0xFF00B40F),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Get status color
  Color _getStatusColor(OrderStatusType status) {
    switch (status) {
      case OrderStatusType.pending:
        return Colors.orange;
      case OrderStatusType.processing:
        return Colors.blue;
      case OrderStatusType.shipping:
        return const Color(0xFF00B40F);
      case OrderStatusType.delivered:
        return const Color(0xFF00B40F);
      case OrderStatusType.cancelled:
        return Colors.red;
    }
  }



  

  /// Format price helper
  String _formatPrice(double price) {
    return price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  /// Format date time
  String _formatDateTime(DateTime dateTime) {
    return DateFormat('HH:mm dd/MM/yyyy').format(dateTime);
  }
}
