import 'dart:convert';
import 'package:excaui/constant/api_client_config.dart';
import 'package:excaui/constant/appconfig.dart';
import 'package:excaui/models/prebind_res_model.dart';
import 'package:http/http.dart' as http;

class PrebindRepo {
  // သင့်ရဲ့ အမှန်တကယ် API URL ကို ဒီမှာထည့်ပါ
  final String apiUrl = "${AppConfigUrl.baseapiV1}/api/prebind";

  Future<PrebindResponse> fetchData() async {
    final response = await apiClient.get(Uri.parse(apiUrl));

    if (response.statusCode == 200) {
      // JSON ကို Dart Map အဖြစ် အရင်ပြောင်း
      final Map<String, dynamic> jsonMap = json.decode(response.body);

      // Dart Map ကို Dart Object(Model) အဖြစ်ပြောင်းပြီး Return ပြန်ပေးပါမယ်
      return PrebindResponse.fromJson(jsonMap);
    } else {
      // Status code 200 မဟုတ်ရင် Exception ပစ်ထုတ်ပါမယ် (Cubit ဘက်က Catch ဖမ်းနိုင်ရန်)
      throw Exception('Server Error: ${response.statusCode}');
    }
  }
}
