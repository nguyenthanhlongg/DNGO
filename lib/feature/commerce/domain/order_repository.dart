import '../../../core/models/buyer_order_model.dart' as buyer;
import '../../../core/models/seller_order_model.dart' as seller;

abstract interface class OrderRepository {
  Future<buyer.OrderListResponse> buyerOrders({
    required int page,
    required int limit,
  });
  Future<buyer.OrderDetailResponse> buyerOrder(String orderId);
  Future<buyer.CancelOrderResponse> cancel(
    String orderId, {
    required String reason,
  });

  Future<seller.SellerOrdersResponse> sellerOrders({
    required int page,
    required int limit,
    String? status,
    String? stallId,
  });
  Future<seller.ConfirmOrderResponse> confirm(String orderId);
  Future<seller.RejectionReasonsResponse> rejectionReasons();
  Future<seller.RejectOrderResponse> reject(
    String orderId, {
    required String reasonCode,
  });
}
