import 'package:flutter_test/flutter_test.dart';
import '../../lib/feature/commerce/domain/cart.dart';
import '../../lib/feature/commerce/domain/cart_repository.dart';
import '../../lib/feature/commerce/domain/cart_use_cases.dart';

class _CartRepository extends Fake implements CartRepository {
  CartSelection? removed;
  List<CartSelection>? checkedOut;

  @override
  Future<void> removeItem(CartSelection item, {String? cartId}) async {
    removed = item;
  }

  @override
  Future<CheckoutReceipt> checkout(
    List<CartSelection> items, {
    String? paymentMethod,
    Map<String, String>? recipient,
    String? deliveryAddress,
    required String timeSlotId,
  }) async {
    checkedOut = items;
    return const CheckoutReceipt(
      orderId: 'DH1001',
      paymentId: 'TT1001',
      total: 220000,
      purchasedCount: 1,
    );
  }
}

void main() {
  const selected = CartSelection(ingredientId: 'NL01', stallId: 'GH01');

  test('Checkout rejects an empty selection before calling the repository', () {
    final repository = _CartRepository();
    final cart = CartUseCases(repository);

    expect(() => cart.checkout([]), throwsArgumentError);
    expect(repository.checkedOut, isNull);
  });

  test(
    'Checkout forwards the selected ingredients and returns the receipt',
    () async {
      final repository = _CartRepository();
      final cart = CartUseCases(repository);

      final receipt = await cart.checkout([selected]);
      expect(repository.checkedOut, [selected]);
      expect(receipt.orderId, 'DH1001');
    },
  );

  test('Setting a quantity to zero removes the line', () async {
    final repository = _CartRepository();
    final cart = CartUseCases(repository);

    await cart.updateItem(selected, 0, cartId: 'CART1');
    expect(repository.removed, selected);
  });
}
