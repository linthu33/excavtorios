// ============================================================
// 📌 Dropdown Manager Page
// - dropdown_data.json မှ MongoDB သို့ ပြောင်းထားသော option များကို
//   အရင် CRUD page များ၏ စတိုင်အတိုင်း စီမံခန့်ခွဲမည်
// ============================================================
import 'package:excaui/models/dropdown_option_model.dart';
import 'package:excaui/repo/dropdown_repository.dart';
import 'package:excaui/ui/dropdown/dropdown_option_card.dart';
import 'package:excaui/ui/dropdown/dropdown_option_create_page.dart';
import 'package:excaui/ui/dropdown/dropdown_option_edit_page.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';

class DropdownManagerPage extends StatefulWidget {
  const DropdownManagerPage({super.key});

  @override
  State<DropdownManagerPage> createState() => _DropdownManagerPageState();
}

class _DropdownManagerPageState extends State<DropdownManagerPage> {
  final DropdownRepository _repo = DropdownRepository();
  String _category = dropdownCategories.first;
  late Future<List<DropdownOption>> _optionsFuture;

  @override
  void initState() {
    super.initState();
    _optionsFuture = _repo.fetchCategory(_category);
  }

  void _refresh() {
    setState(() {
      _optionsFuture = _repo.fetchCategory(_category);
    });
  }

  void _selectCategory(String category) {
    setState(() {
      _category = category;
      _optionsFuture = _repo.fetchCategory(category);
    });
  }

  Future<void> _openCreate() async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DropdownOptionCreatePage(category: _category),
      ),
    );
    if (changed == true) _refresh();
  }

  Future<void> _openEdit(DropdownOption option) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DropdownOptionEditPage(option: option),
      ),
    );
    if (changed == true) _refresh();
  }

  Future<void> _confirmDelete(DropdownOption option) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Dropdown ဖျက်ရန်'),
        content: Text('"${option.name}" ကို ဖျက်ရန် သေချာပါသလား?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('မလုပ်တော့ပါ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text(
              'ဖျက်မည်',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await _repo.deleteOption(_category, option.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dropdown option ဖျက်သိမ်းပြီးပါပြီ။'),
          backgroundColor: Colors.green,
        ),
      );
      _refresh();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: ExcaColors.expense,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(
        title: 'Dropdown စီမံခန့်ခွဲမှု',
        subtitle: 'MongoDB မှ အချက်အလက်များ',
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'dropdown_fab',
        backgroundColor: ExcaColors.yellow,
        foregroundColor: Colors.black87,
        icon: const Icon(Icons.add),
        label: const Text(
          'Option အသစ်',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: _openCreate,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category ရွေးချယ်ရန် Chip များ (အရင် Admin approval filter များလို)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: Wrap(
              spacing: 8,
              children: dropdownCategories.map((category) {
                final selected = category == _category;
                return ChoiceChip(
                  label: Text(
                    dropdownCategoryLabels[category] ?? category,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.black87 : Colors.grey[700],
                    ),
                  ),
                  selected: selected,
                  selectedColor: ExcaColors.yellow,
                  onSelected: (_) => _selectCategory(category),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => _refresh(),
              child: FutureBuilder<List<DropdownOption>>(
                future: _optionsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return ListView(
                      children: [
                        const SizedBox(height: 80),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Text(
                                  '${snapshot.error}',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.red),
                                ),
                                const SizedBox(height: 12),
                                ExcaYellowButton(
                                  icon: Icons.refresh,
                                  label: 'ပြန်ကြိုးစားမည်',
                                  onTap: _refresh,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  final options = snapshot.data ?? const <DropdownOption>[];
                  if (options.isEmpty) {
                    return ListView(
                      children: [
                        const SizedBox(height: 80),
                        Center(
                          child: Text(
                            '${dropdownCategoryLabels[_category] ?? _category} မရှိသေးပါ။ + Option အသစ်ကို နှိပ်၍ ထည့်ပါ။',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey[700]),
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 6, bottom: 90),
                    itemCount: options.length,
                    itemBuilder: (context, index) {
                      final option = options[index];
                      return DropdownOptionCard(
                        option: option,
                        onEdit: () => _openEdit(option),
                        onDelete: () => _confirmDelete(option),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
