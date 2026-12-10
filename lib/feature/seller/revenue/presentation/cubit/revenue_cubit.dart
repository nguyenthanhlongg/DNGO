import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/services/nhom_nguyen_lieu_service.dart';
import '../../../../../core/services/revenue_service.dart';
import '../../../../commerce/domain/order_use_cases.dart';
import '../../../../../core/dependency/injection.dart';
import '../../../../../core/models/seller_order_model.dart' as model;
import 'revenue_state.dart';
import 'package:intl/intl.dart';

class SellerRevenueCubit extends Cubit<SellerRevenueState> {
  final RevenueService _revenueService;
  final OrderUseCases _orders;

  SellerRevenueCubit({
    RevenueService? revenueService,
    OrderUseCases? orders,
  })  : _revenueService = revenueService ?? RevenueService(),
        _orders = orders ?? getIt<OrderUseCases>(),
        super(const SellerRevenueState()) {
    loadRevenue();
  }

  Future<void> loadRevenue() async {
    print('📊 [REVENUE_CUBIT] loadRevenue called');
    emit(state.copyWith(isLoading: true, errorMessage: null));

    try {
      final now = DateTime.now();
      DateTime fromDate;
      DateTime toDate = now;

      switch (state.selectedDateFilter) {
        case DateFilter.today:
          fromDate = DateTime(now.year, now.month, now.day);
          break;
        case DateFilter.week:
          fromDate = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6));
          break;
        case DateFilter.month:
          fromDate = DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29));
          break;
        case DateFilter.year:
          fromDate = DateTime(now.year, 1, 1);
          break;
        case DateFilter.custom:
          fromDate = state.customStartDate ?? now.subtract(const Duration(days: 30));
          toDate = state.customEndDate ?? now;
          break;
      }

      final dateFormatter = DateFormat('yyyy-MM-dd');
      
      // 1. Fetch Revenue Data
      final revenueResult = await _revenueService.getRevenue(
        fromDate: dateFormatter.format(fromDate),
        toDate: dateFormatter.format(toDate),
      );
      print('📊 [REVENUE_CUBIT] Revenue Result: $revenueResult');

      // 2. Fetch Orders Data for real stats (with robust error handling)
      List<model.SellerOrderModel> filteredOrders = [];
      try {
        // First, get stall ID to avoid 404 (needs real stall ID)
        String? maGianHang;
        try {
          final prodResponse = await NhomNguyenLieuService.getSellerProducts(limit: 1);
          if (prodResponse.data.isNotEmpty) {
            maGianHang = prodResponse.data[0]['ma_gian_hang'];
            print('📊 [REVENUE_CUBIT] Found stall ID: $maGianHang');
          }
        } catch (e) {
          print('⚠️ [REVENUE_CUBIT] Could not fetch stall ID: $e');
        }

        final ordersResponse = await _orders.sellerOrders(
          limit: 100,
          stallId: maGianHang,
        );
        final List<model.SellerOrderModel> allOrders = ordersResponse.items;
        
        // Filter orders by date range
        filteredOrders = allOrders.where((order) {
          if (order.thoiGianGiaoHang == null) return false;
          final dayAfterEnd = DateTime(toDate.year, toDate.month, toDate.day + 1);
          return !order.thoiGianGiaoHang!.isBefore(fromDate) &&
              order.thoiGianGiaoHang!.isBefore(dayAfterEnd) &&
              order.tinhTrangDonHang != 'da_huy';
        }).toList();
        print('📊 [REVENUE_CUBIT] Successfully fetched and filtered ${filteredOrders.length} orders');
      } catch (e) {
        print('⚠️ [REVENUE_CUBIT] Warning: Failed to fetch orders for real stats: $e');
        // Proceed with empty orders, but totalRevenue is still valid from revenueResult
      }

      if (revenueResult.containsKey('tong_doanh_thu')) {
        print('📊 [REVENUE_CUBIT] Processing Success Block');
        final totalRevenue = (revenueResult['tong_doanh_thu'] as num).toDouble();
        final details = (revenueResult['chi_tiet'] ?? []) as List<dynamic>;

        final Map<String, double> dailyRevenue = {};
        for (var item in details) {
          final date = item['ngay'] as String;
          final amount = (item['doanh_thu'] as num).toDouble();
          dailyRevenue[date] = amount;
        }

        // Calculate Stats from Orders
        final orderCount = filteredOrders.length;
        final averageOrderValue = orderCount > 0 ? totalRevenue / orderCount : 0.0;
        
        // Calculate Best Selling Products
        final Map<String, _ProductStats> productStatsMap = {};
        for (var order in filteredOrders) {
          for (var item in order.chiTietDonHang) {
            final productId = item.maNguyenLieu;
            final stats = productStatsMap.putIfAbsent(productId, () => _ProductStats(
              name: item.tenNguyenLieu,
              totalAmount: 0,
              orderCount: 0,
              imageUrl: item.hinhAnh,
            ));
            stats.totalAmount += item.thanhTien;
            stats.orderCount += item.soLuong;
            // Update image if we find a better one (though they should be similar)
            if (stats.imageUrl == null && item.hinhAnh != null) {
              stats.imageUrl = item.hinhAnh;
            }
          }
        }

        final bestSellingProducts = productStatsMap.entries.map((e) {
          return BestSellingProduct(
            name: e.value.name,
            imageUrl: e.value.imageUrl ?? 'https://cdn-icons-png.flaticon.com/512/3081/3081840.png',
            orderCount: e.value.orderCount,
            totalAmount: e.value.totalAmount,
            changePercentage: 0,
          );
        }).toList();
        
        bestSellingProducts.sort((a, b) => b.totalAmount.compareTo(a.totalAmount));

        final transactions = filteredOrders.map((order) => Transaction(
          id: order.maDonHang,
          orderId: order.maDonHang,
          status: order.thanhToan?.daThanhToan == true ? BalanceTab.paid : BalanceTab.pending,
          totalValue: order.tongTien,
          serviceFee: 0,
          actualAmount: order.tongTien,
        )).toList();
        double balance(BalanceTab tab) => transactions
            .where((item) => item.status == tab)
            .fold(0.0, (sum, item) => sum + item.totalValue);
        emit(state.copyWith(
          isLoading: false,
          errorMessage: null,
          transactions: transactions,
          pendingBalance: balance(BalanceTab.pending),
          paidBalance: balance(BalanceTab.paid),
          dailyRevenue: dailyRevenue,
          bestSellingProducts: bestSellingProducts.take(5).toList(),
          orderCount: orderCount,
          averageOrderValue: averageOrderValue,
          conversionRate: 2.5, // Hardcoded for now
          revenueChangePercentage: 15.0, // Hardcoded for now
        ));
        print('📊 [REVENUE_CUBIT] State Emitted with real stats');
      } else {
        print('📊 [REVENUE_CUBIT] Entering Error Block');
        emit(state.copyWith(
          isLoading: false,
          errorMessage: revenueResult['message'] ?? 'Không thể tải dữ liệu doanh thu',
        ));
      }
    } catch (e) {
      print('📊 [REVENUE_CUBIT] Catch Block Error: $e');
      emit(state.copyWith(
        isLoading: false,
        errorMessage: e.toString(),
      ));
    }
  }

  void selectBalanceTab(BalanceTab tab) {
    emit(state.copyWith(selectedBalanceTab: tab));
  }

  void selectDateFilter(DateFilter filter) {
    emit(state.copyWith(selectedDateFilter: filter));
    if (filter != DateFilter.custom) {
      loadRevenue();
    }
  }

  void setCustomDateRange(DateTime start, DateTime end) {
    emit(state.copyWith(
      selectedDateFilter: DateFilter.custom,
      customStartDate: start,
      customEndDate: end,
    ));
    loadRevenue();
  }

  void selectChartType(ChartType type) {
    emit(state.copyWith(chartType: type));
  }
}

class _ProductStats {
  String name;
  double totalAmount;
  int orderCount;
  String? imageUrl;

  _ProductStats({
    required this.name,
    required this.totalAmount,
    required this.orderCount,
    this.imageUrl,
  });
}

