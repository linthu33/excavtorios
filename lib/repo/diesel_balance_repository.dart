import 'dart:convert';
import 'package:excaui/constant/api_client_config.dart';
import 'package:excaui/constant/appconfig.dart';
import 'package:http/http.dart' as http;
import 'package:excaui/models/diesel_balance_model.dart';

class DieselBalanceRepository {
  final String baseUrl = AppConfigUrl.baseapiV1;

  // Constructor တွင် Parameter မလိုအပ်တော့ပါ
  DieselBalanceRepository();

  // Get Balances with Pagination
  Future<DieselBalanceResponse> getBalances({
    int page = 1,
    int limit = 10,
  }) async {
    final url = Uri.parse(
      '$baseUrl/api/diesels/balances?page=$page&limit=$limit',
    );
    final response = await apiClient.get(url);

    if (response.statusCode == 200) {
      return DieselBalanceResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to fetch balances: ${response.body}');
    }
  }

  // Create Balance
  Future<DieselBalance> createBalance(DieselBalance balance) async {
    final url = Uri.parse('$baseUrl/api/diesels/balances');
    final response = await apiClient.post(
      url,
      body: jsonEncode(balance.toJson()),
    );
    /*  final response = await http.post(
      Uri.parse('$baseUrl/api/diesels/balances'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(balance.toJson()),
    ); */

    if (response.statusCode == 201) {
      return DieselBalance.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to create balance: ${response.body}');
    }
  }

  // Update Balance
  Future<DieselBalance> updateBalance(String id, DieselBalance balance) async {
    final url = Uri.parse('$baseUrl/api/diesels/balances/$id');
    final response = await apiClient.put(
      url,
      body: jsonEncode(balance.toJson()),
    );

    if (response.statusCode == 200) {
      return DieselBalance.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to update balance: ${response.body}');
    }
  }

  // Delete Balance
  Future<void> deleteBalance(String id) async {
    final url = Uri.parse('$baseUrl/api/diesels/balances/$id');
    final response = await apiClient.delete(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to delete balance: ${response.body}');
    }
  }
}
