import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:excaui/bloc/dbalance/bloc/dbalance_bloc.dart';
import 'package:excaui/models/diesel_balance_model.dart';

class DieselBalanceCreatePage extends StatefulWidget {
  const DieselBalanceCreatePage({Key? key}) : super(key: key);

  @override
  State<DieselBalanceCreatePage> createState() =>
      _DieselBalanceCreatePageState();
}

class _DieselBalanceCreatePageState extends State<DieselBalanceCreatePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _openingController = TextEditingController();
  final TextEditingController _purchasedController = TextEditingController();
  final TextEditingController _soldController = TextEditingController();
  final TextEditingController _selfUseController = TextEditingController();
  final TextEditingController _lostMisplacedController =
      TextEditingController();
  final TextEditingController _remarkController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  num _closingBalance = 0;

  void _calculateClosingBalance() {
    final opening = num.tryParse(_openingController.text) ?? 0;
    final purchased = num.tryParse(_purchasedController.text) ?? 0;
    final sold = num.tryParse(_soldController.text) ?? 0;
    final selfUse = num.tryParse(_selfUseController.text) ?? 0;
    final lost = num.tryParse(_lostMisplacedController.text) ?? 0;

    setState(() {
      _closingBalance = (opening + purchased) - (sold + selfUse + lost);
    });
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

  @override
  void dispose() {
    _openingController.dispose();
    _purchasedController.dispose();
    _soldController.dispose();
    _selfUseController.dispose();
    _lostMisplacedController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newBalance = DieselBalance(
        id: '',
        date: _selectedDate,
        openingBalance: num.parse(_openingController.text),
        purchased: num.parse(
          _purchasedController.text.isEmpty ? '0' : _purchasedController.text,
        ),
        sold: num.parse(
          _soldController.text.isEmpty ? '0' : _soldController.text,
        ),
        selfUse: num.parse(
          _selfUseController.text.isEmpty ? '0' : _selfUseController.text,
        ),
        lostMisplaced: num.parse(
          _lostMisplacedController.text.isEmpty
              ? '0'
              : _lostMisplacedController.text,
        ),
        closingBalance: _closingBalance,
        relatedTransactions: [],
        remark: _remarkController.text.trim(),
      );

      context.read<DbalanceBloc>().add(CreateBalanceEvent(newBalance));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('လက်ကျန်စာရင်း အသစ်ထည့်မည်')),
      body: BlocListener<DbalanceBloc, DbalanceState>(
        listener: (context, state) {
          if (state is DbalanceActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
          } else if (state is DbalanceFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.error), backgroundColor: Colors.red),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => _selectDate(context),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'နေ့စွဲ',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _openingController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'အဖွင့်လက်ကျန် (ဂါလံ)',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => _calculateClosingBalance(),
                  validator: (value) => value == null || value.isEmpty
                      ? 'အဖွင့်လက်ကျန် ထည့်ပါ'
                      : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _purchasedController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'အဝယ် (ဂါလံ)',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => _calculateClosingBalance(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _soldController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'အရောင်း (ဂါလံ)',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => _calculateClosingBalance(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _selfUseController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'ကိုယ်သုံး/စက်သုံး (ဂါလံ)',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => _calculateClosingBalance(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _lostMisplacedController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'ပျောက်/အလွဲ (ဂါလံ)',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => _calculateClosingBalance(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Card(
                  color: Colors.teal.shade50,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'တွက်ချက်ရရှိသော အပိတ်လက်ကျန်:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          '$_closingBalance ဂါလံ',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.teal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _remarkController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'မှတ်ချက်',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                BlocBuilder<DbalanceBloc, DbalanceState>(
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal,
                        ),
                        onPressed: state is DbalanceLoading
                            ? null
                            : _submitForm,
                        child: state is DbalanceLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'စာရင်းသိမ်းဆည်းမည်',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
