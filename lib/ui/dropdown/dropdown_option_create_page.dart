import 'package:excaui/models/dropdown_option_model.dart';
import 'package:excaui/repo/dropdown_repository.dart';
import 'package:excaui/ui/dropdown/dropdown_option_form.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';

/// Dropdown option အသစ်ထည့်မည် (အရင် create page များနဲ့ ပုံစံတူ)
class DropdownOptionCreatePage extends StatelessWidget {
  final String category;

  const DropdownOptionCreatePage({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: ExcaHubAppBar(
        title: 'Dropdown အသစ်ထည့်မည်',
        subtitle: dropdownCategoryLabels[category] ?? category,
      ),
      body: DropdownOptionForm(
        category: category,
        onSave: ({
          required name,
          required code,
          required sortOrder,
          required isActive,
        }) async {
          await DropdownRepository().createOption(
            category,
            name: name,
            code: code,
            sortOrder: sortOrder,
          );
        },
      ),
    );
  }
}
