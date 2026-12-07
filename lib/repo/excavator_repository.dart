import 'dart:convert';
import 'package:excaui/constant/api_client_config.dart';
import 'package:excaui/constant/appconfig.dart';
import 'package:http/http.dart' as http;
import 'package:excaui/models/excavator_res_model.dart';

class ExcavatorRepository {
  final String baseUrl = AppConfigUrl.baseapiV1;

  Future<ExcavatorResModel> getDailyRecords({
    int page = 1,
    int limit = 10,
  }) async {
    final response = await apiClient.get(
      Uri.parse('$baseUrl/api/excavators?page=$page&limit=$limit'),
    );
    if (response.statusCode == 200) {
      return ExcavatorResModel.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load excavator records');
    }
  }

  Future<void> createRecord(ExcavatorDailyRecord record) async {
    final url = Uri.parse('$baseUrl/api/excavators');
    final response = await apiClient.post(
      url,
      body: json.encode(record.toJson()),
    );

    if (response.statusCode != 201 && response.statusCode != 200) {
      throw Exception('Failed to create record');
    }
  }

  Future<void> updateRecord(String id, ExcavatorDailyRecord record) async {
    final url = Uri.parse('$baseUrl/api/excavators/$id');
    final response = await apiClient.put(
      url,
      body: jsonEncode(record.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update record');
    }
  }

  /// 💰 ရငွေထပ်ဖြည့်မည် (Payment History)
  /// PATCH /api/excavators/:id/payment — နောက်ဆုံးပေးငွေကို
  /// အရင် received_amount နှင့် ပေါင်းပြီး history ထဲ မှတ်မည်
  Future<void> addPayment(String id, num amount, {String remark = ''}) async {
    final url = Uri.parse('$baseUrl/api/excavators/$id/payment');
    final response = await apiClient.patch(
      url,
      body: jsonEncode({'amount': amount, 'remark': remark}),
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to add payment');
    }
  }

  Future<void> deleteRecord(String id) async {
    final url = Uri.parse('$baseUrl/api/excavators/$id');
    // apiClient သုံးမှ x-secret-key header ပါမည် (raw http.delete ဖြစ်နေလျှင် 403 ဖြစ်မည်)
    final response = await apiClient.delete(url);
    if (response.statusCode != 200) {
      throw Exception('Failed to delete record');
    }
  }
}
