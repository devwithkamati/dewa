import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/order_model.dart';
import '../service/order_service.dart';

class OrderHistoryController extends GetxController {
  var isLoading = false.obs;
  var order = Rxn<OrderModel>();

  // 🔥 Service instance banao
  final OrderService _service = OrderService();

  Future<void> loadLastOrder() async {
    try {
      isLoading.value = true;

      final prefs = await SharedPreferences.getInstance();
      final orderNumber = prefs.getString("lastOrderNumber");

      if (orderNumber == null || orderNumber.isEmpty) {
        print("No stored order number");
        return;
      }

      // ✅ Correct call
      final result = await OrderService.getOrderByNumber(orderNumber);

      if (result != null) {
        order.value = result;
        print("Order Loaded Successfully");
      } else {
        print("Order Not Found");
      }
    } catch (e) {
      print("Controller Error: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
