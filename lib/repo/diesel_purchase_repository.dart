import 'dart:convert';
import 'package:excaui/constant/api_client_config.dart';
import 'package:excaui/constant/appconfig.dart';
import 'package:http/http.dart' as http;
import 'package:excaui/models/diesel_purchase_model.dart';

class DieselPurchaseRepository {
  final String baseUrl = AppConfigUrl.baseapiV1;

  // Get Purchases with Pagination
  Future<DieselPurchaseResponse> getPurchases({
    int page = 1,
    int limit = 10,
  }) async {
    final url = Uri.parse(
      '$baseUrl/api/diesels/purchases?page=$page&limit=$limit',
    );
    final response = await apiClient.get(url);

    /*  final response = await http.get(
      Uri.parse('$baseUrl/api/diesels/purchases?page=$page&limit=$limit'),
    ); */

    if (response.statusCode == 200) {
      return DieselPurchaseResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to fetch purchases: ${response.body}');
    }
  }

  // Create Purchase
  Future<DieselPurchase> createPurchase(DieselPurchase purchase) async {
    final url = Uri.parse('$baseUrl/api/diesels/purchases');
    final response = await apiClient.post(
      url,
      body: jsonEncode(purchase.toJson()),
    );

    /*  final response = await http.post(
      Uri.parse('$baseUrl/api/diesels/purchases'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(purchase.toJson()),
    ); */

    if (response.statusCode == 201) {
      return DieselPurchase.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create purchase: ${response.body}');
    }
  }

  // Update Purchase
  Future<DieselPurchase> updatePurchase(
    String id,
    DieselPurchase purchase,
  ) async {
    final url = Uri.parse('$baseUrl/api/diesels/purchases/$id');
    final response = await apiClient.put(
      url,
      body: jsonEncode(purchase.toJson()),
    );

    if (response.statusCode == 200) {
      return DieselPurchase.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update purchase: ${response.body}');
    }
  }

  // Delete Purchase
  Future<void> deletePurchase(String id) async {
    final url = Uri.parse('$baseUrl/api/diesels/purchases/$id');
    final response = await apiClient.delete(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to delete purchase: ${response.body}');
    }
  }
}
