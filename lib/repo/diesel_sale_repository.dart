import 'dart:convert';
import 'package:excaui/constant/api_client_config.dart';
import 'package:excaui/constant/appconfig.dart';
import 'package:excaui/models/diesel_sale_model.dart';
import 'package:http/http.dart' as http;

class DieselSaleRepository {
  final String baseUrl = AppConfigUrl.baseapiV1;

  // Get Sales with Pagination
  Future<DieselSaleResponse> getSales({int page = 1, int limit = 10}) async {
    final url = Uri.parse('$baseUrl/api/diesels/sales?page=$page&limit=$limit');
    final response = await apiClient.get(url);

    if (response.statusCode == 200) {
      return DieselSaleResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to fetch sales: ${response.body}');
    }
  }

  // Create Sale
  Future<DieselSale> createSale(DieselSale sale) async {
    final url = Uri.parse('$baseUrl/api/diesels/sales');
    final response = await apiClient.post(url, body: jsonEncode(sale.toJson()));

    if (response.statusCode == 201) {
      return DieselSale.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create sale: ${response.body}');
    }
  }

  // Update Sale
  Future<DieselSale> updateSale(String id, DieselSale sale) async {
    final url = Uri.parse('$baseUrl/api/diesels/sales/$id');
    final response = await apiClient.put(url, body: jsonEncode(sale.toJson()));

    if (response.statusCode == 200) {
      return DieselSale.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update sale: ${response.body}');
    }
  }

  // Delete Sale
  Future<void> deleteSale(String id) async {
    final url = Uri.parse('$baseUrl/api/diesels/sales/$id');
    final response = await apiClient.delete(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to delete sale: ${response.body}');
    }
  }
}
