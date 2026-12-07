import 'package:excaui/constant/app_session.dart';
import 'package:excaui/constant/appconfig.dart';
import 'package:http/http.dart' as http;

class ApiClientConfig extends http.BaseClient {
  final http.Client _httpClient = http.Client();

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    request.headers['Content-Type'] = 'application/json';
    request.headers['x-secret-key'] = AppConfigUrl.apiKey;
    request.headers['x-api-version'] = '1';
    // 🔐 Owner Data Isolation — login ဝင်ထားပါက user id ကို ပို့မည်
    // (backend ကဤ header ဖြင့် owner အလိုက် data ဖြတ်ပေးမည်)
    if (AppSession.userId != null && AppSession.userId!.isNotEmpty) {
      request.headers['x-user-id'] = AppSession.userId!;
    }

    return _httpClient.send(request);
  }
}

// 💡 Global Instance အဖြစ် ကြေညာလိုက်ပါ
final apiClient = ApiClientConfig();
