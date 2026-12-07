import 'package:excaui/models/dashboard_model.dart';
import 'package:excaui/repo/dashboard_repository.dart';
import 'package:excaui/repo/diesel_balance_repository.dart';
import 'package:excaui/repo/diesel_purchase_repository.dart';
import 'package:excaui/repo/diesel_sale_repository.dart';
import 'package:excaui/repo/excavator_repository.dart';
import 'package:excaui/repo/rental_repositories.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:excaui/utils/report_exporter.dart';
import 'package:flutter/material.dart';

/// Screen ၁၀ - အစီရင်ခံစာ (Reports)
/// DB ထဲရှိ လက်ရှိအခြေအနေ data ကို ယူပြီး —
/// Report card ကို နှိပ်၍ Excel / PDF Export လုပ်နိုင်သည်
class ReportsPage extends StatefulWidget {
  const ReportsPage({Key? key}) : super(key: key);

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  int _selectedReport = -1; // မရွေးရသေး
  bool _exporting = false;

  DateTime _startDate = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    1,
  );
  DateTime _endDate = DateTime.now();

  // Report အမျိုးအစားများ — index အလိုက် data ဆွဲမည်
  static const List<(IconData, String)> _reportDefs = [
    (Icons.bar_chart, 'လစဉ်ငွေစာရင်း'),
    (Icons.precision_manufacturing, 'စက်စာရင်း'),
    (Icons.assignment_outlined, 'အလုပ်မှတ်တမ်း'),
    (Icons.local_gas_station_outlined, 'ဒီဇယ်အဝယ်'),
    (Icons.local_shipping_outlined, 'ဒီဇယ်အရောင်း'),
    (Icons.account_balance_outlined, 'လက်ကျန်စာရင်း'),
  ];

  Future<DashboardResponse>? _summaryFuture;

  @override
  void initState() {
    super.initState();
    _summaryFuture = DashboardRepository().getDashboardSummary();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(
        title: 'အစီရင်ခံစာ',
        subtitle: 'DB လက်ရှိ data များကို Excel / PDF Export',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ================= DB လက်ရှိအခြေအနေ =================
            _buildCurrentStatusCard(),
            const SizedBox(height: 14),

            // ================= Report Type ကတ်များ =================
            Text(
              'အစီရင်ခံစာ အမျိုးအစား ရွေးချယ်ပါ',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.4,
              children: [
                for (int i = 0; i < _reportDefs.length; i++)
                  _buildReportCard(
                    icon: _reportDefs[i].$1,
                    label: _reportDefs[i].$2,
                    selected: _selectedReport == i,
                    onTap: () => setState(() => _selectedReport = i),
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // ================= Export ကတ် =================
            ExcaCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.file_download_outlined,
                        size: 18,
                        color: ExcaColors.yellowDark,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _selectedReport >= 0
                              ? '${_reportDefs[_selectedReport].$2} — Export'
                              : 'အစီရင်ခံစာ အမျိုးအစား ရွေးချယ်ပါ',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'ရက်စွဲ အပိုင်းအခြား',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDateField(_startDate, (d) {
                          setState(() {
                            _startDate = d;
                          });
                        }),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          '→',
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                      ),
                      Expanded(
                        child: _buildDateField(_endDate, (d) {
                          setState(() {
                            _endDate = d;
                          });
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: Row(
                      children: [
                        Expanded(child: _buildExportCard(true)),
                        const SizedBox(width: 10),
                        Expanded(child: _buildExportCard(false)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= DB လက်ရှိအခြေအနေ ကတ် =================
  Widget _buildCurrentStatusCard() {
    return ExcaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ExcaIconBox(icon: Icons.insert_chart_outlined),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'လက်ရှိအခြေအနေ (DB မှ)',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.refresh, size: 20),
                onPressed: () {
                  setState(() {
                    _summaryFuture = DashboardRepository().getDashboardSummary();
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          FutureBuilder<DashboardResponse>(
            future: _summaryFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Center(
                    child: SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Data ယူရာတွင် အမှားအယွင်းဖြစ်နေပါသည်။',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                );
              }
              final d = snapshot.data!;
              final String unit = d.financials.labels.unit;
              return Column(
                children: [
                  // စက် အခြေအနေ
                  Row(
                    children: [
                      _buildStatusChip(
                        'စက် စုစုပေါင်း - ${d.machines.total}',
                        ExcaColors.yellowSoft,
                        ExcaColors.yellowDark,
                      ),
                      const SizedBox(width: 6),
                      _buildStatusChip(
                        'အလုပ်လုပ်နေ - ${d.machines.working}',
                        ExcaColors.pending.withOpacity(0.15),
                        ExcaColors.pending,
                      ),
                      const SizedBox(width: 6),
                      _buildStatusChip(
                        'အသင့် - ${d.machines.ready}',
                        ExcaColors.income.withOpacity(0.15),
                        ExcaColors.income,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  _buildSummaryRow(
                    'ဒီလဝင်ငွေ',
                    '${excaMoney(d.financials.monthlyIncome)} $unit',
                    ExcaColors.income,
                  ),
                  _buildSummaryRow(
                    'ဒီလရရှိငွေ',
                    '${excaMoney(d.financials.monthlyReceived)} $unit',
                    ExcaColors.profit,
                  ),
                  _buildSummaryRow(
                    'ဒီလကုန်ကျငွေ',
                    '${excaMoney(d.financials.monthlyExpense)} $unit',
                    ExcaColors.expense,
                  ),
                  _buildSummaryRow(
                    'ဒီလအမြတ်',
                    '${excaMoney(d.financials.monthlyProfit)} $unit',
                    ExcaColors.profit,
                  ),
                  _buildSummaryRow(
                    'ရရန်ကျန်ငွေ',
                    '${excaMoney(d.financials.receivableAmount)} $unit',
                    ExcaColors.pending,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= Report Card =================
  Widget _buildReportCard({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? ExcaColors.yellow : ExcaColors.yellowSoft,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected ? ExcaColors.yellowDark : ExcaColors.yellowBorder,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? Colors.black87 : Colors.black54,
              ),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: Colors.black87,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDateField(DateTime date, ValueChanged<DateTime> onChanged) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: date,
            firstDate: DateTime(2020),
            lastDate: DateTime(2101),
          );
          if (picked != null) onChanged(picked);
        },
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ExcaColors.border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: ExcaColors.yellowDark,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${date.day}-${date.month}-${date.year}',
                  style: const TextStyle(fontSize: 11),
                ),
              ),
              const Icon(
                Icons.keyboard_arrow_down,
                size: 16,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExportCard(bool isExcel) {
    return Material(
      color: isExcel ? const Color(0xFF107C41) : const Color(0xFFDB4437),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: _exporting ? null : () => _export(isExcel),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (_exporting)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              else
                Icon(
                  isExcel ? Icons.grid_on : Icons.picture_as_pdf,
                  size: 18,
                  color: Colors.white,
                ),
              const SizedBox(width: 8),
              Text(
                '${isExcel ? 'Excel' : 'PDF'} Export',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= Export Logic (DB data) =================
  Future<void> _export(bool isExcel) async {
    if (_selectedReport < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('အစီရင်ခံစာ အမျိုးအစား ရွေးချယ်ပါ။'),
          backgroundColor: ExcaColors.pending,
        ),
      );
      return;
    }

    setState(() => _exporting = true);
    final messenger = ScaffoldMessenger.of(context);
    final String dateRange =
        '${_startDate.day}-${_startDate.month}-${_startDate.year} → '
        '${_endDate.day}-${_endDate.month}-${_endDate.year}';

    try {
      final (String title, List<String> headers, List<List<String>> rows) =
          await _buildReportData(_selectedReport);

      if (isExcel) {
        await ReportExporter.exportExcel(
          title: title,
          headers: headers,
          rows: rows,
          dateRange: dateRange,
        );
      } else {
        await ReportExporter.exportPdf(
          title: title,
          headers: headers,
          rows: rows,
          dateRange: dateRange,
        );
      }
      if (!mounted) return;
      ReportExporter.showSuccess(context, isExcel ? 'Excel' : 'PDF');
    } catch (e) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Export လုပ်ရာတွင် အမှားအယွင်းရှိပါသည်။'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  // ရက်စွဲ အပိုင်းအခြား အတွင်း ဝင်မဝင်
  bool _inRange(DateTime? d) {
    if (d == null) return false;
    final dateOnly = DateTime(d.year, d.month, d.day);
    final start = DateTime(_startDate.year, _startDate.month, _startDate.day);
    final end = DateTime(_endDate.year, _endDate.month, _endDate.day);
    return dateOnly.isAfter(
          start.subtract(const Duration(days: 1)),
        ) &&
        dateOnly.isBefore(end.add(const Duration(days: 1)));
  }

  String _d(DateTime? d) =>
      d == null ? '-' : '${d.day}-${d.month}-${d.year}';

  Future<(String, List<String>, List<List<String>>)> _buildReportData(
    int index,
  ) async {
    switch (index) {
      // ၁။ လစဉ်ငွေစာရင်း — Dashboard summary
      case 0:
        final d = await DashboardRepository().getDashboardSummary();
        final String unit = d.financials.labels.unit;
        return (
          'လစဉ်ငွေစာရင်း',
          ['အချက်အလက်', 'တန်ဖိုး'],
          [
            ['စက် စုစုပေါင်း', '${d.machines.total} ${d.machines.labels.unit}'],
            ['အလုပ်လုပ်နေ', '${d.machines.working} ${d.machines.labels.unit}'],
            ['အသင့်', '${d.machines.ready} ${d.machines.labels.unit}'],
            ['ဒီလဝင်ငွေ', '${excaMoney(d.financials.monthlyIncome)} $unit'],
            ['ဒီလရရှိငွေ', '${excaMoney(d.financials.monthlyReceived)} $unit'],
            ['ဒီလကုန်ကျငွေ', '${excaMoney(d.financials.monthlyExpense)} $unit'],
            ['ဒီလအမြတ်', '${excaMoney(d.financials.monthlyProfit)} $unit'],
            ['ရရန်ကျန်ငွေ', '${excaMoney(d.financials.receivableAmount)} $unit'],
          ],
        );

      // ၂။ စက်စာရင်း — Machines
      case 1:
        final machines =
            await MachineRepository().fetchMachines();
        return (
          'စက်စာရင်း',
          ['စက်အမည်', 'အမျိုးအစား', 'Model', 'Status', 'ငှားရမ်းခ/ရက်', 'တည်နေရာ', 'အောပရေတာ', 'ဖုန်း'],
          machines
              .map(
                (m) => [
                  m.machineName,
                  m.machineType,
                  m.model.isEmpty ? '-' : m.model,
                  m.status,
                  excaMoney(m.ratePerDay),
                  m.location.isEmpty ? '-' : m.location,
                  m.operatorName.isEmpty ? '-' : m.operatorName,
                  m.contactPhone.isEmpty ? '-' : m.contactPhone,
                ],
              )
              .toList(),
        );

      // ၃။ အလုပ်မှတ်တမ်း — Daily records (date range)
      case 2:
        final res = await ExcavatorRepository()
            .getDailyRecords(page: 1, limit: 100);
        final filtered = res.data.where((r) => _inRange(r.date)).toList();
        return (
          'အလုပ်မှတ်တမ်း',
          ['Transaction', 'ရက်စွဲ', 'စက်', 'တည်နေရာ', 'အချိန်(နာရီ)', 'ဝင်ငွေ', 'ရငွေ', 'ရရန်ကျန်', 'ဆီဖိုး', 'အခြား', 'အမြတ်'],
          filtered
              .map(
                (r) => [
                  r.transactionId,
                  _d(r.date),
                  r.machine.machineName,
                  r.projectLocation.isEmpty ? '-' : r.projectLocation,
                  '${r.workHours}',
                  excaMoney(r.totalIncome),
                  excaMoney(r.receivedAmount),
                  excaMoney(r.receivableAmount),
                  excaMoney(r.dieselCost),
                  excaMoney(r.otherExpenses),
                  excaMoney(r.dailyProfit),
                ],
              )
              .toList(),
        );

      // ၄။ ဒီဇယ်အဝယ် — Purchases (date range)
      case 3:
        final res = await DieselPurchaseRepository()
            .getPurchases(page: 1, limit: 100);
        final filtered = res.data.where((r) => _inRange(r.date)).toList();
        return (
          'ဒီဇယ်အဝယ်စာရင်း',
          ['Transaction', 'ရက်စွဲ', 'ဂါလံ', 'ဝယ်ဖိုး/ဂါလံ', 'အဝယ်စရိတ်', 'သယ်ခ', 'အခြား', 'စုစုပေါင်း', 'ပေးပြီး', 'အကြွေး'],
          filtered
              .map(
                (r) => [
                  r.transactionId,
                  _d(r.date),
                  '${r.purchasedGallons}',
                  excaMoney(r.buyingPricePerGallon),
                  excaMoney(r.totalPurchaseCost),
                  excaMoney(r.transportCost),
                  excaMoney(r.otherExpense),
                  excaMoney(r.totalCost),
                  excaMoney(r.paidAmount),
                  excaMoney(r.creditAmount),
                ],
              )
              .toList(),
        );

      // ၅။ ဒီဇယ်အရောင်း — Sales (date range)
      case 4:
        final res = await DieselSaleRepository().getSales(page: 1, limit: 100);
        final filtered = res.data.where((r) => _inRange(r.date)).toList();
        return (
          'ဒီဇယ်အရောင်းစာရင်း',
          ['Transaction', 'ရက်စွဲ', 'ဖောက်သည်', 'ဂါလံ', 'ရောင်းဖိုး/ဂါလံ', 'ဝင်ငွေ', 'ပေးပြီး', 'အကြွေး', 'အမြတ်'],
          filtered
              .map(
                (r) => [
                  r.transactionId,
                  _d(r.date),
                  r.customerName,
                  '${r.soldGallons}',
                  excaMoney(r.sellingPricePerGallon),
                  excaMoney(r.totalRevenue),
                  excaMoney(r.paidAmount),
                  excaMoney(r.creditAmount),
                  excaMoney(r.profit),
                ],
              )
              .toList(),
        );

      // ၆။ လက်ကျန်စာရင်း — Balances (date range)
      default:
        final res = await DieselBalanceRepository()
            .getBalances(page: 1, limit: 100);
        final filtered = res.data.where((r) => _inRange(r.date)).toList();
        return (
          'ဒီဇယ်လက်ကျန်စာရင်း',
          ['ရက်စွဲ', 'အစမှတ်', 'အဝယ်', 'အရောင်း', 'ကိုယ်တိုင်သုံး', 'ပျောက်ဆုံး', 'အဆုံးမှတ်', 'မှတ်ချက်'],
          filtered
              .map(
                (r) => [
                  _d(r.date),
                  excaMoney(r.openingBalance),
                  excaMoney(r.purchased),
                  excaMoney(r.sold),
                  excaMoney(r.selfUse),
                  excaMoney(r.lostMisplaced),
                  excaMoney(r.closingBalance),
                  r.remark.isEmpty ? '-' : r.remark,
                ],
              )
              .toList(),
        );
    }
  }
}
