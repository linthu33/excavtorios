import 'package:excaui/models/dropdown_option_model.dart';
import 'package:excaui/models/rental_models.dart';
import 'package:excaui/repo/dropdown_repository.dart';
import 'package:excaui/repo/rental_repositories.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:excaui/utils/location_picker_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:excaui/bloc/excavator/bloc/excavator_bloc.dart';
import 'package:excaui/models/excavator_res_model.dart';
class CreateRecordScreen extends StatefulWidget {
  const CreateRecordScreen({Key? key}) : super(key: key);

  @override
  State<CreateRecordScreen> createState() => _CreateRecordScreenState();
}

class _CreateRecordScreenState extends State<CreateRecordScreen> {
  final _formKey = GlobalKey<FormState>();

  // Text Controllers
  final _txIdController = TextEditingController();
  final _locationController = TextEditingController();
  final _operatorController = TextEditingController();
  final _workHoursController = TextEditingController();
  final _totalIncomeController = TextEditingController();
  final _receivedAmountController = TextEditingController();
  final _dieselGallonController = TextEditingController();
  final _dieselCostController = TextEditingController();
  final _otherExpenseController = TextEditingController();
  final _remarkController = TextEditingController();

  DateTime _selectedDate = DateTime.now();

  // Dropdown တွင် ရွေးချယ်ထားသော တန်ဖိုးများ
  String? _selectedMachineId;
  String? _selectedJobType; // Value (Key) ကို သိမ်းရန်
  String? _selectedExpenseType; // Value (Key) ကို သိမ်းရန်

  // 📌 Machine collection (GET /api/machines) — Prebind မဟုတ်ပါ
  MachineItem? _selectedMachine;
  late Future<List<MachineItem>> _machinesFuture;

  // Customer / Job Type / Expense Type — MongoDB dropdown collections မှ
  String? _selectedCustomer;
  late Future<DropdownOptions> _dropdownsFuture;

  @override
  void initState() {
    super.initState();
    // Dropdown options ကို MongoDB API မှ ဆွဲယူမည်
    _dropdownsFuture = DropdownRepository().fetchAll();
    // စက်စာရင်း (machines collection) — စက်အားလုံး ယူမည်
    _machinesFuture = MachineRepository().fetchMachines();
  }

  @override
  void dispose() {
    _txIdController.dispose();
    _locationController.dispose();
    _operatorController.dispose();
    _workHoursController.dispose();
    _totalIncomeController.dispose();
    _receivedAmountController.dispose();
    _dieselGallonController.dispose();
    _dieselCostController.dispose();
    _otherExpenseController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // 📌 Machine collection မှ ရွေးချယ်ထားသော စက် (id + အမည်)
      final selectedMachineId = _selectedMachine?.id ?? '';
      final selectedMachineName = _selectedMachine?.machineName ?? '';

      final totalIncome = double.tryParse(_totalIncomeController.text) ?? 0;
      final receivedAmount =
          double.tryParse(_receivedAmountController.text) ?? 0;
      final dieselCost = double.tryParse(_dieselCostController.text) ?? 0;
      final otherExpense = double.tryParse(_otherExpenseController.text) ?? 0;

      final receivableAmount = totalIncome - receivedAmount;
      final dailyProfit = totalIncome - dieselCost - otherExpense;

      final newRecord = ExcavatorDailyRecord(
        id: '',
        transactionId: _txIdController.text,
        date: _selectedDate,
        machine: Machine(
          id: selectedMachineId,
          machineName: selectedMachineName,
        ),
        projectLocation: _locationController.text,
        operatorName: _operatorController.text,
        workHours: double.tryParse(_workHoursController.text) ?? 0,
        totalIncome: totalIncome,
        receivedAmount: receivedAmount,
        receivableAmount: receivableAmount,
        dieselGallons: double.tryParse(_dieselGallonController.text) ?? 0,
        dieselCost: dieselCost,
        otherExpenses: otherExpense,
        dailyProfit: dailyProfit,

        // Customer, JobType, ExpenseType စသည်တို့ကို သင့် Model အတိုင်း ထည့်သွင်းပါ
        // customer: _selectedCustomer ?? '',
        // jobType: _selectedJobType ?? '',
        // expenseType: _selectedExpenseType ?? '',
        remark: _remarkController.text,
        createdBy: '',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      context.read<ExcavatorBloc>().add(
        CreateExcavatorRecord(record: newRecord),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(title: 'နေ့စဉ်အလုပ်အချက်အလက်'),
      // MongoDB dropdown API မှရလာသော data ဖြင့် UI ကို တည်ဆောက်မည်
      body: FutureBuilder<DropdownOptions>(
        future: _dropdownsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Dropdown data ယူရာတွင် အမှားအယွင်းဖြစ်နေပါသည်: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.red),
                    ),
                    const SizedBox(height: 12),
                    ExcaYellowButton(
                      icon: Icons.refresh,
                      label: 'ပြန်ကြိုးစားမည်',
                      onTap: () => setState(() {
                        _dropdownsFuture = DropdownRepository().fetchAll();
                      }),
                    ),
                  ],
                ),
              ),
            );
          } else {
            final dropdownData = snapshot.data ?? const DropdownOptions();
            final jobTypesMap = dropdownData.jobTypeMap;
            final expenseTypesMap = dropdownData.expenseTypeMap;
            final customerNames = dropdownData.customerNames;

            return BlocConsumer<ExcavatorBloc, ExcavatorState>(
              listener: (context, state) {
                if (state is ExcavatorActionSuccess) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pop(context);
                } else if (state is ExcavatorError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is ExcavatorLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                return Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(14.0),
                    children: [
                      // Date Picker Card (ပုံအတိုင်း)
                      ExcaCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const ExcaIconBox(
                            icon: Icons.calendar_today,
                            size: 36,
                          ),
                          title: Text(
                            '${_selectedDate.day}-${_selectedDate.month}-${_selectedDate.year} (မှတ်တမ်းတင်ရက်)',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          onTap: () => _selectDate(context),
                        ),
                      ),
                      const SizedBox(height: 12),

                      _buildTextField(_txIdController, 'Transaction ID'),

                      // Machine Dropdown — Machine collection (DB) မှ စက်အားလုံး
                      _buildMachineDropdown(),

                      // Customer Dropdown (MongoDB dropdown_customers)
                      _buildStringDropdown(
                        label: 'Customer (ဖောက်သည်)',
                        value: customerNames.contains(_selectedCustomer)
                            ? _selectedCustomer
                            : null,
                        items: customerNames,
                        onChanged: (val) =>
                            setState(() => _selectedCustomer = val),
                      ),

                      // Job Type Dropdown (Map ထဲမှထုတ်သုံးခြင်း)
                      _buildMapDropdown(
                        label: 'Job Type (အလုပ်အမျိုးအစား)',
                        value: jobTypesMap.containsKey(_selectedJobType)
                            ? _selectedJobType
                            : null,
                        mapItems: jobTypesMap,
                        onChanged: (val) =>
                            setState(() => _selectedJobType = val),
                      ),

                      _buildTextField(_locationController, 'Project Location'),
                      // 🌍 Google/Bing Maps ဖွင့်၍ နေရာ Link (URL) ကို ကူးထည့်မည်
                      Align(
                        alignment: Alignment.centerRight,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: TextButton.icon(
                            onPressed: () => LocationPickerHelper
                                .showMapLinkChooser(
                              context,
                              _locationController,
                            ),
                            icon: const Icon(
                              Icons.travel_explore,
                              size: 16,
                              color: ExcaColors.yellowDark,
                            ),
                            label: const Text(
                              'Map မှ နေရာ Link ထည့်မည်',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: ExcaColors.yellowDark,
                              ),
                            ),
                          ),
                        ),
                      ),
                      _buildTextField(_operatorController, 'Operator Name'),

                      // Work Details Section
                      _buildSectionTitle('Work Details'),

                      _buildTextField(
                        _workHoursController,
                        'Work Hours',
                        isNumber: true,
                      ),
                      _buildTextField(
                        _totalIncomeController,
                        'Total Income (Ks)',
                        isNumber: true,
                      ),
                      _buildTextField(
                        _receivedAmountController,
                        'Received Amount (Ks)',
                        isNumber: true,
                      ),

                      // Expenses Section
                      _buildSectionTitle('Expenses'),

                      // Expense Type Dropdown (Map ထဲမှထုတ်သုံးခြင်း)
                      _buildMapDropdown(
                        label: 'Expense Type (ကုန်ကျစရိတ်အမျိုးအစား)',
                        value: expenseTypesMap.containsKey(_selectedExpenseType)
                            ? _selectedExpenseType
                            : null,
                        mapItems: expenseTypesMap,
                        onChanged: (val) =>
                            setState(() => _selectedExpenseType = val),
                        isRequired: false,
                      ),

                      _buildTextField(
                        _dieselGallonController,
                        'Diesel (Gallons)',
                        isNumber: true,
                      ),
                      _buildTextField(
                        _dieselCostController,
                        'Diesel Cost (Ks)',
                        isNumber: true,
                      ),
                      _buildTextField(
                        _otherExpenseController,
                        'Other Expenses (Ks)',
                        isNumber: true,
                      ),

                      const SizedBox(height: 16),
                      _buildTextField(
                        _remarkController,
                        'Remark',
                        isRequired: false,
                      ),

                      const SizedBox(height: 32),
                      // Save Button (ပုံအတိုင်း အဝါရောင် ခလုတ်ကြီး)
                      ExcaYellowButton(
                        icon: Icons.check_circle_outline,
                        label: 'မှတ်တမ်းတင်မှတ်တမ်းအသစ်',
                        onTap: (state is! ExcavatorLoading)
                            ? () => _submitForm()
                            : null,
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }

  // Section ခေါင်းစဉ်
  Widget _buildSectionTitle(String title) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.only(top: 16, bottom: 12),
          child: Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  // Text Field Helper
  Widget _buildTextField(
    TextEditingController controller,
    String label, {
    bool isNumber = false,
    bool isRequired = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: TextFormField(
        controller: controller,
        keyboardType: isNumber
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        decoration: InputDecoration(
          labelText: label,
          fillColor: Colors.white,
          filled: true,
          border: const OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: ExcaColors.yellowDark, width: 2),
          ),
        ),
        validator: (value) {
          if (isRequired && (value == null || value.trim().isEmpty)) {
            return '$label ကို ထည့်သွင်းပေးပါ။';
          }
          return null;
        },
      ),
    );
  }

  // 📌 Machine Dropdown — Machine collection (GET /api/machines) မှ ယူမည်
  // (Prebind မဟုတ်ပါ — Owner ထည့်ထားသော စက်အားလုံး ပေါ်မည်)
  Widget _buildMachineDropdown() {
    return FutureBuilder<List<MachineItem>>(
      future: _machinesFuture,
      builder: (context, snapshot) {
        final machines = snapshot.data ?? const <MachineItem>[];
        final bool hasSelected =
            machines.any((m) => m.id == _selectedMachineId);
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: DropdownButtonFormField<String>(
            value: hasSelected ? _selectedMachineId : null,
            decoration: InputDecoration(
              labelText: 'Machine (စက်အမှတ်)',
              fillColor: Colors.white,
              filled: true,
              border: const OutlineInputBorder(),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: const OutlineInputBorder(
                borderSide: BorderSide(color: ExcaColors.yellowDark, width: 2),
              ),
            ),
            items: machines
                .map(
                  (m) => DropdownMenuItem<String>(
                    value: m.id,
                    child: Text(
                      '${m.machineName} — ${_machineStatusLabel(m.status)}',
                    ),
                  ),
                )
                .toList(),
            onChanged: (id) => setState(() {
              _selectedMachineId = id;
              final matches = machines.where((m) => m.id == id).toList();
              _selectedMachine = matches.isNotEmpty ? matches.first : null;
            }),
            validator: (val) {
              if (val == null || val.isEmpty) {
                return 'Machine (စက်အမှတ်) ကို ရွေးချယ်ပေးပါ။';
              }
              return null;
            },
          ),
        );
      },
    );
  }

  String _machineStatusLabel(String status) {
    return switch (status) {
      'working' => 'အလုပ်လုပ်နေ',
      'maintenance' => 'ပြုပြင်နေ',
      _ => 'အသင့်',
    };
  }

  // String List များအတွက် Dropdown Helper (Customer ကဲ့သို့သော ရိုးရိုး List များအတွက်)
  Widget _buildStringDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
    bool isRequired = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          fillColor: Colors.white,
          filled: true,
          border: const OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: ExcaColors.yellowDark, width: 2),
          ),
        ),
        items: items
            .map((item) => DropdownMenuItem(value: item, child: Text(item)))
            .toList(),
        onChanged: onChanged,
        validator: (val) {
          if (isRequired && (val == null || val.isEmpty))
            return '$label ကို ရွေးချယ်ပေးပါ။';
          return null;
        },
      ),
    );
  }

  // Map<String, String> ဖြင့် လာသော Data များအတွက် Dropdown Helper အသစ်
  Widget _buildMapDropdown({
    required String label,
    required String? value,
    required Map<String, String> mapItems,
    required void Function(String?) onChanged,
    bool isRequired = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          fillColor: Colors.white,
          filled: true,
          border: const OutlineInputBorder(),
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: ExcaColors.yellowDark, width: 2),
          ),
        ),
        items: mapItems.entries.map((entry) {
          // entry.key = Database ထဲမှ ID သို့မဟုတ် Key (ဥပမာ "digging")
          // entry.value = ပြသမည့်စာသား (ဥပမာ "မြေတူး")
          return DropdownMenuItem<String>(
            value: entry.key,
            child: Text(entry.value),
          );
        }).toList(),
        onChanged: onChanged,
        validator: (val) {
          if (isRequired && (val == null || val.isEmpty)) {
            return '$label ကို ရွေးချယ်ပေးပါ။';
          }
          return null;
        },
      ),
    );
  }
}
