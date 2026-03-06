class OrderModel {
  final int id;
  final String orderNumber;
  final double finalAmount;
  final String orderStatus;
  final List<OrderItem> items;

  OrderModel({
    required this.id,
    required this.orderNumber,
    required this.finalAmount,
    required this.orderStatus,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    print("Parsing Order: ${json['order_number']}");

    List<OrderItem> itemList = List<OrderItem>.from(
      json['Items'].map((x) {
        print("Item: ${x['product_name']}");
        return OrderItem.fromJson(x);
      }),
    );

    return OrderModel(
      id: json['id'],
      orderNumber: json['order_number'],
      finalAmount: json['final_amount'].toDouble(),
      orderStatus: json['order_status'],
      items: itemList,
    );
  }
}

class OrderItem {
  final int productId;
  final String productName;
  final int quantity;
  final double subtotal;

  OrderItem({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      productId: json['product_id'],
      productName: json['product_name'],
      quantity: json['quantity'],
      subtotal: json['subtotal'].toDouble(),
    );
  }
}
