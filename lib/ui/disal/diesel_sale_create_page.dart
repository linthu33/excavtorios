import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:excaui/bloc/dsale/bloc/dsale_bloc.dart';
import 'package:excaui/models/diesel_sale_model.dart';

class DieselSaleCreatePage extends StatefulWidget {
  const DieselSaleCreatePage({Key? key}) : super(key: key);

  @override
  State<DieselSaleCreatePage> createState() => _DieselSaleCreatePageState();
}

class _DieselSaleCreatePageState extends State<DieselSaleCreatePage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _soldGallonsController = TextEditingController();
  final TextEditingController _sellingPriceController = TextEditingController();
  final TextEditingController _costPriceController = TextEditingController();
  final TextEditingController _paidAmountController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();

  DateTime _selectedDate = DateTime.now();

  num _totalRevenue = 0;
  num _creditAmount = 0;
  num _profit = 0;

  void _calculateAmounts() {
    final gallons = num.tryParse(_soldGallonsController.text) ?? 0;
    final sellPrice = num.tryParse(_sellingPriceController.text) ?? 0;
    final costPrice = num.tryParse(_costPriceController.text) ?? 0;
    final paid = num.tryParse(_paidAmountController.text) ?? 0;

    setState(() {
      _totalRevenue = gallons * sellPrice;
      _creditAmount = _totalRevenue - paid;
      _profit = _totalRevenue - (gallons * costPrice);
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
    _customerNameController.dispose();
    _soldGallonsController.dispose();
    _sellingPriceController.dispose();
    _costPriceController.dispose();
    _paidAmountController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newSale = DieselSale(
        id: '', // Backend မှ _id Auto ထွက်မည်
        transactionId: '', // Backend မှ SAL-xxx Auto ထုတ်ပေးမည်
        date: _selectedDate,
        customerName: _customerNameController.text.trim(),
        soldGallons: num.parse(_soldGallonsController.text),
        sellingPricePerGallon: num.parse(_sellingPriceController.text),
        costPricePerGallon: num.parse(_costPriceController.text),
        totalRevenue: _totalRevenue,
        paidAmount: num.parse(
          _paidAmountController.text.isEmpty ? '0' : _paidAmountController.text,
        ),
        creditAmount: _creditAmount,
        profit: _profit,
        remark: _remarkController.text.trim(),
      );

      context.read<DsaleBloc>().add(CreateSaleEvent(newSale));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('အရောင်းစာရင်း အသစ်ထည့်မည်')),
      body: BlocListener<DsaleBloc, DsaleState>(
        listener: (context, state) {
          if (state is DsaleActionSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.pop(
              context,
            ); // သိမ်းဆည်းပြီးပါက List စာမျက်နှာသို့ ပြန်သွားမည်
          } else if (state is DsaleFailure) {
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
                // ရက်စွဲ ရွေးချယ်မှု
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

                // ဖောက်သည်အမည်
                TextFormField(
                  controller: _customerNameController,
                  decoration: const InputDecoration(
                    labelText: 'ဖောက်သည်အမည်',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'ဖောက်သည်အမည် ထည့်ပါ'
                      : null,
                ),
                const SizedBox(height: 16),

                // ရောင်းပမာဏ နှင့် ၁ ဂါလံရောင်းဈေး
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _soldGallonsController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'ရောင်းပမာဏ (ဂါလံ)',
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
                        controller: _sellingPriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: '၁ ဂါလံရောင်းဈေး',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => _calculateAmounts(),
                        validator: (value) => value == null || value.isEmpty
                            ? 'ရောင်းဈေး ထည့်ပါ'
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // ၁ ဂါလံဝယ်ဈေးအရင်း နှင့် ပေးချေငွေ
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _costPriceController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: '၁ ဂါလံဝယ်ဈေးအရင်း',
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (_) => _calculateAmounts(),
                        validator: (value) => value == null || value.isEmpty
                            ? 'ဝယ်ဈေး ထည့်ပါ'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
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
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // တွက်ချက်ရရှိသော အချက်အလက်များပြသသည့် Card
                Card(
                  color: Colors.blue.shade50,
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
                            const Text('ရောင်းရငွေစုစုပေါင်း:'),
                            Text(
                              '$_totalRevenue ကျပ်',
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
                            const Text('အကြွေးကျန်ငွေ:'),
                            Text(
                              '$_creditAmount ကျပ်',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('ခန့်မှန်းအမြတ်:'),
                            Text(
                              '$_profit ကျပ်',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // မှတ်ချက်
                TextFormField(
                  controller: _remarkController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'မှတ်ချက်',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),

                // Submit Button
                BlocBuilder<DsaleBloc, DsaleState>(
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                        ),
                        onPressed: state is DsaleLoading ? null : _submitForm,
                        child: state is DsaleLoading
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
