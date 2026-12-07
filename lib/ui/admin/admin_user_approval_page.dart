import 'package:excaui/models/user_model.dart';
import 'package:excaui/repo/user_repo.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';

/// 🔐 Admin — အကောင့်ခွင့်ပြုရန် Page
/// Owner / Renter အကောင့်အသစ်များကို Admin က approve မလုပ်ခင်
/// Login ဝင်ခွင့် မရှိပါ။ (FutureBuilder-style manual list — Bloc အသစ် မထည့်)
class AdminUserApprovalPage extends StatefulWidget {
  const AdminUserApprovalPage({Key? key}) : super(key: key);

  @override
  State<AdminUserApprovalPage> createState() => _AdminUserApprovalPageState();
}

class _AdminUserApprovalPageState extends State<AdminUserApprovalPage> {
  final UserRepository _repo = UserRepository();

  List<User>? _users;
  String? _error;
  bool _loading = false;

  // 0 = အားလုံး / 1 = စောင့်ဆိုင်းနေ / 2 = ခွင့်ပြု / 3 = ငြင်းပယ်
  int _filter = 0;
  bool _busy = false; // Approve/Reject လုပ်နေစဉ်

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final users = await _repo.getUsers();
      if (!mounted) return;
      setState(() {
        _users = users;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _setStatus(User user, String status) async {
    final label = status == 'approved'
        ? 'ခွင့်ပြုမည်'
        : status == 'rejected'
            ? 'ငြင်းပယ်မည်'
            : 'ပြန်စောင့်ဆိုင်းမည်';
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('အတည်ပြုခြင်း'),
        content: Text('${user.name} (@${user.username}) အကောင့်ကို $label သည်။'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('မလုပ်ပါ'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('ဟုတ်ကဲ့'),
          ),
        ],
      ),
    );
    if (confirm != true) return;

    setState(() => _busy = true);
    try {
      await _repo.setUserStatus(userId: user.id!, status: status);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ ${user.name} — $label ပြီးပါပြီ'),
          backgroundColor: ExcaColors.income,
        ),
      );
      await _load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', '').trim(),
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // Role အလိုက် မြန်မာလို label
  String _roleLabel(String role) {
    switch (role) {
      case 'admin':
        return 'Admin';
      case 'owner':
        return 'စက်ပိုင်ရှင်';
      case 'renter':
        return 'စက်ငှားသူ';
      default:
        return 'အသုံးပြုသူ';
    }
  }

  // Status အလိုက် အရောင်/label
  (Color, String) _statusStyle(String status) {
    switch (status) {
      case 'pending':
        return (ExcaColors.pending, 'စောင့်ဆိုင်းနေ');
      case 'rejected':
        return (ExcaColors.expense, 'ငြင်းပယ်');
      default:
        return (ExcaColors.income, 'ခွင့်ပြုပြီး');
    }
  }

  Widget _buildFilterChip(int index, String label) {
    final selected = _filter == index;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.black87 : Colors.grey[700],
          ),
        ),
        selected: selected,
        selectedColor: ExcaColors.yellow,
        backgroundColor: Colors.white,
        side: BorderSide(color: selected ? ExcaColors.yellowDark : ExcaColors.border),
        onSelected: (_) => setState(() => _filter = index),
      ),
    );
  }

  Widget _buildBody() {
    if (_loading && _users == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: ExcaColors.expense, size: 40),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
            const SizedBox(height: 14),
            ExcaYellowButton(
              icon: Icons.refresh,
              label: 'ပြန်စမ်းကြည့်မည်',
              onTap: _load,
            ),
          ],
        ),
      );
    }

    final users = _users ?? [];
    // Filter — admin အကောင့်များကို list မှာ မပြရ (ပြောင်းလဲခွင့်မရှိ)
    final filtered = users.where((u) {
      if (u.role == 'admin') return false;
      switch (_filter) {
        case 1:
          return u.status == 'pending';
        case 2:
          return u.status == 'approved';
        case 3:
          return u.status == 'rejected';
        default:
          return true;
      }
    }).toList();

    if (filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.manage_accounts_outlined,
                color: Colors.grey[400], size: 44),
            const SizedBox(height: 10),
            Text(
              'အကောင့် မရှိပါ',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: filtered.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final u = filtered[i];
          final (statusColor, statusLabel) = _statusStyle(u.status);
          return ExcaCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: ExcaColors.yellowSoft,
                      child: Text(
                        u.name.isNotEmpty ? u.name[0] : '?',
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            u.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '@${u.username} • ${_roleLabel(u.role)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: statusColor),
                      ),
                      child: Text(
                        statusLabel,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // Pending → Approve / Reject၊ Approved → Reject၊ Rejected → Approve
                Row(
                  children: [
                    Expanded(
                      child: u.status == 'rejected'
                          ? OutlinedButton.icon(
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('ခွင့်ပြုမည်'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: ExcaColors.income,
                                side: const BorderSide(color: ExcaColors.income),
                              ),
                              onPressed:
                                  _busy ? null : () => _setStatus(u, 'approved'),
                            )
                          : OutlinedButton.icon(
                              icon: const Icon(Icons.close, size: 18),
                              label: const Text('ငြင်းပယ်မည်'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: ExcaColors.expense,
                                side: const BorderSide(color: ExcaColors.expense),
                              ),
                              onPressed: _busy
                                  ? null
                                  : () => _setStatus(u, 'rejected'),
                            ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: u.status == 'approved'
                          ? const SizedBox.shrink()
                          : ElevatedButton.icon(
                              icon: const Icon(Icons.check, size: 18),
                              label: const Text('ခွင့်ပြုမည်'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ExcaColors.income,
                                foregroundColor: Colors.white,
                              ),
                              onPressed: _busy
                                  ? null
                                  : () => _setStatus(u, 'approved'),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(
        title: 'အကောင့်ခွင့်ပြုရန်',
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),
          // Filter chips + Refresh
          SizedBox(
            height: 40,
            child: Row(
              children: [
                Expanded(
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _buildFilterChip(0, 'အားလုံး'),
                      _buildFilterChip(1, 'စောင့်ဆိုင်းနေ'),
                      _buildFilterChip(2, 'ခွင့်ပြုပြီး'),
                      _buildFilterChip(3, 'ငြင်းပယ်'),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: ExcaColors.navy),
                  onPressed: _busy ? null : _load,
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          Expanded(child: _buildBody()),
        ],
      ),
    );
  }
}
