import 'dart:convert';
import 'package:excaui/constant/api_client_config.dart';
import 'package:excaui/constant/appconfig.dart';
import 'package:excaui/models/dashboard_model.dart';
import 'package:http/http.dart' as http;

class DashboardRepository {
  final String baseUrl = AppConfigUrl.baseapiV1;

  Future<DashboardResponse> getDashboardSummary() async {
    // final response = await http.get(Uri.parse('$baseUrl/api/dashboard'));
    //print(AppConfigUrl.baseapiV1);
    //print(AppConfigUrl.apiKey);
    final url = Uri.parse('$baseUrl/api/dashboard');
    final response = await apiClient.get(url);
    if (response.statusCode == 200) {
      return DashboardResponse.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to load dashboard data');
    }
  }
}
