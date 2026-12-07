import 'dart:convert';
import 'package:excaui/constant/api_client_config.dart';
import 'package:excaui/constant/appconfig.dart';
import 'package:excaui/models/rental_models.dart';

/// Machines API (စက်များ ရှာဖွေကြည့်ရှုရန်) — Renter များအတွက်
class MachineRepository {
  final String baseUrl = "${AppConfigUrl.baseapiV1}/api";

  String? _extractErrorMessage(String body) {
    try {
      final data = json.decode(body);
      if (data is Map) {
        final msg = data['message'] ?? data['error'];
        if (msg != null) return msg.toString();
      }
    } catch (_) {}
    return null;
  }

  // GET /api/machines — စက်အားလုံး ရယူမည် (?status=&search= ဖြင့် စစ်နိုင်မည်)
  Future<List<MachineItem>> fetchMachines({String? status, String? search}) async {
    try {
      final query = <String>[];
      if (status != null && status.isNotEmpty) query.add('status=$status');
      if (search != null && search.trim().isNotEmpty) {
        query.add('search=${Uri.encodeComponent(search.trim())}');
      }
      final suffix = query.isEmpty ? '' : '?${query.join('&')}';
      final response =
          await apiClient.get(Uri.parse('$baseUrl/machines$suffix'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map((item) => MachineItem.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception(
          _extractErrorMessage(response.body) ?? 'စက်များ ယူရာတွင် အမှားဖြစ်ပါသည်',
        );
      }
    } catch (e) {
      throw Exception('Error fetching machines: $e');
    }
  }

  // POST /api/machines — စက်အသစ် စီမံခန့်ခွဲသူ (Owner) မှ ထည့်မည်
  Future<void> createMachine(Map<String, dynamic> body) async {
    try {
      final response = await apiClient.post(
        Uri.parse('$baseUrl/machines'),
        body: json.encode(body),
      );
      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
          _extractErrorMessage(response.body) ?? 'စက်အသစ် ထည့်ရာတွင် အမှားဖြစ်ပါသည်',
        );
      }
    } catch (e) {
      throw Exception('Error creating machine: $e');
    }
  }

  // PUT /api/machines/:id — စက် အချက်အလက်များ ပြင်မည်
  Future<void> updateMachine(String id, Map<String, dynamic> body) async {
    try {
      final response = await apiClient.put(
        Uri.parse('$baseUrl/machines/$id'),
        body: json.encode(body),
      );
      if (response.statusCode != 200) {
        throw Exception(
          _extractErrorMessage(response.body) ?? 'စက်ပြင်ရာတွင် အမှားဖြစ်ပါသည်',
        );
      }
    } catch (e) {
      throw Exception('Error updating machine: $e');
    }
  }

  // DELETE /api/machines/:id — စက် ဖျက်မည်
  Future<void> deleteMachine(String id) async {
    try {
      final response =
          await apiClient.delete(Uri.parse('$baseUrl/machines/$id'));
      if (response.statusCode != 200) {
        throw Exception(
          _extractErrorMessage(response.body) ?? 'စက်ဖျက်ရာတွင် အမှားဖြစ်ပါသည်',
        );
      }
    } catch (e) {
      throw Exception('Error deleting machine: $e');
    }
  }
}

/// Rental Requests API (ငှားရမ်းတောင်းခံချက်များ)
class RentalRequestRepository {
  final String baseUrl = "${AppConfigUrl.baseapiV1}/api";

  String? _extractErrorMessage(String body) {
    try {
      final data = json.decode(body);
      if (data is Map) {
        final msg = data['message'] ?? data['error'];
        if (msg != null) return msg.toString();
      }
    } catch (_) {}
    return null;
  }

  // POST /api/rentalrequests — Renter တောင်းခံမည်
  Future<RentalRequestItem> createRequest({
    required String machineId,
    required String machineName,
    required String renterId,
    required String renterName,
    required DateTime startDate,
    required DateTime endDate,
    num estimatedCost = 0,
    String note = '',
  }) async {
    try {
      final response = await apiClient.post(
        Uri.parse('$baseUrl/rentalrequests'),
        body: json.encode({
          'machine_id': machineId,
          'machine_name': machineName,
          'renter_id': renterId,
          'renter_name': renterName,
          'start_date': startDate.toIso8601String(),
          'end_date': endDate.toIso8601String(),
          'estimated_cost': estimatedCost,
          'note': note,
        }),
      );
      if (response.statusCode == 201 || response.statusCode == 200) {
        return RentalRequestItem.fromJson(
          json.decode(response.body) as Map<String, dynamic>,
        );
      } else {
        throw Exception(
          _extractErrorMessage(response.body) ??
              'တောင်းခံချက်တင်ရာတွင် အမှားဖြစ်ပါသည်',
        );
      }
    } catch (e) {
      throw Exception('Error creating rental request: $e');
    }
  }

  // GET /api/rentalrequests?renter_id=xxx — Renter ၏ တောင်းခံချက်များ
  Future<List<RentalRequestItem>> fetchMyRequests(String renterId) async {
    try {
      final url = Uri.parse('$baseUrl/rentalrequests?renter_id=$renterId');
      final response = await apiClient.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map(
              (item) =>
                  RentalRequestItem.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      } else {
        throw Exception(
          _extractErrorMessage(response.body) ??
              'တောင်းခံချက်များ ယူရာတွင် အမှားဖြစ်ပါသည်',
        );
      }
    } catch (e) {
      throw Exception('Error fetching rental requests: $e');
    }
  }

  // GET /api/rentalrequests — Owner အတွက် တောင်းခံချက် အားလုံး
  // (?status=pending ဖြင့် စစ်နိုင်မည်)
  Future<List<RentalRequestItem>> fetchAllRequests({String? status}) async {
    try {
      final url = Uri.parse(
        status == null || status.isEmpty
            ? '$baseUrl/rentalrequests'
            : '$baseUrl/rentalrequests?status=$status',
      );
      final response = await apiClient.get(url);
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data
            .map(
              (item) =>
                  RentalRequestItem.fromJson(item as Map<String, dynamic>),
            )
            .toList();
      } else {
        throw Exception(
          _extractErrorMessage(response.body) ??
              'တောင်းခံချက်များ ယူရာတွင် အမှားဖြစ်ပါသည်',
        );
      }
    } catch (e) {
      throw Exception('Error fetching all rental requests: $e');
    }
  }

  // PATCH /api/rentalrequests/:id/status — Owner အတည်ပြု/ငြင်းပယ်/ပြီးစီး
  Future<void> updateRequestStatus(String id, String status) async {
    try {
      final response = await apiClient.patch(
        Uri.parse('$baseUrl/rentalrequests/$id/status'),
        body: json.encode({'status': status}),
      );
      if (response.statusCode != 200) {
        throw Exception(
          _extractErrorMessage(response.body) ??
              'အခြေအနေ ပြောင်းလဲရာတွင် အမှားဖြစ်ပါသည်',
        );
      }
    } catch (e) {
      throw Exception('Error updating request status: $e');
    }
  }

  // PATCH /api/rentalrequests/:id/status — Renter ကိုယ်တိုင် ဖျက်သိမ်းမည်
  Future<void> cancelRequest(String id) async {
    try {
      final response = await apiClient.patch(
        Uri.parse('$baseUrl/rentalrequests/$id/status'),
        body: json.encode({'status': 'cancelled'}),
      );
      if (response.statusCode != 200) {
        throw Exception(
          _extractErrorMessage(response.body) ?? 'ဖျက်သိမ်းရာတွင် အမှားဖြစ်ပါသည်',
        );
      }
    } catch (e) {
      throw Exception('Error cancelling request: $e');
    }
  }
}
