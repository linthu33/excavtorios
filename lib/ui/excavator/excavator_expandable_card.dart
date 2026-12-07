import 'package:excaui/models/excavator_res_model.dart';
import 'package:excaui/repo/excavator_repository.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:excaui/utils/location_picker_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ExcavatorExpandableCard extends StatelessWidget {
  final ExcavatorDailyRecord record;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback? onPaymentAdded;
  final bool expenseView; // "စရိတ်ပါ" filter view — စရိတ်ဆိုင်ရာ field များသာ ပြမည်

  const ExcavatorExpandableCard({
    Key? key,
    required this.record,
    required this.onEdit,
    required this.onDelete,
    this.onPaymentAdded,
    this.expenseView = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final Color receivableColor = record.receivableAmount > 0
        ? ExcaColors.expense
        : ExcaColors.income;
    final Color profitColor = record.dailyProfit >= 0
        ? ExcaColors.profit
        : ExcaColors.expense;

    // ================= စရိတ်ပါ View =================
    // ဖော်ပြချက် — စက်အမည် / work hour / ကုန်ကျစရိတ်အမျိုးအစား /
    // ရငွေ / ကုန်ကျငွေ / အမြတ် (ကျန်တာများ ဖယ်ထားသည်)
    if (expenseView) {
      final String expenseTypes = [
        if (record.dieselCost > 0) 'ဆီဖိုး',
        if (record.otherExpenses > 0) 'အခြားစရိတ်',
      ].join(' + ');

      return ExcaCard(
        color: ExcaColors.yellowSoft,
        borderColor: ExcaColors.yellowBorder,
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // စက်အမည်
            Row(
              children: [
                const ExcaIconBox(icon: Icons.precision_manufacturing),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    record.machine.machineName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const ExcaStatusPill(
                  label: 'စရိတ်ပါ',
                  color: ExcaColors.pending,
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Work hour / ကုန်ကျစရိတ်အမျိုးအစား / ကုန်ကျငွေ
            Row(
              children: [
                Expanded(
                  child: _buildDetailTile(
                    Icons.timer_outlined,
                    'အလုပ်အချိန်',
                    '${record.workHours} နာရီ',
                  ),
                ),
                Expanded(
                  child: _buildDetailTile(
                    Icons.category_outlined,
                    'စရိတ်အမျိုးအစား',
                    expenseTypes.isEmpty ? '-' : expenseTypes,
                  ),
                ),
                Expanded(
                  child: _buildDetailTile(
                    Icons.arrow_circle_down,
                    'ကုန်ကျငွေ',
                    '${excaMoney(record.dieselCost + record.otherExpenses)} ကျပ်',
                    valueColor: ExcaColors.expense,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            // ရငွေ / အမြတ်
            Row(
              children: [
                Expanded(
                  child: _buildDetailTile(
                    Icons.payments_outlined,
                    'ရငွေ',
                    '${excaMoney(record.receivedAmount)} ကျပ်',
                    valueColor: ExcaColors.income,
                  ),
                ),
                Expanded(
                  child: _buildDetailTile(
                    Icons.trending_up,
                    'အမြတ်',
                    '${excaMoney(record.dailyProfit)} ကျပ်',
                    valueColor: profitColor,
                  ),
                ),
                Expanded(child: Container()),
              ],
            ),
            const SizedBox(height: 10),
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ExcaYellowButton(
                    label: 'အသေးစိတ်ကြည့်မည်',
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
                            Icon(Icons.delete_outline,
                                size: 18, color: ExcaColors.expense),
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

    // ================= ပုံမှန် View =================
    return ExcaCard(
      color: ExcaColors.yellowSoft,
      borderColor: ExcaColors.yellowBorder,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              const ExcaIconBox(icon: Icons.precision_manufacturing),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const ExcaStatusPill(label: 'အားလုံး'),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            record.machine.machineName,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    // 📍 Project Location — နှိပ်လျှင် Google Maps ကို
                    //    external browser (new tab/app) မှာ ဖွင့်ပေးမည်
                    InkWell(
                      onTap: record.projectLocation.trim().isEmpty
                          ? null
                          : () => LocationPickerHelper.openLocationLink(
                                context,
                                record.projectLocation.trim(),
                              ),
                      child: MouseRegion(
                        cursor: record.projectLocation.trim().isEmpty
                            ? SystemMouseCursors.basic
                            : SystemMouseCursors.click,
                        child: Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: LocationPickerHelper.isLocationLink(
                                      record.projectLocation)
                                  ? Colors.blue
                                  : Colors.black54,
                            ),
                            const SizedBox(width: 2),
                            Expanded(
                              child: Text(
                                record.projectLocation,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: LocationPickerHelper.isLocationLink(
                                          record.projectLocation)
                                      ? Colors.blue
                                      : Colors.black54,
                                  decoration:
                                      LocationPickerHelper.isLocationLink(
                                              record.projectLocation)
                                          ? TextDecoration.underline
                                          : null,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              '${excaMoney(record.totalIncome)} ကျပ်',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: ExcaColors.expense,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Detail Rows
          Row(
            children: [
              Expanded(
                child: _buildDetailTile(
                  Icons.calendar_today_outlined,
                  'ရက်စွဲ',
                  "${record.date.day}-${record.date.month}-${record.date.year}",
                ),
              ),
              Expanded(
                child: _buildDetailTile(
                  Icons.timer_outlined,
                  'အလုပ်အချိန်',
                  '${record.workHours} နာရီ',
                ),
              ),
              Expanded(
                child: _buildDetailTile(
                  Icons.account_balance_wallet_outlined,
                  'ရရန်ကျန်ငွေ',
                  '${excaMoney(record.receivableAmount)}',
                  valueColor: receivableColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _buildDetailTile(
                  Icons.local_gas_station_outlined,
                  'ဆီဖိုး',
                  '${excaMoney(record.dieselCost)} ကျပ်',
                  valueColor: ExcaColors.pending,
                ),
              ),
              Expanded(
                child: _buildDetailTile(
                  Icons.engineering_outlined,
                  'အောပရေတာ',
                  record.operatorName.isEmpty ? '-' : record.operatorName,
                ),
              ),
              Expanded(
                child: _buildDetailTile(
                  Icons.trending_up,
                  'နေ့စဉ်အမြတ်',
                  '${excaMoney(record.dailyProfit)}',
                  valueColor: profitColor,
                ),
              ),
            ],
          ),

          // မှတ်ချက်
          if (record.remark.isNotEmpty) ...[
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
                'မှတ်ချက်: ${record.remark}',
                style: TextStyle(color: Colors.grey[800], fontSize: 12),
              ),
            ),
          ],

          // 💰 ရငွေ မှတ်တမ်း (Payment History)
          if (record.payments.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: ExcaColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.payments_outlined,
                        size: 14,
                        color: ExcaColors.income,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'ရငွေမှတ်တမ်း (${record.payments.length} ကြိမ်)',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  // နောက်ဆုံး ၃ ကြိမ်သာ ပြမည်
                  ...record.payments.reversed.take(3).map(
                        (p) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: Row(
                            children: [
                              Text(
                                p.date == null
                                    ? '-'
                                    : '${p.date!.day}-${p.date!.month}-${p.date!.year}',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(width: 6),
                              if (p.remark.isNotEmpty)
                                Expanded(
                                  child: Text(
                                    p.remark,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.grey[600],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              const Spacer(),
                              Text(
                                '+${excaMoney(p.amount)} ကျပ်',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: ExcaColors.income,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 10),

          // 💰 ရငွေထပ်ဖြည့်ခလုတ် (ရရန်ကျန်ရှိသေးလျှင်)
          if (record.receivableAmount > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SizedBox(
                width: double.infinity,
                child: ExcaYellowButton(
                  icon: Icons.add_card,
                  label: 'ငွေထပ်ဖြည့်မည်',
                  fontWeight: FontWeight.w800,
                  onTap: () => _showAddPaymentDialog(context),
                ),
              ),
            ),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: ExcaYellowButton(
                  label: 'အသေးစိတ်ကြည့်မည်',
                  fontWeight: FontWeight.w800,
                  onTap: onEdit, // နှိပ်လျှင် အသေးစိတ် (Edit Screen) ဖွင့်မည်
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
                          Icon(Icons.delete_outline,
                              size: 18, color: ExcaColors.expense),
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

  // 💰 ငွေထပ်ဖြည့် Dialog — နောက်ဆုံးပေးငွေကို စုစုပေါင်းနှင့် ပေါင်းမည်
  void _showAddPaymentDialog(BuildContext context) {
    final TextEditingController amountCtrl = TextEditingController();
    final TextEditingController remarkCtrl = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ငွေထပ်ဖြည့်မည်'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'စုစုပေါင်းပေးပြီး: ${excaMoney(record.receivedAmount)} ကျပ်',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: ExcaColors.income,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'ရရန်ကျန်: ${excaMoney(record.receivableAmount)} ကျပ်',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: ExcaColors.expense,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: amountCtrl,
                keyboardType: TextInputType.number,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'နောက်ဆုံးပေးလိုက်သော ငွေ (ကျပ်) *',
                ),
                validator: (v) {
                  final n = num.tryParse(v?.trim() ?? '');
                  if (n == null || n <= 0) return 'ငွေပမာဏ မှန်မှန်ကန်ကန် ဖြည့်ပါ';
                  return null;
                },
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: remarkCtrl,
                decoration: const InputDecoration(
                  labelText: 'မှတ်ချက် (Optional)',
                  hintText: 'ဥပမာ - ဒီဇယ်ဖိုးဖြင့်',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('မလုပ်တော့ပါ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: ExcaColors.yellow),
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final navigator = Navigator.of(ctx);
              final messenger = ScaffoldMessenger.of(context);
              try {
                await context
                    .read<ExcavatorRepository>()
                    .addPayment(
                      record.id,
                      num.parse(amountCtrl.text.trim()),
                      remark: remarkCtrl.text.trim(),
                    );
                navigator.pop();
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      'ငွေ ${amountCtrl.text.trim()} ကျပ် ထပ်ဖြည့်ပြီးပါပြီ။',
                    ),
                    backgroundColor: ExcaColors.income,
                  ),
                );
                onPaymentAdded?.call();
              } catch (_) {
                messenger.showSnackBar(
                  const SnackBar(
                    content: Text('ငွေထပ်ဖြည့်ရာတွင် အမှားအယွင်းရှိပါသည်။'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              'ဖြည့်မည်',
              style: TextStyle(color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailTile(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: Colors.black45),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                label,
                style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: valueColor ?? Colors.black87,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
