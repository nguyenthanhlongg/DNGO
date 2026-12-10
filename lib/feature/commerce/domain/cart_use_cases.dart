import 'cart.dart';
import 'cart_repository.dart';

class CartUseCases {
  const CartUseCases(this._repository);
  final CartRepository _repository;

  Future<CartContents> getCart() => _repository.getCart();

  Future<void> addItem(
    CartSelection item,
    double quantity, {
    String marketId = 'C01',
  }) {
    if (!quantity.isFinite || quantity <= 0) {
      throw ArgumentError('Số lượng sản phẩm phải lớn hơn 0.');
    }
    return _repository.addItem(item, quantity, marketId: marketId);
  }

  Future<void> updateItem(
    CartSelection item,
    int quantity, {
    required String cartId,
  }) => quantity <= 0
      ? removeItem(item, cartId: cartId)
      : _repository.updateItem(item, quantity, cartId: cartId);

  Future<void> removeItem(CartSelection item, {String? cartId}) =>
      _repository.removeItem(item, cartId: cartId);

  Future<CheckoutReceipt> checkout(
    List<CartSelection> items, {
    String? paymentMethod,
    Map<String, String>? recipient,
    String? deliveryAddress,
    String timeSlotId = '1',
  }) {
    if (items.isEmpty) {
      throw ArgumentError('Vui lòng chọn ít nhất một sản phẩm để thanh toán.');
    }
    return _repository.checkout(
      items,
      paymentMethod: paymentMethod,
      recipient: recipient,
      deliveryAddress: deliveryAddress,
      timeSlotId: timeSlotId,
    );
  }
}
