import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:excaui/bloc/dbalance/bloc/dbalance_bloc.dart';
import 'package:excaui/models/diesel_balance_model.dart';

class DieselBalanceEditPage extends StatefulWidget {
  final DieselBalance balance;

  const DieselBalanceEditPage({Key? key, required this.balance})
    : super(key: key);

  @override
  State<DieselBalanceEditPage> createState() => _DieselBalanceEditPageState();
}

class _DieselBalanceEditPageState extends State<DieselBalanceEditPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _openingController;
  late TextEditingController _purchasedController;
  late TextEditingController _soldController;
  late TextEditingController _selfUseController;
  late TextEditingController _lostMisplacedController;
  late TextEditingController _remarkController;

  num _closingBalance = 0;

  @override
  void initState() {
    super.initState();
    _openingController = TextEditingController(
      text: widget.balance.openingBalance.toString(),
    );
    _purchasedController = TextEditingController(
      text: widget.balance.purchased.toString(),
    );
    _soldController = TextEditingController(
      text: widget.balance.sold.toString(),
    );
    _selfUseController = TextEditingController(
      text: widget.balance.selfUse.toString(),
    );
    _lostMisplacedController = TextEditingController(
      text: widget.balance.lostMisplaced.toString(),
    );
    _remarkController = TextEditingController(text: widget.balance.remark);

    _calculateClosingBalance();
  }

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
      final updatedBalance = DieselBalance(
        id: widget.balance.id,
        date: widget.balance.date,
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
        relatedTransactions: widget.balance.relatedTransactions,
        remark: _remarkController.text.trim(),
      );

      context.read<DbalanceBloc>().add(
        UpdateBalanceEvent(id: widget.balance.id, balance: updatedBalance),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('လက်ကျန်စာရင်း ပြင်ဆင်မည်')),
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
                TextFormField(
                  controller: _openingController,
                  keyboardType: TextInputType.number,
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
                        keyboardType: TextInputType.number,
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
                        keyboardType: TextInputType.number,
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
                        keyboardType: TextInputType.number,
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
                        keyboardType: TextInputType.number,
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
