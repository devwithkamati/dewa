import 'package:Dewa/ecommerce/widgets/item_detail_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/Auth_Controller.dart';
import '../../controller/category_product_controller.dart';
import '../../controller/order_controller.dart';
import '../../models/category_product_model.dart';
import '../../models/order_model.dart';
import 'OderSummary.dart';

class CartPage extends StatelessWidget {
  CartPage({super.key});
  final CategoryProductController productController =
      Get.find<CategoryProductController>();
  final authController = Get.find<AuthController>();
  final OrderController orderController = Get.isRegistered<OrderController>()
      ? Get.find<OrderController>()
      : Get.put(OrderController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),

      // ================= APP BAR =================
      appBar: AppBar(
        title: const Text(
          "My Cart",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white, // ✅ Title white
          ),
        ),
        backgroundColor: const Color(0xFF6B46C1),
        centerTitle: true,
        iconTheme: const IconThemeData(
          color: Colors.white, // ✅ Back icon white
        ),
      ),

      // ================= BODY =================
      body: Obx(() {
        final cartItems = productController.cartItems;

        if (cartItems.isEmpty) {
          return _emptyCart();
        }

        return Column(
          children: [
            // CART LIST
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: cartItems.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final product = cartItems[index];
                  return _CartItemCard(
                    product: product,
                    onRemove: () {
                      productController.removeFromCart(product);
                      Get.snackbar(
                        'Removed',
                        '${product.productName} removed from cart',
                        snackPosition: SnackPosition.BOTTOM,
                        duration: const Duration(seconds: 1),
                      );
                    },
                  );
                },
              ),
            ),

            // ================= BOTTOM SUMMARY =================
            Obx(() {
              final totalAmount = cartItems.fold(
                0.0,
                (sum, item) => sum + (item.afterDiscount * item.qty),
              );
              final itemCount = cartItems.fold(
                0,
                (sum, item) => sum + item.qty,
              );

              return Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Total ($itemCount ${itemCount == 1 ? 'item' : 'items'})",
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          "₹${totalAmount.toStringAsFixed(0)}",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFB641B),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      // onPressed: () async {
                      //
                      //   final orderController = Get.put(OrderController());
                      //   final productController = Get.find<CategoryProductController>();
                      //
                      //   final cartItems = productController.cartItems;
                      //
                      //   if (cartItems.isEmpty) {
                      //     Get.snackbar("Cart", "Your cart is empty");
                      //     return;
                      //   }
                      //
                      //   double total = cartItems.fold(
                      //       0.0, (sum, item) => sum + (item.afterDiscount * item.qty));
                      //
                      //   double discount = total * 0.1;
                      //   double delivery = total > 499 ? 0 : 40;
                      //   double finalAmount = total - discount + delivery;
                      //
                      //   final body = {
                      //      "user_id": authController.userId.value,
                      //
                      //     "total_amount": total,
                      //     "discount_amount": discount,
                      //     "tax_amount": 0,
                      //     "shipping_charge": delivery,
                      //     "final_amount": finalAmount,
                      //     "payment_method": "Online",
                      //     "shipping_address": "Anna Nagar West",
                      //     "city": "Chennai",
                      //     "state": "Tamil Nadu",
                      //     "pincode": "600040",
                      //     "contact_number": authController.mobileNo.value,
                      //     "Items": cartItems.map((item) => {
                      //       "ProductId": item.id,
                      //       "product_name": item.productName,
                      //       "price": item.afterDiscount,
                      //       "quantity": item.qty,
                      //       "subtotal": item.afterDiscount * item.qty,
                      //     }).toList(),
                      //   };
                      //
                      //   final createdOrder = await orderController.placeOrder(body);
                      //
                      //   if (createdOrder != null) {
                      //     Get.to(() => OrderSummary());
                      //   }
                      // },
                      onPressed: () {
                        final cartItems = productController.cartItems;

                        if (cartItems.isEmpty) {
                          Get.snackbar("Cart", "Your cart is empty");
                          return;
                        }

                        double total = cartItems.fold(
                          0.0,
                          (sum, item) => sum + (item.afterDiscount * item.qty),
                        );

                        double discount = total * 0.1;
                        double delivery = total > 499 ? 0 : 40;
                        double finalAmount = total - discount + delivery;

                        orderController.setTempOrder(
                          total: total,
                          discount: discount,
                          tax: 0,
                          shipping: delivery,
                          finalAmount: finalAmount,
                          items: cartItems
                              .map(
                                (e) => OrderItemModel(
                                  productId:
                                      int.tryParse(e.productId.toString()) ?? 0,

                                  // productId: e.productId,   // must be STRING like "Product_ID6790"
                                  productName: e.productName,
                                  price: e.afterDiscount,
                                  quantity: e.qty,
                                  subtotal: e.afterDiscount * e.qty,
                                ),
                              )
                              .toList(),
                        );

                        print("Temp order set successfully");

                        Get.to(() => OrderSummary());
                      },
                      child: const Text(
                        "PLACE ORDER",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        );
      }),
    );
  }

  // ================= EMPTY CART =================
  Widget _emptyCart() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 80,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          const Text(
            "Your cart is empty",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Add items to start shopping",
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

// ================= CART ITEM CARD =================

class _CartItemCard extends StatelessWidget {
  final CategoryProduct product;
  final VoidCallback onRemove;

  const _CartItemCard({required this.product, required this.onRemove});
  @override
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8),
        ],
      ),
      child: Row(
        children: [
          /// 👇 CLICKABLE AREA (Image + Details)
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                Get.to(
                  () => ItemDetailPage(productId: product.productId.toString()),
                );
              },
              child: Row(
                children: [
                  // IMAGE
                  ClipRRect(
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.circular(14),
                    ),
                    child: Image.network(
                      product.fullImageUrl,
                      height: 100,
                      width: 90,
                      fit: BoxFit.cover,
                    ),
                  ),

                  const SizedBox(width: 12),

                  // DETAILS
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.productName,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "₹${product.afterDiscount}",
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF6B46C1),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              if (product.selectedSize != null)
                                _badge("Size: ${product.selectedSize}"),
                              const SizedBox(width: 8),
                              _badge("QTY: ${product.qty}"),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// 👇 QUANTITY SECTION (NOT NAVIGATING)
          Padding(
            padding: const EdgeInsets.only(right: 12, left: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    _qtyButton(Icons.remove, () {
                      Get.find<CategoryProductController>().decreaseQty(
                        product,
                      );
                    }),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        product.qty.toString(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _qtyButton(Icons.add, () {
                      Get.find<CategoryProductController>().increaseQty(
                        product,
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  "₹${(product.afterDiscount * product.qty).toStringAsFixed(0)}",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 30,
        width: 30,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }

  Widget _badge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          color: Color(0xFF374151),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
