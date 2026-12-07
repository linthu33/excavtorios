// ============================================================
// 📌 Dropdown Repository — MongoDB dropdown CRUD API
// GET    /api/dropdowns
// GET    /api/dropdowns/:category
// GET    /api/dropdowns/:category/:id
// POST   /api/dropdowns/:category
// PUT    /api/dropdowns/:category/:id
// DELETE /api/dropdowns/:category/:id
// ============================================================
import 'dart:convert';

import 'package:excaui/constant/api_client_config.dart';
import 'package:excaui/constant/appconfig.dart';
import 'package:excaui/models/dropdown_option_model.dart';

class DropdownRepository {
  final String baseUrl = '${AppConfigUrl.baseapiV1}/api/dropdowns';

  String? _errorMessage(String body) {
    try {
      final decoded = json.decode(body);
      if (decoded is Map) {
        final msg = decoded['message'] ?? decoded['error'];
        if (msg != null) return msg.toString();
      }
    } catch (_) {}
    return null;
  }

  Future<T> _request<T>(
    Future<T> Function() call,
    String fallback,
  ) async {
    try {
      return await call();
    } catch (e) {
      throw Exception('$fallback: $e');
    }
  }

  // အားလုံး category အလိုက် ရယူမည်
  Future<DropdownOptions> fetchAll() async {
    return _request(() async {
      final response = await apiClient.get(Uri.parse(baseUrl));
      if (response.statusCode == 200) {
        return DropdownOptions.fromJson(
          json.decode(response.body) as Map<String, dynamic>,
        );
      }
      throw Exception(
        _errorMessage(response.body) ?? 'Dropdown data ယူရာတွင် အမှားဖြစ်ပါသည်',
      );
    }, 'Error fetching dropdowns');
  }

  // category တစ်ခု၏ စာရင်း
  Future<List<DropdownOption>> fetchCategory(String category) async {
    return _request(() async {
      final response = await apiClient.get(Uri.parse('$baseUrl/$category'));
      if (response.statusCode == 200) {
        return DropdownOptions.fromCategoryJson(
          category,
          json.decode(response.body) as Map<String, dynamic>,
        ).byCategory(category);
      }
      throw Exception(
        _errorMessage(response.body) ?? 'Dropdown စာရင်း ယူရာတွင် အမှားဖြစ်ပါသည်',
      );
    }, 'Error fetching dropdown category');
  }

  Future<DropdownOption> createOption(
    String category, {
    required String name,
    String code = '',
    int sortOrder = 0,
  }) async {
    return _request(() async {
      final response = await apiClient.post(
        Uri.parse('$baseUrl/$category'),
        body: json.encode({
          'name': name,
          'code': code,
          'sort_order': sortOrder,
          'is_active': true,
        }),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        return DropdownOption.fromJson(
          (decoded['data'] ?? decoded) as Map<String, dynamic>,
          category,
        );
      }
      throw Exception(
        _errorMessage(response.body) ?? 'Dropdown အသစ်ထည့်ရာတွင် အမှားဖြစ်ပါသည်',
      );
    }, 'Error creating dropdown option');
  }

  Future<DropdownOption> updateOption(
    String category,
    String id, {
    required String name,
    required String code,
    required int sortOrder,
    bool isActive = true,
  }) async {
    return _request(() async {
      final response = await apiClient.put(
        Uri.parse('$baseUrl/$category/$id'),
        body: json.encode({
          'name': name,
          'code': code,
          'sort_order': sortOrder,
          'is_active': isActive,
        }),
      );
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        return DropdownOption.fromJson(
          (decoded['data'] ?? decoded) as Map<String, dynamic>,
          category,
        );
      }
      throw Exception(
        _errorMessage(response.body) ?? 'Dropdown ပြင်ဆင်ရာတွင် အမှားဖြစ်ပါသည်',
      );
    }, 'Error updating dropdown option');
  }

  Future<void> deleteOption(String category, String id) async {
    return _request(() async {
      final response = await apiClient.delete(
        Uri.parse('$baseUrl/$category/$id'),
      );
      if (response.statusCode == 200 || response.statusCode == 204) return;
      throw Exception(
        _errorMessage(response.body) ?? 'Dropdown ဖျက်ရာတွင် အမှားဖြစ်ပါသည်',
      );
    }, 'Error deleting dropdown option');
  }
}
