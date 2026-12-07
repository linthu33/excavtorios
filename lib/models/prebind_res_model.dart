class PrebindResponse {
  bool? success;
  PrebindData? data;

  PrebindResponse({this.success, this.data});

  factory PrebindResponse.fromJson(Map<String, dynamic> json) {
    return PrebindResponse(
      success: json['success'],
      data: json['data'] != null ? PrebindData.fromJson(json['data']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class PrebindData {
  JobTypes? jobTypes;
  ExpenseTypes? expenseTypes;
  String? id;
  String? createdAt;
  String? updatedAt;
  int? v;
  // အသစ်တိုးလာသော Fields များ (Dynamic ID များဖြစ်၍ Map အဖြစ် သတ်မှတ်ထားသည်)
  Map<String, String>? machineNames;
  Map<String, String>? excavatorTypes;

  PrebindData({
    this.jobTypes,
    this.expenseTypes,
    this.id,
    this.createdAt,
    this.updatedAt,
    this.v,
    this.machineNames,
    this.excavatorTypes,
  });

  factory PrebindData.fromJson(Map<String, dynamic> json) {
    return PrebindData(
      jobTypes: json['job_types'] != null
          ? JobTypes.fromJson(json['job_types'])
          : null,
      expenseTypes: json['expense_types'] != null
          ? ExpenseTypes.fromJson(json['expense_types'])
          : null,
      id: json['_id'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      v: json['__v'],

      // JSON မှလာသော Data ကို Map<String, String> အဖြစ်သို့ ပြောင်းလဲခြင်း
      machineNames: json['machine_names'] != null
          ? Map<String, String>.from(json['machine_names'])
          : null,
      excavatorTypes: json['excavator_types'] != null
          ? Map<String, String>.from(json['excavator_types'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (jobTypes != null) {
      data['job_types'] = jobTypes!.toJson();
    }
    if (expenseTypes != null) {
      data['expense_types'] = expenseTypes!.toJson();
    }
    data['_id'] = id;
    data['createdAt'] = createdAt;
    data['updatedAt'] = updatedAt;
    data['__v'] = v;

    // ပြန်ထုတ်ပေးမည့်အပိုင်း
    if (machineNames != null) {
      data['machine_names'] = machineNames;
    }
    if (excavatorTypes != null) {
      data['excavator_types'] = excavatorTypes;
    }
    return data;
  }
}

class JobTypes {
  String? digging;
  String? stoneTransport;
  String? landfilling;
  String? roadConstruction;

  JobTypes({
    this.digging,
    this.stoneTransport,
    this.landfilling,
    this.roadConstruction,
  });

  factory JobTypes.fromJson(Map<String, dynamic> json) {
    return JobTypes(
      digging: json['digging'],
      stoneTransport: json['stone_transport'],
      landfilling: json['landfilling'],
      roadConstruction: json['road_construction'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['digging'] = digging;
    data['stone_transport'] = stoneTransport;
    data['landfilling'] = landfilling;
    data['road_construction'] = roadConstruction;
    return data;
  }

  Map<String, String> toDropdownMap() {
    return {
      'digging': ?digging,
      'stone_transport': ?stoneTransport,
      'landfilling': ?landfilling,
      'road_construction': ?roadConstruction,
    };
  }
}

class ExpenseTypes {
  String? fuel;
  String? spareParts;
  String? maintenance;
  String? others;

  ExpenseTypes({this.fuel, this.spareParts, this.maintenance, this.others});

  factory ExpenseTypes.fromJson(Map<String, dynamic> json) {
    return ExpenseTypes(
      fuel: json['fuel'],
      spareParts: json['spare_parts'],
      maintenance: json['maintenance'],
      others: json['others'],
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fuel'] = fuel;
    data['spare_parts'] = spareParts;
    data['maintenance'] = maintenance;
    data['others'] = others;
    return data;
  }

  Map<String, String> toDropdownMap() {
    return {
      'fuel': ?fuel,
      'spare_parts': ?spareParts,
      'maintenance': ?maintenance,
      'others': ?others,
    };
  }
}
