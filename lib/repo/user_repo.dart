import 'dart:convert';
import 'package:excaui/constant/api_client_config.dart';
import 'package:excaui/constant/appconfig.dart';
import 'package:excaui/models/user_model.dart';
import 'package:http/http.dart' as http;

class UserRepository {
  final String baseUrl = "${AppConfigUrl.baseapiV1}/api";

  // API Error Body မှ "message" field ကို ထုတ်ယူမည်
  String? _extractErrorMessage(String body) {
    try {
      final Map<String, dynamic> data = json.decode(body);
      if (data['message'] != null) return data['message'].toString();
    } catch (_) {
      // JSON မဟုတ်ပါက null ပြန်မည်
    }
    return null;
  }

  Future<User> register({
    required String username,
    required String password,
    required String name,
    String role = 'owner', // 'owner' (စက်ပိုင်ရှင်) / 'renter' (စက်ငှားသူ)
  }) async {
    try {
      final url = Uri.parse('$baseUrl/users/register');
      final response = await apiClient.post(
        url,
        body: json.encode({
          'username': username,
          'password': password,
          'name': name,
          'role': role,
        }),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        // API မှပြန်ပေးသော User Data ကို Model အဖြစ်ပြောင်း၍ ပြန်ပေးမည်
        return User.fromJson(data['user'] ?? data);
      } else {
        // API မှ ပြန်ပေးသော Error Message ကို ဖတ်၍ ပြန်ပေးမည်
        throw Exception(_extractErrorMessage(response.body) ??
            'အကောင့်အသစ်ဖွင့်ရာတွင် အမှားအယွင်း ဖြစ်နေပါသည်');
      }
    } catch (e) {
      throw Exception('Error registering user: $e');
    }
  }

  // --- Login ဝင်ရန် ---
  Future<User> login({
    required String username,
    required String password,
  }) async {
    try {
      final url = Uri.parse('$baseUrl/users/login');
      final response = await apiClient.post(
        url,
        body: json.encode({'username': username, 'password': password}),
      );
      /* final response = await http.post(
        Uri.parse('$baseUrl/users/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'username': username, 'password': password}),
      ); */

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        // တကယ်လို့ Token ပါလာရင် ဒီနေရာမှာ Shared Preferences နဲ့ သိမ်းနိုင်ပါတယ်
        // ဥပမာ: String token = data['token'];

        return User.fromJson(data['user'] ?? data);
      } else {
        // 404/400 ဖြစ်လျှင် API ၏ message ကို ဖော်ပြမည်
        throw Exception(_extractErrorMessage(response.body) ??
            'Invalid username or password');
      }
    } catch (e) {
      throw Exception('Error logging in: $e');
    }
  }

  // User Data ကို API မှ လှမ်းယူမည့် Function
  Future<User> getUser(String userId) async {
    try {
      final response = await apiClient.get(Uri.parse('$baseUrl/users/$userId'));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return User.fromJson(data);
      } else {
        throw Exception('Failed to load user');
      }
    } catch (e) {
      throw Exception('Error fetching user: $e');
    }
  }

  // 🔐 Admin — User list အားလုံး (GET /api/users)
  Future<List<User>> getUsers() async {
    try {
      final response = await apiClient.get(Uri.parse('$baseUrl/users'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((e) => User.fromJson(e)).toList();
      } else {
        throw Exception(_extractErrorMessage(response.body) ??
            'User list ကို ရယူမရပါ');
      }
    } catch (e) {
      throw Exception('Error fetching users: $e');
    }
  }

  // 🔐 Admin — အကောင့်ခွင့်ပြု/ငြင်းပယ် (PATCH /api/users/:id/status)
  Future<User> setUserStatus({
    required String userId,
    required String status, // 'approved' / 'rejected' / 'pending'
  }) async {
    try {
      final url = Uri.parse('$baseUrl/users/$userId/status');
      final response = await apiClient.patch(
        url,
        body: json.encode({'status': status}),
      );
      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        return User.fromJson(data);
      } else {
        throw Exception(_extractErrorMessage(response.body) ??
            'အကောင့်အခြေအနေ ပြောင်းလဲ၍ မရပါ');
      }
    } catch (e) {
      throw Exception('Error setting user status: $e');
    }
  }
}
