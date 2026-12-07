/// Machine (စက်) — Renter များအတွက် ရှာဖွေကြည့်ရှုရန် Model
class MachineItem {
  final String id;
  final String machineName;
  final String machineType;
  final String status;
  final String model;
  final num ratePerDay;
  final String location;
  final String imageUrl;
  final String imageBase64; // DB ထဲမှာ သိမ်းထားသော ဓာတ်ပုံ (base64 bytes)
  final String operatorName;
  final String contactPhone;
  final num? latitude; // Map location
  final num? longitude;

  MachineItem({
    required this.id,
    required this.machineName,
    required this.machineType,
    required this.status,
    this.model = '',
    this.ratePerDay = 0,
    this.location = '',
    this.imageUrl = '',
    this.imageBase64 = '',
    this.operatorName = '',
    this.contactPhone = '',
    this.latitude,
    this.longitude,
  });

  factory MachineItem.fromJson(Map<String, dynamic> json) {
    return MachineItem(
      id: json['_id'] ?? '',
      machineName: json['machine_name'] ?? '',
      machineType: json['machine_type'] ?? '',
      status: json['status'] ?? 'ready',
      model: json['model'] ?? '',
      ratePerDay: json['rate_per_day'] ?? 0,
      location: json['location'] ?? '',
      imageUrl: json['image_url'] ?? '',
      imageBase64: json['image_base64'] ?? '',
      operatorName: json['operator_name'] ?? '',
      contactPhone: json['contact_phone'] ?? '',
      latitude: json['latitude'] is num ? json['latitude'] as num : null,
      longitude: json['longitude'] is num ? json['longitude'] as num : null,
    );
  }
}

/// Rental Request (ငှားရမ်းတောင်းခံချက်)
class RentalRequestItem {
  final String id;
  final String machineId;
  final String machineName;
  final String renterId;
  final String renterName;
  final DateTime? startDate;
  final DateTime? endDate;
  final num estimatedCost;
  final String note;
  final String status;

  RentalRequestItem({
    required this.id,
    required this.machineId,
    required this.machineName,
    required this.renterId,
    required this.renterName,
    this.startDate,
    this.endDate,
    this.estimatedCost = 0,
    this.note = '',
    this.status = 'pending',
  });

  factory RentalRequestItem.fromJson(Map<String, dynamic> json) {
    final machine = json['machine_id'];
    return RentalRequestItem(
      id: json['_id'] ?? '',
      machineId:
          machine is Map ? (machine['_id'] ?? '') : (json['machine_id'] ?? ''),
      machineName: machine is Map
          ? (machine['machine_name'] ?? json['machine_name'] ?? '')
          : (json['machine_name'] ?? ''),
      renterId:
          json['renter_id'] is Map ? json['renter_id']['_id'] ?? '' : json['renter_id'] ?? '',
      renterName: json['renter_name'] ?? '',
      startDate: json['start_date'] != null
          ? DateTime.parse(json['start_date'])
          : null,
      endDate:
          json['end_date'] != null ? DateTime.parse(json['end_date']) : null,
      estimatedCost: json['estimated_cost'] ?? 0,
      note: json['note'] ?? '',
      status: json['status'] ?? 'pending',
    );
  }
}
