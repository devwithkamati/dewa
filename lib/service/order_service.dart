import 'dart:convert';

import 'package:http/http.dart' as http;

import '../api.dart/api_constants.dart';
import '../models/order_model.dart';

class OrderService {
  // 🔥 POST ORDER
  static Future<String?> createOrder(Map<String, dynamic> body) async {
    final url = Uri.parse(ApiConstants.baseUrl + ApiConstants.createOrder);
    print("url is $Uri");

    final response = await http.post(
      url,
      headers: ApiConstants.jsonHeaders,
      body: jsonEncode(body),
    );

    print("POST RESPONSE: ${response.body}");
    print("Response code:${response.statusCode}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['status'] == true) {
        return data['order_number']; // ✅ RETURN STRING
      }
    }

    return null;
  }

  // 🔥 GET ORDER
  static Future<OrderModel?> getOrderByNumber(String orderNumber) async {
    final url = Uri.parse(
      "${ApiConstants.baseUrl}${ApiConstants.getOrderByNumber}?orderNumber=$orderNumber",
    );

    print("Calling API: $url");

    final response = await http.get(url, headers: ApiConstants.jsonHeaders);

    print("Status Code: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data['status'] == true && data['order'] != null) {
        return OrderModel.fromJson(data['order']); // ✅ Correct
      } else {
        print("Order not found in response");
      }
    } else {
      print("Server error: ${response.statusCode}");
    }

    return null;
  }
}
