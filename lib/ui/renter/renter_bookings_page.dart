import 'package:excaui/bloc/user/cubit/user_cubit.dart';
import 'package:excaui/models/rental_models.dart';
import 'package:excaui/repo/rental_repositories.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// ငှားရမ်းမှုများ — Renter ၏ တောင်းခံချက်များ (GET /api/rentalrequests?renter_id=)
class RenterBookingsPage extends StatefulWidget {
  const RenterBookingsPage({Key? key}) : super(key: key);

  @override
  State<RenterBookingsPage> createState() => RenterBookingsPageState();
}

class RenterBookingsPageState extends State<RenterBookingsPage> {
  late Future<List<RentalRequestItem>> _future;
  String? _renterId;

  @override
  void initState() {
    super.initState();
    // Login လုပ်ထားသော User ID ဖြင့် ရှာမည်
    final userState = context.read<UserCubit>().state;
    if (userState is UserLoaded && userState.user.id != null) {
      _renterId = userState.user.id;
      _future = context.read<RentalRequestRepository>().fetchMyRequests(
            _renterId!,
          );
    } else {
      _future = Future.value([]);
    }
  }

  Future<void> _refresh() async {
    if (_renterId == null) return;
    setState(() {
      _future = context.read<RentalRequestRepository>().fetchMyRequests(
            _renterId!,
          );
    });
  }

  /// Tab ပြန်ကူးလျှင် အပြင်မှ ခေါ်နိုင်ရန်
  void refresh() => _refresh();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(title: 'ငှားရမ်းမှုများ'),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<List<RentalRequestItem>>(
          future: _future,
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
                      child: Text(
                        'တောင်းခံချက်များ ယူရာတွင် အမှားအယွင်းဖြစ်နေပါသည်။',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    ),
                  ),
                ],
              );
            }

            final items = snapshot.data ?? [];
            if (items.isEmpty) {
              return ListView(
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.6,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.assignment_outlined,
                            size: 44,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'ငှားရမ်းတောင်းခံချက် မရှိသေးပါ။',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.only(top: 10, bottom: 20),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                return _buildRequestCard(item);
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildRequestCard(RentalRequestItem item) {
    // Status အလိုက် အရောင်/စာသား
    final (Color color, String label) = switch (item.status) {
      'approved' => (ExcaColors.income, 'အတည်ပြုပြီး'),
      'rejected' => (ExcaColors.expense, 'ငြင်းပယ်ခြင်း'),
      'cancelled' => (Colors.grey, 'ဖျက်သိမ်းပြီး'),
      'completed' => (ExcaColors.profit, 'ပြီးစီး'),
      _ => (ExcaColors.pending, 'စောင့်ဆိုင်းနေ'),
    };

    return ExcaCard(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const ExcaIconBox(icon: Icons.precision_manufacturing),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.machineName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Colors.black87,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              ExcaStatusPill(label: label, color: color),
            ],
          ),
          const SizedBox(height: 8),
          _buildLine(
            Icons.calendar_month_outlined,
            'ငှားရမ်းရက်',
            '${_fmt(item.startDate)} → ${_fmt(item.endDate)}',
          ),
          if (item.estimatedCost > 0)
            _buildLine(
              Icons.attach_money,
              'ခန့်မှန်းကုန်ကျ',
              '${excaMoney(item.estimatedCost)} ကျပ်',
              valueColor: ExcaColors.income,
            ),
          if (item.note.isNotEmpty)
            _buildLine(Icons.speaker_notes_outlined, 'မှတ်ချက်', item.note),
          // စောင့်ဆိုင်းနေလျှင် ကိုယ်တိုင်ဖျက်သိမ်းနိုင်မည်
          if (item.status == 'pending') ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: () => _confirmCancel(item),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: ExcaColors.expense),
                    ),
                    child: const Text(
                      'တောင်းခံချက်ဖျက်သိမ်းမည်',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ExcaColors.expense,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _fmt(DateTime? d) =>
      d == null ? '-' : '${d.day}-${d.month}-${d.year}';

  Widget _buildLine(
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
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey[700]),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: valueColor ?? Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  void _confirmCancel(RentalRequestItem item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('ဖျက်သိမ်းရန်'),
        content: Text(
          '${item.machineName} အတွက် တောင်းခံချက်ကို ဖျက်သိမ်းရန် သေချာပါသလား?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('မလုပ်တော့ပါ'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                await context
                    .read<RentalRequestRepository>()
                    .cancelRequest(item.id);
                _refresh();
              } catch (_) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('ဖျက်သိမ်းရာတွင် အမှားအယွင်းရှိပါသည်။'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text(
              'ဖျက်သိမ်းမည်',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
