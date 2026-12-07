import 'package:excaui/bloc/purchase/bloc/dpurchase_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:excaui/models/diesel_purchase_model.dart';

class DieselPurchaseEditPage extends StatefulWidget {
  final DieselPurchase purchase;

  const DieselPurchaseEditPage({Key? key, required this.purchase})
    : super(key: key);

  @override
  State<DieselPurchaseEditPage> createState() => _DieselPurchaseEditPageState();
}

class _DieselPurchaseEditPageState extends State<DieselPurchaseEditPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _purchasedGallonsController;
  late TextEditingController _buyingPriceController;
  late TextEditingController _transportCostController;
  late TextEditingController _otherExpenseController;
  late TextEditingController _paidAmountController;
  late TextEditingController _remarkController;

  num _totalPurchaseCost = 0;
  num _totalCost = 0;
  num _creditAmount = 0;

  @override
  void initState() {
    super.initState();
    _purchasedGallonsController = TextEditingController(
      text: widget.purchase.purchasedGallons.toString(),
    );
    _buyingPriceController = TextEditingController(
      text: widget.purchase.buyingPricePerGallon.toString(),
    );
    _transportCostController = TextEditingController(
      text: widget.purchase.transportCost.toString(),
    );
    _otherExpenseController = TextEditingController(
      text: widget.purchase.otherExpense.toString(),
    );
    _paidAmountController = TextEditingController(
      text: widget.purchase.paidAmount.toString(),
    );
    _remarkController = TextEditingController(text: widget.purchase.remark);

    _calculateAmounts();
  }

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
      final updatedPurchase = DieselPurchase(
        id: widget.purchase.id,
        transactionId: widget.purchase.transactionId,
        date: widget.purchase.date,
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

      context.read<DpurchaseBloc>().add(
        UpdatePurchaseEvent(id: widget.purchase.id, purchase: updatedPurchase),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ပြင်ဆင်မည် - ${widget.purchase.transactionId}'),
      ),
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
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _purchasedGallonsController,
                        keyboardType: TextInputType.number,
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
                        keyboardType: TextInputType.number,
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
                        keyboardType: TextInputType.number,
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
                        keyboardType: TextInputType.number,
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
                  keyboardType: TextInputType.number,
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
