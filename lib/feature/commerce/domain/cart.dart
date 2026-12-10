class CartSelection {
  const CartSelection({required this.ingredientId, required this.stallId});

  final String ingredientId;
  final String stallId;
}

class CartLine {
  const CartLine({
    required this.selection,
    required this.name,
    required this.shopName,
    required this.unitPrice,
    required this.quantity,
    required this.image,
  });

  final CartSelection selection;
  final String name;
  final String shopName;
  final double unitPrice;
  final int quantity;
  final String image;
}

class CartContents {
  const CartContents({
    required this.id,
    required this.total,
    required this.lines,
  });

  final String id;
  final double total;
  final List<CartLine> lines;
}

class CheckoutReceipt {
  const CheckoutReceipt({
    required this.orderId,
    required this.paymentId,
    required this.total,
    required this.purchasedCount,
  });

  final String orderId;
  final String paymentId;
  final double total;
  final int purchasedCount;
}
