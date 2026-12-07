import 'package:excaui/bloc/dashboard/cubit/dashboard_cubit.dart';
import 'package:excaui/bloc/user/cubit/user_cubit.dart';
import 'package:excaui/models/rental_models.dart';
import 'package:excaui/repo/rental_repositories.dart';
import 'package:excaui/ui/dropdown/dropdown_manager_page.dart';
import 'package:excaui/ui/excahub/job_finder_page.dart';
import 'package:excaui/ui/excahub/machine_detail_page.dart';
import 'package:excaui/ui/excahub/monthly_report_page.dart';
import 'package:excaui/ui/excahub/reports_page.dart';
import 'package:excaui/ui/login/login_screen.dart';
import 'package:excaui/ui/owner/machine_manage_page.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({Key? key}) : super(key: key);

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // ငှားရမ်းတောင်းခံချက်များ (Owner အတွက် အားလုံး)
  late Future<List<RentalRequestItem>> _requestsFuture;

  @override
  void initState() {
    super.initState();
    // ဝင်ဝင်ချင်း Data လှမ်းဆွဲမည်
    context.read<DashboardCubit>().fetchDashboard();
    _requestsFuture = context
        .read<RentalRequestRepository>()
        .fetchAllRequests();
  }

  Future<void> _onRefresh() async {
    await context.read<DashboardCubit>().fetchDashboard();
    setState(() {
      _requestsFuture = context
          .read<RentalRequestRepository>()
          .fetchAllRequests();
    });
  }

  // Owner — တောင်းခံချက် အတည်ပြု/ငြင်းပယ် ပြုလုပ်မည်
  Future<void> _updateRequestStatus(
    RentalRequestItem item,
    String status,
  ) async {
    try {
      await context.read<RentalRequestRepository>().updateRequestStatus(
        item.id,
        status,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'approved'
                ? '"${item.machineName}" ကို အတည်ပြုပြီးပါပြီ။'
                : '"${item.machineName}" ကို ငြင်းပယ်ပြီးပါပြီ။',
          ),
          backgroundColor: status == 'approved'
              ? ExcaColors.income
              : ExcaColors.expense,
        ),
      );
      setState(() {
        _requestsFuture = context
            .read<RentalRequestRepository>()
            .fetchAllRequests();
      });
    } catch (_) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('အခြေအနေ ပြောင်းလဲရာတွင် အမှားအယွင်းရှိပါသည်။'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: BlocBuilder<DashboardCubit, DashboardState>(
          builder: (context, state) {
            if (state is DashboardLoading || state is DashboardInitial) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is DashboardError) {
              return ListView(
                // Pull to refresh ရစေရန် ListView ခံထားသည်
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7,
                    child: Center(
                      child: Text(
                        'အမှားအယွင်းဖြစ်နေပါသည်: ${state.message}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                ],
              );
            } else if (state is DashboardLoaded) {
              final data = state.data;
              print('Dashboard Data Loaded: $data');
              return SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildExcaHubHeader(),

                    // အဓိက အချက်အလက်များ (Stats 2x2 Grid)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.precision_manufacturing,
                              label: 'စက်များအရေအတွက်',
                              value: '${data.machines.total} ',
                              unit: data.machines.labels.unit,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.event_available,
                              label: 'အလုပ်ခဲ့ပြီးစာရင်း',
                              value: '${data.machines.working} ',
                              unit: data.machines.labels.unit,
                              badge: '${data.machines.ready}',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.inventory_2_outlined,
                              label: 'ကုန်ကျစားရင်း',
                              value: '${data.machines.ready} ',
                              unit: data.machines.labels.unit,
                              iconBox: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildStatCard(
                              icon: Icons.construction,
                              label: 'အလုပ်ချို့ငဲ့စာရင်း',
                              value: '${data.financials.labels.unit} ',
                              unit: '',
                              iconBox: Colors.white,
                              valueOverride:
                                  '${data.machines.working} ${data.machines.labels.unit}',
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // ဒီလို (ယခုလ) ငွေစာရင်းအကျဉ်းချုပ်
                    ExcaCard(
                      margin: const EdgeInsets.symmetric(horizontal: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ဒီလို (ယခုလ) ငွေစာရင်းအကျဉ်းချုပ်:',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 10),
                          _buildMoneyRow(
                            icon: Icons.arrow_circle_up,
                            color: ExcaColors.income,
                            label: 'ဝင်ငွေစာရင်း:',
                            value: data.financials.monthlyIncome,
                            unit: data.financials.labels.unit,
                          ),
                          _buildMoneyRow(
                            icon: Icons.payments_outlined,
                            color: ExcaColors.profit,
                            label: 'ဒီလရရှိငွေ:',
                            value: data.financials.monthlyReceived,
                            unit: data.financials.labels.unit,
                          ),
                          _buildMoneyRow(
                            icon: Icons.arrow_circle_down,
                            color: ExcaColors.expense,
                            label: 'အထွေထွေကုန်ကျစရိတ်:',
                            value: data.financials.monthlyExpense,
                            unit: data.financials.labels.unit,
                          ),
                          _buildMoneyRow(
                            icon: Icons.insert_chart_outlined,
                            color: ExcaColors.profit,
                            label: 'အမြတ် (အခွန်ထည့်)',
                            value: data.financials.monthlyProfit,
                            unit: data.financials.labels.unit,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // အလုပ်ရှာရန် နှင့် တည်နေရာ (Feature လုပ်ထားသော ခလုတ်)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ExcaYellowButton(
                        icon: Icons.travel_explore,
                        label: 'အလုပ်ရှာရန် နှင့် တည်နေရာ',
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const JobFinderPage(),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    // လျှင်မြန်ဆန် ဝင်ရောက်ရန် ခလုတ်များ (2x2)
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildQuickButton(
                              icon: Icons.precision_manufacturing,
                              label: 'စက်အသေးစိတ်',
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MachineDetailPage(),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildQuickButton(
                              icon: Icons.insert_chart_outlined,
                              label: 'လစဉ်စာရင်း',
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MonthlyReportPage(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildQuickButton(
                              icon: Icons.summarize_outlined,
                              label: 'အစီရင်ခံစာ',
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const ReportsPage(),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildQuickButton(
                              icon: Icons.build_circle_outlined,
                              label: 'စက်စီမံခန့်ခွဲမှု',
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const MachineManagePage(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: _buildQuickButton(
                              icon: Icons.list_alt_outlined,
                              label: 'Dropdown စီမံခန့်ခွဲမှု',
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const DropdownManagerPage(),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // ငှားရမ်းသူများ၏ တောင်းခံချက်များ (Renter Messages)
                    _buildRentalRequestsCard(),
                    const SizedBox(height: 24),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  // ငှားရမ်းသူများ၏ တောင်းခံချက်များ — Owner ကြည့်ရှု/အတည်ပြု/ငြင်းပယ်
  Widget _buildRentalRequestsCard() {
    return ExcaCard(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ExcaIconBox(icon: Icons.mark_email_unread_outlined),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'ငှားရမ်းသူများ၏ တောင်းခံချက်များ',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          FutureBuilder<List<RentalRequestItem>>(
            future: _requestsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              if (snapshot.hasError) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'တောင်းခံချက်များ ယူရာတွင် အမှားအယွင်းဖြစ်နေပါသည်။',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                );
              }

              final items = snapshot.data ?? [];
              if (items.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'ငှားရမ်းတောင်းခံချက် မရှိသေးပါ။',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                );
              }

              final pendingCount = items
                  .where((i) => i.status == 'pending')
                  .length;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (pendingCount > 0)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ExcaStatusPill(
                        label: 'စောင့်ဆိုင်းနေ — $pendingCount ခု',
                        color: ExcaColors.pending,
                      ),
                    ),
                  // နောက်ဆုံး တောင်းခံချက် ၅ ခုကိုသာ ပြမည်
                  ...items.take(5).map(_buildRequestItem),
                  if (items.length > 5)
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Center(
                        child: Text(
                          'နောက်ထပ် ${items.length - 5} ခု ရှိပါသေးသည်...',
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRequestItem(RentalRequestItem item) {
    final (Color color, String label) = switch (item.status) {
      'approved' => (ExcaColors.income, 'အတည်ပြုပြီး'),
      'rejected' => (ExcaColors.expense, 'ငြင်းပယ်ခြင်း'),
      'cancelled' => (Colors.grey, 'ဖျက်သိမ်းပြီး'),
      'completed' => (ExcaColors.profit, 'ပြီးစီး'),
      _ => (ExcaColors.pending, 'စောင့်ဆိုင်းနေ'),
    };

    String fmt(DateTime? d) =>
        d == null ? '-' : '${d.day}-${d.month}-${d.year}';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ExcaColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.renterName.isEmpty ? 'စက်ငှားသူ' : item.renterName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      item.machineName,
                      style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              ExcaStatusPill(label: label, color: color),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.calendar_month_outlined,
                size: 13,
                color: Colors.black54,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  '${fmt(item.startDate)} → ${fmt(item.endDate)}',
                  style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                ),
              ),
              Text(
                '${excaMoney(item.estimatedCost)} ကျပ်',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: ExcaColors.income,
                ),
              ),
            ],
          ),
          if (item.note.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.speaker_notes_outlined,
                    size: 13,
                    color: Colors.black54,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      item.note,
                      style: TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          // စောင့်ဆိုင်းနေလျှင် — အတည်ပြု/ငြင်းပယ် ခလုတ်များ
          if (item.status == 'pending') ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildRequestActionBtn(
                    icon: Icons.check,
                    label: 'အတည်ပြုမည်',
                    color: ExcaColors.income,
                    onTap: () => _updateRequestStatus(item, 'approved'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildRequestActionBtn(
                    icon: Icons.close,
                    label: 'ငြင်းပယ်မည်',
                    color: ExcaColors.expense,
                    onTap: () => _updateRequestStatus(item, 'rejected'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRequestActionBtn({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: color),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ExcaHub Logo ထည့်သွင်းထားသော အဝါရောင် Header
  Widget _buildExcaHubHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: const BoxDecoration(color: ExcaColors.yellow),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.precision_manufacturing, size: 26),
              const SizedBox(width: 6),
              const Text(
                'ExcaHub',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              // Logout Button (UserCubit နှင့် ချိတ်ဆက်)
              IconButton(
                icon: const Icon(Icons.logout, size: 22),
                tooltip: 'အကောင့်မှထွက်မည်',
                onPressed: () {
                  context.read<UserCubit>().logout();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
              ),
              Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.notifications_none, size: 26),
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: const Text(
                        '1',
                        style: TextStyle(
                          fontSize: 9,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Text(
                'စက်လည်ပတ်မှုစာရင်း & ကုန်ကျစရိတ်ခြုံငုံသုံးသပ်ချက်',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.black.withOpacity(0.75),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Container(
                  decoration: const BoxDecoration(
                    color: ExcaColors.yellowSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Padding(
                    padding: EdgeInsets.all(6.0),
                    child: Icon(Icons.person_outline, size: 20),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'စက်ချိတ်',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        'စက်ပိုင်များ စီမံခန့်မှု',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // စက်စာရင်း Small Stat Card (2x2)
  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required String unit,
    String? badge,
    Color iconBox = ExcaColors.yellowSoft,
    String? valueOverride,
  }) {
    return Container(
      height: 106,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ExcaColors.yellowSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: ExcaColors.yellowBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ExcaIconBox(icon: icon, bgColor: iconBox, size: 34),
              const Spacer(),
              if (badge != null)
                Container(
                  padding: const EdgeInsets.all(5),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const Spacer(),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              valueOverride ?? '$value$unit',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w900,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ငွေစာရင်း Row
  Widget _buildMoneyRow({
    required IconData icon,
    required Color color,
    required String label,
    required num value,
    required String unit,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: ExcaColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${excaMoney(value)} $unit',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // လျှင်မြန် ခလုတ်
  Widget _buildQuickButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: ExcaColors.yellowSoft,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: ExcaColors.yellowBorder),
          ),
          child: Column(
            children: [
              Icon(icon, size: 24, color: Colors.black87),
              const SizedBox(height: 6),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
