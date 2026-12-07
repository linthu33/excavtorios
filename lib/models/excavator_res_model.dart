class ExcavatorResModel {
  final List<ExcavatorDailyRecord> data;
  final Pagination pagination;

  ExcavatorResModel({required this.data, required this.pagination});

  factory ExcavatorResModel.fromJson(Map<String, dynamic> json) {
    return ExcavatorResModel(
      data: (json['data'] as List)
          .map((item) => ExcavatorDailyRecord.fromJson(item))
          .toList(),
      pagination: Pagination.fromJson(json['pagination']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((item) => item.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }
}

class ExcavatorDailyRecord {
  final String id;
  final String transactionId;
  final DateTime date;
  final Machine machine;
  final String projectLocation;
  final double workHours;
  final double totalIncome;
  final double receivedAmount;
  final double receivableAmount;
  final double dieselGallons;
  final double dieselCost;
  final String operatorName;
  final double otherExpenses;
  final double dailyProfit;
  final String remark;
  final List<PaymentHistoryItem> payments; // ရငွေ မှတ်တမ်း (history)
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  ExcavatorDailyRecord({
    required this.id,
    required this.transactionId,
    required this.date,
    required this.machine,
    required this.projectLocation,
    required this.workHours,
    required this.totalIncome,
    required this.receivedAmount,
    required this.receivableAmount,
    required this.dieselGallons,
    required this.dieselCost,
    required this.operatorName,
    required this.otherExpenses,
    required this.dailyProfit,
    required this.remark,
    this.payments = const [],
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ExcavatorDailyRecord.fromJson(Map<String, dynamic> json) {
    return ExcavatorDailyRecord(
      id: json['_id'] ?? '',
      transactionId: json['transaction_id'] ?? '',
      date: DateTime.parse(json['date']),
      machine: (json['machine_id'] is Map &&
              (json['machine_id'] as Map).containsKey('_id'))
          ? Machine.fromJson(json['machine_id'])
          // populate မတွေ့လျှင် (စက်အဟောင်း/prebind id) — snapshot အမည် သုံးမည်
          : Machine(id: '', machineName: json['machine_name'] ?? ''),
      projectLocation: json['project_location'] ?? '',
      workHours: (json['work_hours'] ?? 0).toDouble(),
      totalIncome: (json['total_income'] ?? 0).toDouble(),
      receivedAmount: (json['received_amount'] ?? 0).toDouble(),
      receivableAmount: (json['receivable_amount'] ?? 0).toDouble(),
      dieselGallons: (json['diesel_gallons'] ?? 0).toDouble(),
      dieselCost: (json['diesel_cost'] ?? 0).toDouble(),
      operatorName: json['operator_name'] ?? '',
      otherExpenses: (json['other_expenses'] ?? 0).toDouble(),
      dailyProfit: (json['daily_profit'] ?? 0).toDouble(),
      remark: json['remark'] ?? '',
      payments: (json['payments'] as List? ?? [])
          .map((p) => PaymentHistoryItem.fromJson(p as Map<String, dynamic>))
          .toList(),
      createdBy: json['createdBy'] ?? '',
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      // '_id' ကို ဖယ်ထားပါမည် (အသစ်လုပ်ရာတွင် မလိုအပ်ပါ)
      'transaction_id': transactionId,
      'date': date.toIso8601String(),

      // ⚠️ Object ကြီးမပို့ဘဲ ID String သက်သက်ကိုသာ ပို့ပါမည်
      'machine_id': machine.id,

      'project_location': projectLocation,
      'work_hours': workHours,
      'total_income': totalIncome,
      'received_amount': receivedAmount,
      'receivable_amount': receivableAmount,
      'diesel_gallons': dieselGallons,
      'diesel_cost': dieselCost,
      'operator_name': operatorName,
      'other_expenses': otherExpenses,
      'daily_profit': dailyProfit,
      'remark': remark,
    };

    // User Login လုပ်ထားလို့ ID အစစ်ရှိမှသာ createdBy ကို ပို့ပါမည်
    if (createdBy.isNotEmpty) {
      data['createdBy'] = createdBy;
    }

    // ⚠️ _id ကို ပို့ခြင်း မရှိပါ — backend တွင် 'immutable field _id' error နှင့်
    // update မအောင်မြင်ရခြင်း အကြောင်းရင်းဖြစ်သည် (id က URL ထဲပါပြီးသား)

    return data;
  }
}

/// ရငွေ မှတ်တမ်း တစ်ကြိမ်ချင်းစီ (Payment History Item)
class PaymentHistoryItem {
  final double amount;
  final DateTime? date;
  final String remark;

  PaymentHistoryItem({required this.amount, this.date, this.remark = ''});

  factory PaymentHistoryItem.fromJson(Map<String, dynamic> json) {
    return PaymentHistoryItem(
      amount: (json['amount'] ?? 0).toDouble(),
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      remark: json['remark'] ?? '',
    );
  }
}

class Machine {
  final String id;
  final String machineName;

  Machine({required this.id, required this.machineName});

  factory Machine.fromJson(Map<String, dynamic> json) {
    return Machine(
      id: json['_id'] ?? '',
      machineName: json['machine_name'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'_id': id, 'machine_name': machineName};
  }
}

class Pagination {
  final int totalRecords;
  final int totalPages;
  final int currentPage;
  final bool hasNextPage;
  final bool hasPrevPage;

  Pagination({
    required this.totalRecords,
    required this.totalPages,
    required this.currentPage,
    required this.hasNextPage,
    required this.hasPrevPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      totalRecords: json['totalRecords'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
      currentPage: json['currentPage'] ?? 1,
      hasNextPage: json['hasNextPage'] ?? false,
      hasPrevPage: json['hasPrevPage'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalRecords': totalRecords,
      'totalPages': totalPages,
      'currentPage': currentPage,
      'hasNextPage': hasNextPage,
      'hasPrevPage': hasPrevPage,
    };
  }
}
