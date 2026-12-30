import 'product_model.dart';

/// Line item held in the POS billing cart before checkout.
class CartItemModel {
  const CartItemModel({required this.product, required this.quantity});

  final ProductModel product;
  final int quantity;

  double get lineTotal => product.sellingPrice * quantity;

  CartItemModel copyWith({ProductModel? product, int? quantity}) {
    return CartItemModel(
      product: product ?? this.product,
      quantity: quantity ?? this.quantity,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'productId': product.id,
      'productName': product.displayTitle,
      'quantity': quantity,
      'unitSellingPrice': product.sellingPrice,
      'lineTotal': lineTotal,
    };
  }
}
