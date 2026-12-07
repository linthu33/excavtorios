import 'pagination_model.dart';

class DieselBalanceResponse {
  final List<DieselBalance> data;
  final Pagination pagination;

  DieselBalanceResponse({required this.data, required this.pagination});

  factory DieselBalanceResponse.fromJson(Map<String, dynamic> json) {
    return DieselBalanceResponse(
      data: json['data'] != null
          ? List<DieselBalance>.from(
              json['data'].map((x) => DieselBalance.fromJson(x)),
            )
          : [],
      pagination: Pagination.fromJson(json['pagination'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'data': data.map((x) => x.toJson()).toList(),
      'pagination': pagination.toJson(),
    };
  }
}

class DieselBalance {
  final String id;
  final DateTime? date;
  final num openingBalance;
  final num purchased;
  final num sold;
  final num selfUse;
  final num lostMisplaced;
  final num closingBalance;
  final List<String> relatedTransactions;
  final String remark;

  DieselBalance({
    required this.id,
    this.date,
    required this.openingBalance,
    required this.purchased,
    required this.sold,
    required this.selfUse,
    required this.lostMisplaced,
    required this.closingBalance,
    required this.relatedTransactions,
    required this.remark,
  });

  factory DieselBalance.fromJson(Map<String, dynamic> json) {
    return DieselBalance(
      id: json['_id'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      openingBalance: json['opening_balance'] ?? 0,
      purchased: json['purchased'] ?? 0,
      sold: json['sold'] ?? 0,
      selfUse: json['self_use'] ?? 0,
      lostMisplaced: json['lost_misplaced'] ?? 0,
      closingBalance: json['closing_balance'] ?? 0,
      relatedTransactions: json['related_transactions'] != null
          ? List<String>.from(json['related_transactions'])
          : [],
      remark: json['remark'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'date': date?.toIso8601String(),
      'opening_balance': openingBalance,
      'purchased': purchased,
      'sold': sold,
      'self_use': selfUse,
      'lost_misplaced': lostMisplaced,
      'closing_balance': closingBalance,
      'related_transactions': relatedTransactions,
      'remark': remark,
    };
  }
}
