import 'package:excaui/bloc/user/cubit/user_cubit.dart';
import 'package:excaui/home_tab_screen.dart';
import 'package:excaui/ui/admin/admin_user_approval_page.dart';
import 'package:excaui/ui/login/login_screen.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// 🔐 Admin Home — အကောင့်ခွင့်ပြုခြင်း (Owner/Renter အကောင့်များကို
/// Admin က approve မလုပ်ခင် Login မဝင်နိုင်အောင် လုပ်ထားသည်)
class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      appBar: ExcaHubAppBar(
        title: 'Admin — ExcaHub',
        subtitle: 'အကောင့်စီမံခန့်ခွဲမှု',
        onBack: null,
      ),
      body: const AdminUserApprovalPage(),
      bottomNavigationBar: BottomAppBar(
        color: ExcaColors.navy,
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            children: [
              Expanded(
                child: TextButton.icon(
                  icon: const Icon(Icons.insights, color: ExcaColors.yellow),
                  label: const Text(
                    'POS စာရင်းကြည့်ရန်',
                    style: TextStyle(
                      color: ExcaColors.yellow,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HomeTabScreen(),
                      ),
                    );
                  },
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.logout, color: Colors.white70, size: 18),
                label: const Text(
                  'ထွက်မည်',
                  style: TextStyle(color: Colors.white70),
                ),
                onPressed: () {
                  context.read<UserCubit>().logout();
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                    (route) => false,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
