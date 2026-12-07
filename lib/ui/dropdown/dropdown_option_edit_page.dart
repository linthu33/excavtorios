import 'package:excaui/models/dropdown_option_model.dart';
import 'package:excaui/repo/dropdown_repository.dart';
import 'package:excaui/ui/dropdown/dropdown_option_form.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';

/// Dropdown option ပြင်ဆင်မည် (အရင် edit page များနဲ့ ပုံစံတူ)
class DropdownOptionEditPage extends StatelessWidget {
  final DropdownOption option;

  const DropdownOptionEditPage({super.key, required this.option});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: ExcaHubAppBar(
        title: 'Dropdown ပြင်ဆင်မည်',
        subtitle: option.name,
      ),
      body: DropdownOptionForm(
        category: option.category,
        option: option,
        onSave: ({
          required name,
          required code,
          required sortOrder,
          required isActive,
        }) async {
          await DropdownRepository().updateOption(
            option.category,
            option.id,
            name: name,
            code: code,
            sortOrder: sortOrder,
            isActive: isActive,
          );
        },
      ),
    );
  }
}
