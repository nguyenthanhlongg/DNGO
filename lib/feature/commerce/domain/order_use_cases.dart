import '../../../core/models/buyer_order_model.dart' as buyer;
import '../../../core/models/seller_order_model.dart' as seller;
import 'order_repository.dart';

class OrderUseCases {
  const OrderUseCases(this._repository);
  final OrderRepository _repository;

  Future<buyer.OrderListResponse> buyerOrders({int page = 1, int limit = 12}) =>
      _repository.buyerOrders(page: page, limit: limit);

  Future<buyer.OrderDetailResponse> buyerOrder(String orderId) =>
      _repository.buyerOrder(orderId);

  Future<buyer.CancelOrderResponse> cancel(
    String orderId, {
    String reason = '',
  }) => _repository.cancel(orderId, reason: reason);

  Future<seller.SellerOrdersResponse> sellerOrders({
    int page = 1,
    int limit = 10,
    String? status,
    String? stallId,
  }) => _repository.sellerOrders(
    page: page,
    limit: limit,
    status: status,
    stallId: stallId,
  );

  Future<seller.ConfirmOrderResponse> confirm(String orderId) =>
      _repository.confirm(orderId);

  Future<seller.RejectionReasonsResponse> rejectionReasons() =>
      _repository.rejectionReasons();

  Future<seller.RejectOrderResponse> reject(
    String orderId, {
    required String reasonCode,
  }) => _repository.reject(orderId, reasonCode: reasonCode);
}
