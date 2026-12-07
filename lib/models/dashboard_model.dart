class DashboardResponse {
  final MachineSummary machines;
  final FinancialSummary financials;

  DashboardResponse({required this.machines, required this.financials});

  factory DashboardResponse.fromJson(Map<String, dynamic> json) {
    return DashboardResponse(
      machines: MachineSummary.fromJson(json['machines'] ?? {}),
      financials: FinancialSummary.fromJson(json['financials'] ?? {}),
    );
  }
}

class MachineSummary {
  final int total;
  final int working;
  final int ready;
  final MachineLabels labels;

  MachineSummary({
    required this.total,
    required this.working,
    required this.ready,
    required this.labels,
  });

  factory MachineSummary.fromJson(Map<String, dynamic> json) {
    return MachineSummary(
      total: json['total'] ?? 0,
      working: json['working'] ?? 0,
      ready: json['ready'] ?? 0,
      labels: MachineLabels.fromJson(json['labels'] ?? {}),
    );
  }
}

class MachineLabels {
  final String total;
  final String working;
  final String ready;
  final String unit;

  MachineLabels({
    required this.total,
    required this.working,
    required this.ready,
    required this.unit,
  });

  factory MachineLabels.fromJson(Map<String, dynamic> json) {
    return MachineLabels(
      total: json['total'] ?? '',
      working: json['working'] ?? '',
      ready: json['ready'] ?? '',
      unit: json['unit'] ?? '',
    );
  }
}

class FinancialSummary {
  final num monthlyIncome;
  final num monthlyReceived;
  final num receivableAmount;
  final num monthlyExpense;
  final num monthlyProfit;
  final FinancialLabels labels;

  FinancialSummary({
    required this.monthlyIncome,
    required this.monthlyReceived,
    required this.receivableAmount,
    required this.monthlyExpense,
    required this.monthlyProfit,
    required this.labels,
  });

  factory FinancialSummary.fromJson(Map<String, dynamic> json) {
    return FinancialSummary(
      monthlyIncome: json['monthly_income'] ?? 0,
      monthlyReceived: json['monthly_received'] ?? 0,
      receivableAmount: json['receivable_amount'] ?? 0,
      monthlyExpense: json['monthly_expense'] ?? 0,
      monthlyProfit: json['monthly_profit'] ?? 0,
      labels: FinancialLabels.fromJson(json['labels'] ?? {}),
    );
  }
}

class FinancialLabels {
  final String monthlyIncome;
  final String monthlyReceived;
  final String receivableAmount;
  final String monthlyExpense;
  final String monthlyProfit;
  final String unit;

  FinancialLabels({
    required this.monthlyIncome,
    required this.monthlyReceived,
    required this.receivableAmount,
    required this.monthlyExpense,
    required this.monthlyProfit,
    required this.unit,
  });

  factory FinancialLabels.fromJson(Map<String, dynamic> json) {
    return FinancialLabels(
      monthlyIncome: json['monthly_income'] ?? '',
      monthlyReceived: json['monthly_received'] ?? '',
      receivableAmount: json['receivable_amount'] ?? '',
      monthlyExpense: json['monthly_expense'] ?? '',
      monthlyProfit: json['monthly_profit'] ?? '',
      unit: json['unit'] ?? '',
    );
  }
}
