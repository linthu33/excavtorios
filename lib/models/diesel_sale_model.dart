import 'pagination_model.dart';

class DieselSaleResponse {
  final List<DieselSale> data;
  final Pagination pagination;

  DieselSaleResponse({required this.data, required this.pagination});

  factory DieselSaleResponse.fromJson(Map<String, dynamic> json) {
    return DieselSaleResponse(
      data: json['data'] != null
          ? List<DieselSale>.from(
              json['data'].map((x) => DieselSale.fromJson(x)),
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

class DieselSale {
  final String id;
  final String transactionId;
  final DateTime? date;
  final String customerName;
  final num soldGallons;
  final num sellingPricePerGallon;
  final num totalRevenue;
  final num paidAmount;
  final num creditAmount;
  final num costPricePerGallon;
  final num profit;
  final String remark;

  DieselSale({
    required this.id,
    required this.transactionId,
    this.date,
    required this.customerName,
    required this.soldGallons,
    required this.sellingPricePerGallon,
    required this.totalRevenue,
    required this.paidAmount,
    required this.creditAmount,
    required this.costPricePerGallon,
    required this.profit,
    required this.remark,
  });

  factory DieselSale.fromJson(Map<String, dynamic> json) {
    return DieselSale(
      id: json['_id'] ?? '',
      transactionId: json['transaction_id'] ?? '',
      date: json['date'] != null ? DateTime.parse(json['date']) : null,
      customerName: json['customer_name'] ?? '',
      soldGallons: json['sold_gallons'] ?? 0,
      sellingPricePerGallon: json['selling_price_per_gallon'] ?? 0,
      totalRevenue: json['total_revenue'] ?? 0,
      paidAmount: json['paid_amount'] ?? 0,
      creditAmount: json['credit_amount'] ?? 0,
      costPricePerGallon: json['cost_price_per_gallon'] ?? 0,
      profit: json['profit'] ?? 0,
      remark: json['remark'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'transaction_id': transactionId,
      'date': date?.toIso8601String(),
      'customer_name': customerName,
      'sold_gallons': soldGallons,
      'selling_price_per_gallon': sellingPricePerGallon,
      'total_revenue': totalRevenue,
      'paid_amount': paidAmount,
      'credit_amount': creditAmount,
      'cost_price_per_gallon': costPricePerGallon,
      'profit': profit,
      'remark': remark,
    };
  }
}
