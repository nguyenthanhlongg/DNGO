import '../../../core/models/buyer_order_model.dart' as buyer;
import '../../../core/models/seller_order_model.dart' as seller;
import '../../../core/services/order_service.dart';
import '../../../core/services/seller_order_service.dart';
import '../domain/order_repository.dart';

class RemoteOrderRepository implements OrderRepository {
  const RemoteOrderRepository(this._buyer, this._seller);
  final OrderService _buyer;
  final SellerOrderService _seller;

  @override
  Future<buyer.OrderListResponse> buyerOrders({
    required int page,
    required int limit,
  }) => _buyer.getOrders(page: page, limit: limit);

  @override
  Future<buyer.OrderDetailResponse> buyerOrder(String orderId) =>
      _buyer.getOrderDetail(orderId);

  @override
  Future<buyer.CancelOrderResponse> cancel(
    String orderId, {
    required String reason,
  }) => _buyer.cancelOrder(orderId, reason: reason);

  @override
  Future<seller.SellerOrdersResponse> sellerOrders({
    required int page,
    required int limit,
    String? status,
    String? stallId,
  }) => _seller.getOrders(
    page: page,
    limit: limit,
    status: status,
    maGianHang: stallId,
  );

  @override
  Future<seller.ConfirmOrderResponse> confirm(String orderId) =>
      _seller.confirmOrder(orderId);

  @override
  Future<seller.RejectionReasonsResponse> rejectionReasons() =>
      _seller.getRejectionReasons();

  @override
  Future<seller.RejectOrderResponse> reject(
    String orderId, {
    required String reasonCode,
  }) => _seller.rejectOrder(orderId, reasonCode: reasonCode);
}
