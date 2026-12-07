import 'package:excaui/bloc/purchase/bloc/dpurchase_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:excaui/models/diesel_purchase_model.dart';

class DieselPurchaseCreatePage extends StatefulWidget {
  const DieselPurchaseCreatePage({Key? key}) : super(key: key);

  @override
  State<DieselPurchaseCreatePage> createState() =>
      _DieselPurchaseCreatePageState();
}

class _DieselPurchaseCreatePageState extends State<DieselPurchaseCreatePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _purchasedGallonsController =
      TextEditingController();
  final TextEditingController _buyingPriceController = TextEditingController();
  final TextEditingController _transportCostController =
      TextEditingController();
  final TextEditingController _otherExpenseController = TextEditingController();
  final TextEditingController _paidAmountController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();

  DateTime _selectedDate = DateTime.now();

  num _totalPurchaseCost = 0;
  num _totalCost = 0;
  num _creditAmount = 0;

  void _calculateAmounts() {
    final gallons = num.tryParse(_purchasedGallonsController.text) ?? 0;
    final price = num.tryParse(_buyingPriceController.text) ?? 0;
    final transport = num.tryParse(_transportCostController.text) ?? 0;
    final other = num.tryParse(_otherExpenseController.text) ?? 0;
    final paid = num.tryParse(_paidAmountController.text) ?? 0;

    setState(() {
      _totalPurchaseCost = gallons * price;
      _totalCost = _totalPurchaseCost + transport + other;
      _creditAmount = _totalCost - paid;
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
    _purchasedGallonsController.dispose();
    _buyingPriceController.dispose();
    _transportCostController.dispose();
    _otherExpenseController.dispose();
    _paidAmountController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newPurchase = DieselPurchase(
        id: '',
        transactionId: '',
        date: _selectedDate,
        purchasedGallons: num.parse(_purchasedGallonsController.text),
        buyingPricePerGallon: num.parse(_buyingPriceController.text),
        totalPurchaseCost: _totalPurchaseCost,
        transportCost: num.parse(
          _transportCostController.text.isEmpty
              ? '0'
              : _transportCostController.text,
        ),
        otherExpense: num.parse(
          _otherExpenseController.text.isEmpty
              ? '0'
              : _otherExpenseController.text,
        ),
        totalCost: _totalCost,
        paidAmount: num.parse(
          _paidAmountController.text.isEmpty ? '0' : _paidAmountController.text,
        ),
        creditAmount: _creditAmount,
        remark: _remarkController.text.trim(),
      );

      context.read<DpurchaseBloc>().add(CreatePurchaseEvent(newPurchase));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('အဝယ်စာရင်း အသစ်ထည့်မည်')),
      body: BlocListener<DpurchaseBloc, DpurchaseState>(
        listener: (context, state) {
          if (state is DpurchaseActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(context);
          } else if (state is DpurchaseFailure) {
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
                      labelText: 'ရက်စွဲ',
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
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _purchasedGallonsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'ဝယ်ယူပမာဏ (ဂါလံ)',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => _calculateAmounts(),
                        validator: (value) => value == null || value.isEmpty
                            ? 'ပမာဏ ထည့်ပါ'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _buyingPriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: '၁ ဂါလံဝယ်ဈေး',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => _calculateAmounts(),
                        validator: (value) => value == null || value.isEmpty
                            ? 'ဝယ်ဈေး ထည့်ပါ'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _transportCostController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'သယ်ယူခ',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => _calculateAmounts(),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _otherExpenseController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'အခြားစရိတ်',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => _calculateAmounts(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _paidAmountController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'ပေးချေငွေ',
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) => _calculateAmounts(),
                ),
                const SizedBox(height: 16),
                Card(
                  color: Colors.orange.shade50,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('စုစုပေါင်းဝယ်ဖိုး:'),
                            Text(
                              '$_totalPurchaseCost ကျပ်',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('စုစုပေါင်းကုန်ကျစရိတ်:'),
                            Text(
                              '$_totalCost ကျပ်',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.blue,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('ပေးရန်ကျန်ငွေ (အကြွေး):'),
                            Text(
                              '$_creditAmount ကျပ်',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ],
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
                BlocBuilder<DpurchaseBloc, DpurchaseState>(
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        onPressed: state is DpurchaseLoading
                            ? null
                            : _submitForm,
                        child: state is DpurchaseLoading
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
