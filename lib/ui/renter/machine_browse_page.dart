import 'dart:convert';

import 'package:excaui/bloc/user/cubit/user_cubit.dart';
import 'package:excaui/models/rental_models.dart';
import 'package:excaui/models/user_model.dart';
import 'package:excaui/repo/rental_repositories.dart';
import 'package:excaui/ui/excahub/job_finder_page.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// စက်ရှာရန် (Machine Browse) — Renter များအတွက်
/// GET /api/machines မှ ရယူပြီး ငှားရမ်းတောင်းခံချက် (POST /api/rentalrequests) ပို့နိုင်သည်
class MachineBrowsePage extends StatefulWidget {
  const MachineBrowsePage({Key? key}) : super(key: key);

  @override
  State<MachineBrowsePage> createState() => MachineBrowsePageState();
}

class MachineBrowsePageState extends State<MachineBrowsePage> {
  final TextEditingController _searchController = TextEditingController();
  late Future<List<MachineItem>> _machinesFuture;
  List<MachineItem> _machines = [];

  String _statusFilter = 'အားလုံး';
  static const List<String> _statusFilters = [
    'အားလုံး',
    'ready',
    'working',
    'maintenance',
  ];

  @override
  void initState() {
    super.initState();
    _machinesFuture = _loadMachines();
  }

  Future<List<MachineItem>> _loadMachines() async {
    final repo = context.read<MachineRepository>();
    _machines = await repo.fetchMachines();
    return _machines;
  }

  Future<void> _refresh() async {
    setState(() {
      _machinesFuture = _loadMachines();
    });
  }

  /// Tab ပြန်ကူးလျှင် အပြင်မှ ခေါ်နိုင်ရန် (Owner စက်အသစ် ပေါ်လာရန်)
  void refresh() => _refresh();

  List<MachineItem> get _filtered {
    final query = _searchController.text.trim().toLowerCase();
    return _machines.where((m) {
      final bool matchQuery = query.isEmpty ||
          m.machineName.toLowerCase().contains(query) ||
          m.machineType.toLowerCase().contains(query) ||
          m.model.toLowerCase().contains(query) ||
          m.location.toLowerCase().contains(query);
      final bool matchStatus =
          _statusFilter == 'အားလုံး' || m.status == _statusFilter;
      return matchQuery && matchStatus;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(
        title: 'စက်ရှာရန်',
        subtitle: 'စက်ပိုင်ရှင်များ၏ စက်များကို ရှာဖွေငှားရမ်းပါ',
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'job_finder_fab',
        backgroundColor: ExcaColors.yellow,
        foregroundColor: Colors.black87,
        icon: const Icon(Icons.travel_explore),
        label: const Text(
          'အလုပ်ရှာရန်',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const JobFinderPage()),
        ),
      ),
      body: Column(
        children: [
          // Search + Status Filter
          Container(
            color: Colors.white,
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: 'စက်အမည်၊ အမျိုးအစား၊ တည်နေရာ ရှာဖွေပါ...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      contentPadding:
                          const EdgeInsets.symmetric(vertical: 10),
                      filled: true,
                      fillColor: ExcaColors.pageBg,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    color: ExcaColors.yellowSoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: ExcaColors.yellowBorder),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _statusFilter,
                      icon: const Icon(
                        Icons.keyboard_arrow_down,
                        size: 16,
                        color: ExcaColors.yellowDark,
                      ),
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.black87,
                        fontWeight: FontWeight.w700,
                      ),
                      items: _statusFilters
                          .map(
                            (s) => DropdownMenuItem(value: s, child: Text(s)),
                          )
                          .toList(),
                      onChanged: (s) =>
                          setState(() => _statusFilter = s ?? 'အားလုံး'),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Machines
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: FutureBuilder<List<MachineItem>>(
                future: _machinesFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.error_outline,
                                  size: 40,
                                  color: Colors.red[300],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'စက်များ ယူရာတွင် အမှားအယွင်းဖြစ်နေပါသည်။',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.grey[700]),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'အောက်သို့ဆွဲ၍ ပြန်ကြိုးစားပါ။',
                                  style: TextStyle(
                                    color: Colors.grey[500],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  final machines = _filtered;
                  if (machines.isEmpty) {
                    return ListView(
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.6,
                          child: Center(
                            child: Text(
                              'စက်မရှိသေးပါ သို့မဟုတ် ရှာဖွေမှုမတူညီပါ။',
                              style: TextStyle(color: Colors.grey[600]),
                            ),
                          ),
                        ),
                      ],
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.only(top: 6, bottom: 90),
                    itemCount: machines.length,
                    itemBuilder: (context, index) {
                      final machine = machines[index];
                      return _buildMachineCard(machine);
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

  Widget _buildMachineCard(MachineItem machine) {
    final Color statusColor;
    final String statusLabel;
    switch (machine.status) {
      case 'working':
        statusColor = ExcaColors.pending;
        statusLabel = 'အလုပ်လုပ်နေ';
        break;
      case 'maintenance':
        statusColor = ExcaColors.expense;
        statusLabel = 'ပြုပြင်နေ';
        break;
      default:
        statusColor = ExcaColors.income;
        statusLabel = 'အသင့်ရှိ';
    }

    return ExcaCard(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ဓာတ်ပုံ — DB ထဲက base64 (bytes) အရင်၊ မရှိလျှင် image_url
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Container(
              width: 80,
              height: 80,
              color: ExcaColors.yellowSoft,
              child: _buildMachineImage(machine),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        machine.machineName,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    ExcaStatusPill(label: statusLabel, color: statusColor),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${machine.machineType}${machine.model.isEmpty ? '' : ' • ${machine.model}'}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 2),
                    Expanded(
                      child: Text(
                        machine.location.isEmpty ? '-' : machine.location,
                        style:
                            TextStyle(fontSize: 11, color: Colors.grey[700]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${excaMoney(machine.ratePerDay)} ကျပ်/ရက်',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: ExcaColors.income,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ExcaYellowButton(
                  label: 'ငှားရမ်းမည်',
                  fontWeight: FontWeight.w800,
                  onTap: () => _showRentDialog(machine),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ငှားရမ်းတောင်းခံချက် Dialog
  void _showRentDialog(MachineItem machine) {
    DateTime startDate = DateTime.now();
    DateTime endDate = DateTime.now().add(const Duration(days: 7));

    // Login လုပ်ထားသော Renter အချက်အလက်များ
    final userState = context.read<UserCubit>().state;
    final User? user = userState is UserLoaded ? userState.user : null;
    if (user == null || user.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('အကောင့်အချက်အလက် မရရှိပါ။ ပြန်ဝင်ပါ။'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final days = endDate.difference(startDate).inDays + 1;
            final estimate = days * machine.ratePerDay;

            return Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'ငှားရမ်းတောင်းခံချက်',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ExcaYellowCard(
                    child: Row(
                      children: [
                        const Icon(
                          Icons.precision_manufacturing,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '${machine.machineName} (${machine.model})',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // ရက်စွဲ ၂ ခု
                  Row(
                    children: [
                      Expanded(
                        child: _buildDateBtn(
                          'စတင်မည့်ရက်',
                          startDate,
                          (d) => setSheetState(() => startDate = d),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Text('→', style: TextStyle(color: Colors.grey)),
                      ),
                      Expanded(
                        child: _buildDateBtn(
                          'ပြန်အပ်မည့်ရက်',
                          endDate,
                          (d) => setSheetState(() => endDate = d),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'ငှားရမ်းရက်: $days ရက်',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'ခန့်မှန်းကုန်ကျ: ${excaMoney(estimate)} ကျပ်',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: ExcaColors.income,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ExcaYellowButton(
                    icon: Icons.send_outlined,
                    label: 'တောင်းခံမည်',
                    onTap: () async {
                      final navigator = Navigator.of(ctx);
                      final messenger = ScaffoldMessenger.of(context);
                      try {
                        await context.read<RentalRequestRepository>()
                            .createRequest(
                          machineId: machine.id,
                          machineName:
                              '${machine.machineName}${machine.model.isEmpty ? '' : ' (${machine.model})'}',
                          renterId: user.id!,
                          renterName: user.name,
                          startDate: startDate,
                          endDate: endDate,
                          estimatedCost: estimate,
                        );
                        if (!mounted) return;
                        navigator.pop();
                        messenger.showSnackBar(
                          const SnackBar(
                            content: Text(
                              'တောင်းခံချက် တင်ပြီးပါပြီ။ စက်ပိုင်ရှင်၏ အတည်ပြုချက်ကို စောင့်ဆိုင်းပါ။',
                            ),
                            backgroundColor: ExcaColors.income,
                          ),
                        );
                        _refresh();
                      } catch (e) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              'တောင်းခံချက် တင်ရာတွင် အမှားအယွင်းရှိပါသည်။',
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  /// ဓာတ်ပုံ — DB ထဲက base64 (bytes) အရင် သုံး၊ မရှိလျှင် image_url
  Widget _buildMachineImage(MachineItem machine) {
    Widget? image;
    if (machine.imageBase64.isNotEmpty) {
      try {
        image = Image.memory(
          base64Decode(machine.imageBase64),
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
        );
      } catch (_) {
        image = null;
      }
    }
    image ??= machine.imageUrl.isNotEmpty
        ? Image.network(
            machine.imageUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, __, ___) => const Center(
              child: Icon(Icons.precision_manufacturing, color: Colors.grey),
            ),
          )
        : null;

    return image ??
        const Center(
          child: Icon(Icons.precision_manufacturing, color: Colors.grey),
        );
  }

  Widget _buildDateBtn(
    String label,
    DateTime date,
    ValueChanged<DateTime> onChanged,
  ) {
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: ExcaColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              ),
              Text(
                '${date.day}-${date.month}-${date.year}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
