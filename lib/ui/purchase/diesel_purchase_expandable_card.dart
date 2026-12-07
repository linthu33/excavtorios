import 'package:excaui/models/diesel_purchase_model.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';

class DieselPurchaseExpandableCard extends StatelessWidget {
  final DieselPurchase purchase;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const DieselPurchaseExpandableCard({
    Key? key,
    required this.purchase,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dateText = purchase.date != null
        ? '${purchase.date!.day}-${purchase.date!.month}-${purchase.date!.year}'
        : '-';

    return ExcaCard(
      color: ExcaColors.yellowSoft,
      borderColor: ExcaColors.yellowBorder,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row (ပုံအတိုင်း)
          Row(
            children: [
              const ExcaIconBox(icon: Icons.local_shipping_rounded),
              const SizedBox(width: 10),
              const ExcaStatusPill(label: 'ဖြည့်သွင်း'),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      purchase.transactionId.isEmpty
                          ? 'ကုန်ကျစရိတ်မှတ်တမ်း'
                          : purchase.transactionId,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${purchase.purchasedGallons} ဂါလံ',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ExcaStatusPill(
                    label: purchase.creditAmount > 0 ? 'အကြွေး' : 'ပေးပြီး',
                    color: purchase.creditAmount > 0
                        ? ExcaColors.expense
                        : ExcaColors.income,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    dateText,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Amount Rows
          _buildAmountTile(
            Icons.local_gas_station_outlined,
            '၁ဂါလံ ဝယ်ဈေး',
            '${excaMoney(purchase.buyingPricePerGallon)} ကျပ်',
          ),
          _buildAmountTile(
            Icons.payments_outlined,
            'စုစုပေါင်းကုန်ကျ',
            '${excaMoney(purchase.totalCost)} ကျပ်',
            valueColor: ExcaColors.expense,
          ),
          _buildAmountTile(
            Icons.account_balance_wallet_outlined,
            'ပေးချေပြီးငွေ',
            '${excaMoney(purchase.paidAmount)} ကျပ်',
            valueColor: ExcaColors.income,
          ),
          if (purchase.creditAmount > 0)
            _buildAmountTile(
              Icons.warning_amber_rounded,
              'ရရန်ကျန်ငွေ (အကြွေး)',
              '${excaMoney(purchase.creditAmount)} ကျပ်',
              valueColor: ExcaColors.expense,
            ),

          // မှတ်ချက်
          if (purchase.remark.isNotEmpty) ...[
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
                'မှတ်ချက်: ${purchase.remark}',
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

  Widget _buildAmountTile(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 15, color: Colors.black54),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: Colors.grey[700]),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: valueColor ?? Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
