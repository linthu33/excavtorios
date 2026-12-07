import 'package:excaui/models/diesel_balance_model.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';

class DieselBalanceExpandableCard extends StatelessWidget {
  final DieselBalance balance;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const DieselBalanceExpandableCard({
    Key? key,
    required this.balance,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // လက်ကျန်နှုန်း အပြောင်းအလဲ (တိုး/လျှော့)
    final num change = balance.closingBalance - balance.openingBalance;
    final Color changeColor =
        change >= 0 ? ExcaColors.income : ExcaColors.expense;

    return ExcaCard(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              const ExcaIconBox(icon: Icons.account_balance_wallet_outlined),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'ငွေစာရင်းစိစစ်ခြင်း',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      balance.date != null
                          ? '${balance.date!.day}-${balance.date!.month}-${balance.date!.year}'
                          : 'ရက်စွဲမရှိ',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              ExcaStatusPill(
                label: change >= 0 ? 'တိုးလာ' : 'လျှော့သွား',
                color: changeColor,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // လက်ကျန် အဓိက ခြုံငုံချက်
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ExcaColors.yellowSoft,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: ExcaColors.yellowBorder),
            ),
            child: Column(
              children: [
                Text(
                  'လက်ကျန်အဆုံးမှတ်',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Colors.grey[700],
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${excaMoney(balance.closingBalance)} ကျပ်',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.black87,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${change >= 0 ? '↑' : '↓'} ${excaMoney(change.abs())} ကျပ်',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: changeColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Detail Rows
          _buildAmountRow('လက်ကျန်အစမှတ်', balance.openingBalance),
          _buildAmountRow('ဝယ်ယူမှု (အဝယ်)', balance.purchased,
              valueColor: ExcaColors.income),
          _buildAmountRow('ရောင်းချမှု (အရောင်း)', balance.sold,
              valueColor: ExcaColors.profit),
          _buildAmountRow('ကိုယ်တိုင်သုံး', balance.selfUse,
              valueColor: ExcaColors.pending),
          _buildAmountRow('ပျောက်ဆုံးမှု', balance.lostMisplaced,
              valueColor: ExcaColors.expense),

          // မှတ်ချက်
          if (balance.remark.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: ExcaColors.border),
              ),
              child: Text(
                'မှတ်ချက်: ${balance.remark}',
                style: TextStyle(color: Colors.grey[800], fontSize: 12),
              ),
            ),
          ],

          const SizedBox(height: 10),
          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ExcaYellowButton(
                  label: 'ပြင်မည်',
                  fontWeight: FontWeight.w800,
                  onTap: onEdit,
                ),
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

  Widget _buildAmountRow(String label, num value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
          ),
          Expanded(
            flex: 3,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                '${excaMoney(value)} ကျပ်',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: valueColor ?? Colors.black87,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
