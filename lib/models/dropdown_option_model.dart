// ============================================================
// 📌 Dropdown Option Model
// - MongoDB ထဲက dropdown collections ၄ ခုမှ ရသော data
// - category: machines | customers | job_types | expense_types
// ============================================================

class DropdownOption {
  final String id;
  final String category;
  final String code;
  final String name;
  final String? ownerId;
  final bool isGlobal;
  final int sortOrder;
  final bool isActive;

  const DropdownOption({
    required this.id,
    required this.category,
    required this.code,
    required this.name,
    this.ownerId,
    this.isGlobal = false,
    this.sortOrder = 0,
    this.isActive = true,
  });

  // Dropdown မှာ value အဖြစ် သုံးမည် — code ရှိရင် code၊ မရှိရင် အမည်
  String get value => code.isNotEmpty ? code : name;

  factory DropdownOption.fromJson(Map<String, dynamic> json, String category) {
    return DropdownOption(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      category: (json['category'] ?? category).toString(),
      code: (json['code'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
      ownerId: json['owner_id']?.toString(),
      isGlobal: json['is_global'] is bool
          ? json['is_global'] as bool
          : json['owner_id'] == null,
      sortOrder: json['sort_order'] is num
          ? (json['sort_order'] as num).toInt()
          : int.tryParse('${json['sort_order'] ?? 0}') ?? 0,
      isActive: json['is_active'] is bool ? json['is_active'] as bool : true,
    );
  }

  Map<String, dynamic> toBody() => {
        'name': name,
        'code': code,
        'sort_order': sortOrder,
        'is_active': isActive,
      };
}

/// category အလိုက် ခွဲထားသော dropdown options အားလုံး
class DropdownOptions {
  final List<DropdownOption> machines;
  final List<DropdownOption> customers;
  final List<DropdownOption> jobTypes;
  final List<DropdownOption> expenseTypes;

  const DropdownOptions({
    this.machines = const [],
    this.customers = const [],
    this.jobTypes = const [],
    this.expenseTypes = const [],
  });

  factory DropdownOptions.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    if (data is! Map) return const DropdownOptions();

    List<DropdownOption> parse(String key) {
      final list = data[key];
      if (list is! List) return const [];
      return list
          .whereType<Map>()
          .map(
            (e) => DropdownOption.fromJson(
              Map<String, dynamic>.from(e),
              key,
            ),
          )
          .toList();
    }

    return DropdownOptions(
      machines: parse('machines'),
      customers: parse('customers'),
      jobTypes: parse('job_types'),
      expenseTypes: parse('expense_types'),
    );
  }

  factory DropdownOptions.fromCategoryJson(
    String category,
    Map<String, dynamic> json,
  ) {
    final raw = json['data'];
    final List<dynamic> list = raw is List ? raw : const [];
    final parsed = list
        .whereType<Map>()
        .map((e) => DropdownOption.fromJson(Map<String, dynamic>.from(e), category))
        .toList();

    return DropdownOptions(
      machines: category == 'machines' ? parsed : const [],
      customers: category == 'customers' ? parsed : const [],
      jobTypes: category == 'job_types' ? parsed : const [],
      expenseTypes: category == 'expense_types' ? parsed : const [],
    );
  }

  List<DropdownOption> byCategory(String category) {
    return switch (category) {
      'machines' => machines,
      'customers' => customers,
      'job_types' => jobTypes,
      'expense_types' => expenseTypes,
      _ => const <DropdownOption>[],
    };
  }

  /// { value(code): label(name) } — create/edit record screen ၏ dropdown များအတွက်
  Map<String, String> toMap(List<DropdownOption> options) {
    return {for (final o in options) o.value: o.name};
  }

  Map<String, String> get jobTypeMap => toMap(jobTypes);
  Map<String, String> get expenseTypeMap => toMap(expenseTypes);
  List<String> get customerNames => customers.map((c) => c.name).toList();
}

/// UI မှာ ပြသမည့် အမည်များ
const Map<String, String> dropdownCategoryLabels = {
  'machines': 'စက်အမည် (Dropdown)',
  'customers': 'ဖောက်သည် (Customer)',
  'job_types': 'အလုပ်အမျိုးအစား (Job Type)',
  'expense_types': 'ကုန်ကျစရိတ်အမျိုးအစား (Expense Type)',
};

const List<String> dropdownCategories = [
  'machines',
  'customers',
  'job_types',
  'expense_types',
];
