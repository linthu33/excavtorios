import 'package:excaui/models/diesel_sale_model.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';

class DieselSaleExpandableCard extends StatelessWidget {
  final DieselSale sale;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const DieselSaleExpandableCard({
    Key? key,
    required this.sale,
    required this.onEdit,
    required this.onDelete,
  }) : super(key: key);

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
          // Header (ပုံအတိုင်း)
          Row(
            children: [
              const ExcaIconBox(icon: Icons.receipt_long),
              const SizedBox(width: 10),
              const ExcaStatusPill(label: 'စာချုပ်'),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      sale.transactionId.isEmpty
                          ? 'စာချုပ်မှတ်တမ်း'
                          : sale.transactionId,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'A-လည်ပတ်နှုန်း: ${sale.soldGallons} ဂါလံ',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black54,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  ExcaStatusPill(
                    label: sale.creditAmount > 0 ? 'ရရန်ကျန်' : 'ပေးပြီး',
                    color: sale.creditAmount > 0
                        ? ExcaColors.expense
                        : ExcaColors.income,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    sale.date != null
                        ? '${sale.date!.day}-${sale.date!.month}-${sale.date!.year}'
                        : '-',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '${excaMoney(sale.totalRevenue)} ကျပ်',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Detail Rows (ပုံအတိုင်း စာရင်းအင်္ဂါရပ်များ)
          _buildDetailRow(Icons.person_outline, 'ဖောက်သည်',
              sale.customerName.isEmpty ? '-' : sale.customerName),
          _buildDetailRow(
            Icons.local_gas_station_outlined,
            'အရောင်းပမာဏ',
            '${sale.soldGallons} ဂါလံ',
          ),
          _buildDetailRow(
            Icons.sell_outlined,
            '၁ဂါလံရောင်းဈေး',
            '${excaMoney(sale.sellingPricePerGallon)} ကျပ်',
          ),
          _buildDetailRow(
            Icons.savings_outlined,
            '၁ဂါလံအရင်းဈေး',
            '${excaMoney(sale.costPricePerGallon)} ကျပ်',
          ),
          _buildDetailRow(
            Icons.payment_outlined,
            'ပေးချေငွေ',
            '${excaMoney(sale.paidAmount)} ကျပ်',
            valueColor: ExcaColors.income,
          ),
          _buildDetailRow(
            Icons.error_outline,
            'ရရန်ကျန်ငွေ (အကြွေး)',
            '${excaMoney(sale.creditAmount)} ကျပ်',
            valueColor:
                sale.creditAmount > 0 ? ExcaColors.expense : ExcaColors.income,
          ),
          _buildDetailRow(
            Icons.trending_up,
            'အမြတ်',
            '${excaMoney(sale.profit)} ကျပ်',
            valueColor: ExcaColors.profit,
          ),

          // မှတ်ချက်
          if (sale.remark.isNotEmpty) ...[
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
                'မှတ်ချက်: ${sale.remark}',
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

  Widget _buildDetailRow(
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
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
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
