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

class EditRecordScreen extends StatefulWidget {
  final ExcavatorDailyRecord record;

  const EditRecordScreen({Key? key, required this.record}) : super(key: key);

  @override
  State<EditRecordScreen> createState() => _EditRecordScreenState();
}

class _EditRecordScreenState extends State<EditRecordScreen> {
  final _formKey = GlobalKey<FormState>();

  // Text Controllers
  late TextEditingController _txIdController;
  late TextEditingController _locationController;
  late TextEditingController _operatorController;
  late TextEditingController _workHoursController;
  late TextEditingController _totalIncomeController;
  late TextEditingController _receivedAmountController;
  late TextEditingController _dieselGallonController;
  late TextEditingController _dieselCostController;
  late TextEditingController _otherExpenseController;
  late TextEditingController _remarkController;

  late DateTime _selectedDate;

  // Dropdown Values
  String? _selectedMachineId;
  String? _selectedJobType;
  String? _selectedExpenseType;
  String? _selectedCustomer;
  late Future<DropdownOptions> _dropdownsFuture;

  // 📌 Machine collection (GET /api/machines) — Prebind မဟုတ်ပါ
  MachineItem? _selectedMachine;
  late Future<List<MachineItem>> _machinesFuture;

  @override
  void initState() {
    super.initState();
    // Dropdown options ကို MongoDB API မှ ဆွဲယူမည်
    _dropdownsFuture = DropdownRepository().fetchAll();
    // စက်စာရင်း (machines collection) — စက်အားလုံး ယူမည်
    _machinesFuture = MachineRepository().fetchMachines();
    // မှတ်တမ်းအဟောင်း၏ စက် အချက်အလက် — ရွေးထားသည့်အနေနှင့် ထားမည်
    _selectedMachine = MachineItem(
      id: widget.record.machine.id,
      machineName: widget.record.machine.machineName,
      machineType: '',
      status: '',
    );

    // ရှိပြီးသား Data များကို ဖြည့်သွင်းခြင်း
    _txIdController = TextEditingController(text: widget.record.transactionId);
    _locationController = TextEditingController(
      text: widget.record.projectLocation,
    );
    _operatorController = TextEditingController(
      text: widget.record.operatorName,
    );
    _workHoursController = TextEditingController(
      text: widget.record.workHours.toString(),
    );
    _totalIncomeController = TextEditingController(
      text: widget.record.totalIncome.toString(),
    );
    _receivedAmountController = TextEditingController(
      text: widget.record.receivedAmount.toString(),
    );
    _dieselGallonController = TextEditingController(
      text: widget.record.dieselGallons.toString(),
    );
    _dieselCostController = TextEditingController(
      text: widget.record.dieselCost.toString(),
    );
    _otherExpenseController = TextEditingController(
      text: widget.record.otherExpenses.toString(),
    );
    _remarkController = TextEditingController(text: widget.record.remark);

    _selectedDate = widget.record.date;
    _selectedMachineId = widget.record.machine.id;
    // _selectedCustomer, _selectedJobType စသည်တို့ကိုလည်း သင့် Record Model ထဲမှာပါရင် ဖြည့်သွင်းပေးနိုင်ပါတယ်။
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

      final updatedRecord = ExcavatorDailyRecord(
        id: widget.record.id,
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
        remark: _remarkController.text,
        createdBy: widget.record.createdBy,
        createdAt: widget.record.createdAt,
        updatedAt: DateTime.now(),
      );

      // UpdateEvent ကို ခေါ်ခြင်း
      context.read<ExcavatorBloc>().add(
        UpdateExcavatorRecord(id: widget.record.id, record: updatedRecord),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(title: 'နေ့စဉ်အလုပ်အချက်အလက်'),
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

                      _buildStringDropdown(
                        label: 'Customer (ဖောက်သည်)',
                        value: customerNames.contains(_selectedCustomer)
                            ? _selectedCustomer
                            : null,
                        items: customerNames,
                        onChanged: (val) =>
                            setState(() => _selectedCustomer = val),
                      ),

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
                      // Update Button (ပုံအတိုင်း အဝါရောင် ခလုတ်ကြီး)
                      ExcaYellowButton(
                        icon: Icons.check_circle_outline,
                        label: 'မှတ်တမ်းကို မှန်ကန်သိရှိမှုအပြီး',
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
    return Container(
      margin: const EdgeInsets.only(top: 16, bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 15,
          color: Colors.black87,
        ),
      ),
    );
  }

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
          if (isRequired && (value == null || value.trim().isEmpty))
            return '$label ကို ထည့်သွင်းပေးပါ။';
          return null;
        },
      ),
    );
  }

  // 📌 Machine Dropdown — Machine collection (GET /api/machines) မှ ယူမည်
  // မှတ်တမ်းအဟောင်း၏ စက် id ကို စာရင်းထဲ မတွေ့လျှင်လည်း အဟောင်းအမည် ပြနိုင်ရန် ထားမည်
  Widget _buildMachineDropdown() {
    return FutureBuilder<List<MachineItem>>(
      future: _machinesFuture,
      builder: (context, snapshot) {
        final machines = snapshot.data ?? const <MachineItem>[];
        final bool inList = machines.any((m) => m.id == _selectedMachineId);
        final bool hasOldMachine =
            !inList &&
            _selectedMachineId != null &&
            _selectedMachineId!.isNotEmpty;
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: DropdownButtonFormField<String>(
            value: (inList || hasOldMachine) ? _selectedMachineId : null,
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
            items: [
              ...machines.map(
                (m) => DropdownMenuItem<String>(
                  value: m.id,
                  child: Text(
                    '${m.machineName} — ${_machineStatusLabel(m.status)}',
                  ),
                ),
              ),
              if (hasOldMachine)
                DropdownMenuItem<String>(
                  value: _selectedMachineId,
                  child: Text(
                    '${widget.record.machine.machineName} (မှတ်တမ်းအဟောင်း)',
                  ),
                ),
            ],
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
          return DropdownMenuItem<String>(
            value: entry.key,
            child: Text(entry.value),
          );
        }).toList(),
        onChanged: onChanged,
        validator: (val) {
          if (isRequired && (val == null || val.isEmpty))
            return '$label ကို ရွေးချယ်ပေးပါ။';
          return null;
        },
      ),
    );
  }
}
