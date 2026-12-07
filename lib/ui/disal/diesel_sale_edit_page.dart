import 'package:excaui/bloc/dsale/bloc/dsale_bloc.dart';
import 'package:excaui/models/diesel_sale_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DieselSaleEditPage extends StatefulWidget {
  final DieselSale sale;

  const DieselSaleEditPage({Key? key, required this.sale}) : super(key: key);

  @override
  State<DieselSaleEditPage> createState() => _DieselSaleEditPageState();
}

class _DieselSaleEditPageState extends State<DieselSaleEditPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _customerNameController;
  late TextEditingController _soldGallonsController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _costPriceController;
  late TextEditingController _paidAmountController;
  late TextEditingController _remarkController;

  num _totalRevenue = 0;
  num _creditAmount = 0;
  num _profit = 0;

  @override
  void initState() {
    super.initState();
    _customerNameController = TextEditingController(
      text: widget.sale.customerName,
    );
    _soldGallonsController = TextEditingController(
      text: widget.sale.soldGallons.toString(),
    );
    _sellingPriceController = TextEditingController(
      text: widget.sale.sellingPricePerGallon.toString(),
    );
    _costPriceController = TextEditingController(
      text: widget.sale.costPricePerGallon.toString(),
    );
    _paidAmountController = TextEditingController(
      text: widget.sale.paidAmount.toString(),
    );
    _remarkController = TextEditingController(text: widget.sale.remark);

    _calculateAmounts();
  }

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
      final updatedSale = DieselSale(
        id: widget.sale.id,
        transactionId: widget.sale.transactionId,
        date: widget.sale.date,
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

      context.read<DsaleBloc>().add(
        UpdateSaleEvent(id: widget.sale.id, sale: updatedSale),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ပြင်ဆင်မည် - ${widget.sale.transactionId}')),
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
            ); // ပြင်ဆင်ပြီးပါက List စာမျက်နှာသို့ ပြန်သွားမည်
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
                TextFormField(
                  controller: _customerNameController,
                  decoration: const InputDecoration(
                    labelText: 'ဖောက်သည်အမည်',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) => value == null || value.isEmpty
                      ? 'ဖောက်သည်အမည် ထည့်ပါ'
                      : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _soldGallonsController,
                        keyboardType: TextInputType.number,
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
                        keyboardType: TextInputType.number,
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
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _costPriceController,
                        keyboardType: TextInputType.number,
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
                        keyboardType: TextInputType.number,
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
                TextFormField(
                  controller: _remarkController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'မှတ်ချက်',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                BlocBuilder<DsaleBloc, DsaleState>(
                  builder: (context, state) {
                    return SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        onPressed: state is DsaleLoading ? null : _submitForm,
                        child: state is DsaleLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                'ပြင်ဆင်ချက်များ သိမ်းဆည်းမည်',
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
