// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
//
// import '../../controller/order_history_controller.dart';
//
// class OrderHistoryPage extends StatefulWidget {
//   const OrderHistoryPage({super.key});
//
//   @override
//   State<OrderHistoryPage> createState() => _OrderHistoryPageState();
// }
//
// class _OrderHistoryPageState extends State<OrderHistoryPage> {
//   final OrderHistoryController controller = Get.put(OrderHistoryController());
//
//   @override
//   void initState() {
//     super.initState();
//     controller.loadLastOrder(); // 🔥 Only this
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Order Details")),
//
//       body: Obx(() {
//         if (controller.isLoading.value) {
//           return const Center(child: CircularProgressIndicator());
//         }
//
//         final order = controller.order.value;
//
//         if (order == null) {
//           return const Center(child: Text("No Order Found"));
//         }
//
//         return ListView(
//           padding: const EdgeInsets.all(16),
//           children: [
//             Text(
//               "Order ID: ${order.orderNumber}",
//               style: const TextStyle(fontWeight: FontWeight.bold),
//             ),
//             const SizedBox(height: 10),
//
//             ...order.items.map(
//               (item) => Card(
//                 child: ListTile(
//                   title: Text(item.productName),
//                   subtitle: Text("Qty: ${item.quantity}"),
//                   trailing: Text("₹${item.subtotal}"),
//                 ),
//               ),
//             ),
//
//             const Divider(),
//             Text(
//               "Total: ₹${order.finalAmount}",
//               style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//           ],
//         );
//       }),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/order_history_controller.dart';
import '../../theme/app_colors.dart';

class OrderHistoryPage extends StatefulWidget {
  const OrderHistoryPage({super.key});

  @override
  State<OrderHistoryPage> createState() => _OrderHistoryPageState();
}

class _OrderHistoryPageState extends State<OrderHistoryPage> {
  final OrderHistoryController controller = Get.put(OrderHistoryController());

  @override
  void initState() {
    super.initState();
    controller.loadLastOrder();
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "Pending":
        return Colors.orange;
      case "Delivered":
        return Colors.green;
      case "Cancelled":
        return Colors.red;
      default:
        return kMutedYellow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kCardLight,
      appBar: AppBar(
        title: const Text("Order Details"),
        backgroundColor: kPrimaryYellow,
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final order = controller.order.value;

        if (order == null) {
          return const Center(child: Text("No Order Found"));
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            /// 🔵 ORDER SUMMARY CARD
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Order ID: ${order.orderNumber}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),

                  /// Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: getStatusColor(
                        order.orderStatus,
                      ).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      order.orderStatus,
                      style: TextStyle(
                        color: getStatusColor(order.orderStatus),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),
                  Text("Payment: ${order.paymentStatus}"),
                  const SizedBox(height: 5),
                  Text("Address: ${order.shippingAddress}"),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 🛍 PRODUCT LIST
            const Text(
              "Items",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),

            ...order.items.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      height: 60,
                      width: 60,
                      decoration: BoxDecoration(
                        color: kSoftYellow.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.shopping_bag,
                        color: kPrimaryYellow,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.productName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 4),
                          Text("Qty: ${item.quantity}"),
                        ],
                      ),
                    ),
                    Text(
                      "₹${item.subtotal}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 20),

            /// 💰 PRICE SUMMARY
            // Container(
            //   padding: const EdgeInsets.all(16),
            //   decoration: BoxDecoration(
            //     color: Colors.white,
            //     borderRadius: BorderRadius.circular(14),
            //     boxShadow: [
            //       BoxShadow(
            //         color: Colors.black.withOpacity(0.05),
            //         blurRadius: 6,
            //       ),
            //     ],
            //   ),
            //   child: Column(
            //     children: [
            //       priceRow("Total Amount", order.totalAmount),
            //       priceRow("Discount", order.discountAmount),
            //       priceRow("Shipping", order.shippingCharge),
            //       const Divider(),
            //       priceRow("Final Amount", order.finalAmount, isBold: true),
            //     ],
            //   ),
            // ),
          ],
        );
      }),
    );
  }

  Widget priceRow(String title, double amount, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            "₹$amount",
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}
