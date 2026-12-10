import 'cart.dart';

abstract interface class CartRepository {
  Future<CartContents> getCart();

  Future<void> addItem(
    CartSelection item,
    double quantity, {
    required String marketId,
  });

  Future<void> updateItem(
    CartSelection item,
    int quantity, {
    required String cartId,
  });

  Future<void> removeItem(CartSelection item, {String? cartId});

  Future<CheckoutReceipt> checkout(
    List<CartSelection> items, {
    String? paymentMethod,
    Map<String, String>? recipient,
    String? deliveryAddress,
    required String timeSlotId,
  });
}
