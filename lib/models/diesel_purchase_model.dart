import 'pagination_model.dart';

class DieselPurchaseResponse {
  final List<DieselPurchase> data;
  final Pagination pagination;

  DieselPurchaseResponse({required this.data, required this.pagination});

  factory DieselPurchaseResponse.fromJson(Map<String, dynamic> json) {
    return DieselPurchaseResponse(
      data: json['data'] != null
          ? List<DieselPurchase>.from(
              json['data'].map((x) => DieselPurchase.fromJson(x)),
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

class DieselPurchase {
  final String id;
  final String transactionId;
  final DateTime? date;
  final num purchasedGallons;
  final num buyingPricePerGallon;
  final num totalPurchaseCost;
  final num transportCost;
  final num otherExpense;
  final num totalCost;
  final num paidAmount;
  final num creditAmount;
  final String remark;

  DieselPurchase({
    required this.id,
    required this.transactionId,
    this.date,
    required this.purchasedGallons,
    required this.buyingPricePerGallon,
    required this.totalPurchaseCost,
    required this.transportCost,
    required this.otherExpense,
    required this.totalCost,
    required this.paidAmount,
    required this.creditAmount,
    required this.remark,
  });

  factory DieselPurchase.fromJson(Map<String, dynamic> json) {
    return DieselPurchase(
      id: json['_id'] ?? '',
      transactionId: json['transaction_id'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      purchasedGallons: json['purchased_gallons'] ?? 0,
      buyingPricePerGallon: json['buying_price_per_gallon'] ?? 0,
      totalPurchaseCost: json['total_purchase_cost'] ?? 0,
      transportCost: json['transport_cost'] ?? 0,
      otherExpense: json['other_expense'] ?? 0,
      totalCost: json['total_cost'] ?? 0,
      paidAmount: json['paid_amount'] ?? 0,
      creditAmount: json['credit_amount'] ?? 0,
      remark: json['remark'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'transaction_id': transactionId,
      'date': date?.toIso8601String(),
      'purchased_gallons': purchasedGallons,
      'buying_price_per_gallon': buyingPricePerGallon,
      'total_purchase_cost': totalPurchaseCost,
      'transport_cost': transportCost,
      'other_expense': otherExpense,
      'total_cost': totalCost,
      'paid_amount': paidAmount,
      'credit_amount': creditAmount,
      'remark': remark,
    };
  }
}
