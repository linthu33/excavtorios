import 'package:excaui/models/dropdown_option_model.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';

/// Dropdown option တစ်ခုအတွက် ကတ် — အရင် expandable card များ၏ စတိုင်အတိုင်း
class DropdownOptionCard extends StatelessWidget {
  final DropdownOption option;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const DropdownOptionCard({
    super.key,
    required this.option,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return ExcaCard(
      color: ExcaColors.yellowSoft,
      borderColor: ExcaColors.yellowBorder,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcaIconBox(
                icon: option.category == 'customers'
                    ? Icons.people_outline
                    : option.category == 'machines'
                        ? Icons.precision_manufacturing_outlined
                        : Icons.category_outlined,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      option.name,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                    ),
                    if (option.code.isNotEmpty)
                      Text(
                        'Code: ${option.code}',
                        style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                      ),
                  ],
                ),
              ),
              ExcaStatusPill(
                label: option.isGlobal ? 'အားလုံး' : 'ကိုယ်ပိုင်',
                color: option.isGlobal ? ExcaColors.profit : ExcaColors.yellow,
              ),
            ],
          ),
          if (!option.isActive)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: ExcaStatusPill(
                label: 'ပိတ်ထားသည်',
                color: ExcaColors.expense,
              ),
            ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ExcaYellowButton(label: 'ပြင်မည်', onTap: onEdit),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    onTap: onDelete,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: ExcaColors.expense),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: ExcaColors.expense,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'ဖျက်မည်',
                            style: TextStyle(
                              color: ExcaColors.expense,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
