import 'package:excaui/models/dropdown_option_model.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';

/// Create / Edit နှစ်ခုလုံးသုံးမည့် မျှဝေ form
class DropdownOptionForm extends StatefulWidget {
  final String category;
  final DropdownOption? option;
  final Future<void> Function({
    required String name,
    required String code,
    required int sortOrder,
    required bool isActive,
  }) onSave;

  const DropdownOptionForm({
    super.key,
    required this.category,
    required this.onSave,
    this.option,
  });

  @override
  State<DropdownOptionForm> createState() => _DropdownOptionFormState();
}

class _DropdownOptionFormState extends State<DropdownOptionForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _codeController;
  late final TextEditingController _sortController;
  bool _isActive = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.option?.name ?? '');
    _codeController = TextEditingController(text: widget.option?.code ?? '');
    _sortController = TextEditingController(
      text: (widget.option?.sortOrder ?? 0).toString(),
    );
    _isActive = widget.option?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    _sortController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _saving) return;
    setState(() => _saving = true);
    try {
      await widget.onSave(
        name: _nameController.text.trim(),
        code: _codeController.text.trim(),
        sortOrder: int.tryParse(_sortController.text.trim()) ?? 0,
        isActive: _isActive,
      );
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: ExcaColors.expense,
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = dropdownCategoryLabels[widget.category] ?? widget.category;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcaCard(
              child: Text(
                'အမျိုးအစား: $label — ဒီမှာ ထည့်သွင်းထားသော option များကို နေ့စဉ်အလုပ်အချက်အလက် (Create/Edit Record) မှာ ရွေးချယ်နိုင်ပါမည်။',
                style: TextStyle(fontSize: 12, color: Colors.grey[700]),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'အမည် (ပြသမည့်စာသား) *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.label_outline),
              ),
              validator: (v) => v == null || v.trim().isEmpty
                  ? 'အမည် ထည့်သွင်းပေးပါ။'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _codeController,
              decoration: const InputDecoration(
                labelText: 'Code (Dropdown value — မဖြစ်မနေ မဟုတ်ပါ)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.code),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _sortController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'အစီအစဉ် (Sort order)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.sort),
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              title: const Text('အသုံးပြုနိုင်သည် (Active)'),
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
            ),
            const SizedBox(height: 16),
            ExcaYellowButton(
              icon: Icons.save_outlined,
              label: widget.option == null
                  ? 'Dropdown အသစ် သိမ်းဆည်းမည်'
                  : 'ပြင်ဆင်ချက်များ သိမ်းဆည်းမည်',
              onTap: _saving ? null : _submit,
            ),
            if (_saving)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      ),
    );
  }
}
