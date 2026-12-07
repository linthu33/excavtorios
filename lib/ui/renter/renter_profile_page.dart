import 'package:excaui/bloc/user/cubit/user_cubit.dart';
import 'package:excaui/ui/login/login_screen.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// ပရိုဖိုင် — စက်ငှားသူ (Renter)
class RenterProfilePage extends StatelessWidget {
  const RenterProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: const ExcaHubAppBar(title: 'ပရိုဖိုင်'),
      body: BlocBuilder<UserCubit, UserState>(
        builder: (context, state) {
          if (state is! UserLoaded) {
            return const Center(child: CircularProgressIndicator());
          }
          final user = state.user;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User ကတ်
                ExcaCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: const BoxDecoration(
                          color: ExcaColors.yellowSoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.person,
                          size: 40,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        user.name.isEmpty ? 'စက်ငှားသူ' : user.name,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      ExcaStatusPill(label: 'စက်ငှားသူ (Renter)'),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // အချက်အလက်များ
                ExcaCard(
                  child: Column(
                    children: [
                      _buildRow(Icons.person_outline, 'အမည် (Full Name)',
                          user.name),
                      _buildRow(
                        Icons.alternate_email,
                        'Username',
                        user.username,
                      ),
                      _buildRow(Icons.verified_user_outlined, 'Role',
                          user.role),
                      _buildRow(
                        Icons.calendar_today_outlined,
                        'အကောင့်ဖွင့်ရက်',
                        user.createdAt == null
                            ? '-'
                            : '${user.createdAt!.day}-${user.createdAt!.month}-${user.createdAt!.year}',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // အခြားဆောင်ရွက်ချက်များ
                ExcaCard(
                  child: Column(
                    children: [
                      _buildActionTile(
                        Icons.history,
                        'ငှားရမ်းမှု မှတ်တမ်းများ',
                        () {},
                      ),
                      _buildActionTile(
                        Icons.support_agent,
                        'အကူအညီ / ဆက်သွယ်ရန်',
                        () {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Logout
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    onTap: () {
                      context.read<UserCubit>().logout();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: ExcaColors.expense),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.logout, color: ExcaColors.expense),
                          SizedBox(width: 8),
                          Text(
                            'အကောင့်မှထွက်မည်',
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
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ExcaIconBox(icon: icon, size: 32),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey[700]),
          ),
          const Spacer(),
          Flexible(
            child: Text(
              value.isEmpty ? '-' : value,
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
    );
  }

  Widget _buildActionTile(IconData icon, String label, VoidCallback onTap) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: ExcaIconBox(icon: icon, size: 36),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Colors.black87,
        ),
      ),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }
}
