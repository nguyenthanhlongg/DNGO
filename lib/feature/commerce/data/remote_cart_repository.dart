import '../../../core/services/cart_api_service.dart';
import '../../../core/services/nguyen_lieu_service.dart';
import '../domain/cart.dart';
import '../domain/cart_repository.dart';

class RemoteCartRepository implements CartRepository {
  const RemoteCartRepository(this._api, this._ingredients);

  final CartApiService _api;
  final NguyenLieuService _ingredients;

  @override
  Future<CartContents> getCart() async {
    final response = await _api.getCart();
    final lines = await Future.wait(
      response.items.map((item) async {
        var image = item.hinhAnh ?? '';
        if (image.isEmpty) {
          try {
            final detail = await _ingredients.getNguyenLieuDetail(
              item.maNguyenLieu,
            );
            image = detail.data.hinhAnh ?? '';
          } catch (_) {
            // An unavailable image does not prevent the cart from loading.
          }
        }
        return CartLine(
          selection: CartSelection(
            ingredientId: item.maNguyenLieu,
            stallId: item.maGianHang,
          ),
          name: item.tenNguyenLieu,
          shopName: item.tenGianHang,
          unitPrice: item.giaCuoi,
          quantity: item.soLuong,
          image: image,
        );
      }),
    );
    return CartContents(
      id: response.cart.maDonHang,
      total: response.cart.tongTien,
      lines: List.unmodifiable(lines),
    );
  }

  @override
  Future<void> addItem(
    CartSelection item,
    double quantity, {
    required String marketId,
  }) async {
    final result = await _api.addToCart(
      maNguyenLieu: item.ingredientId,
      maGianHang: item.stallId,
      soLuong: quantity,
      maCho: marketId,
    );
    if (!result.success) {
      throw StateError(result.message ?? 'Không thể thêm sản phẩm.');
    }
  }

  @override
  Future<void> updateItem(
    CartSelection item,
    int quantity, {
    required String cartId,
  }) => _api.updateCartItem(
    ingredientId: item.ingredientId,
    stallId: item.stallId,
    cartId: cartId,
    quantity: quantity,
  );

  @override
  Future<void> removeItem(CartSelection item, {String? cartId}) async {
    final result = await _api.deleteCartItem(
      maNguyenLieu: item.ingredientId,
      maGianHang: item.stallId,
      cartId: cartId,
    );
    if (!result.success) {
      throw StateError(result.message ?? 'Không thể xóa sản phẩm.');
    }
  }

  @override
  Future<CheckoutReceipt> checkout(
    List<CartSelection> items, {
    String? paymentMethod,
    Map<String, String>? recipient,
    String? deliveryAddress,
    required String timeSlotId,
  }) async {
    final result = await _api.checkout(
      selectedItems: items
          .map(
            (item) => {
              'ingredient_id': item.ingredientId,
              'stall_id': item.stallId,
            },
          )
          .toList(),
      paymentMethod: paymentMethod,
      recipient: recipient,
      deliveryAddress: deliveryAddress,
      timeSlotId: timeSlotId,
    );
    if (!result.success || result.maDonHang.isEmpty) {
      throw StateError('Không nhận được mã đơn hàng.');
    }
    return CheckoutReceipt(
      orderId: result.maDonHang,
      paymentId: result.maThanhToan,
      total: result.tongTien,
      purchasedCount: result.itemsCheckout,
    );
  }
}
