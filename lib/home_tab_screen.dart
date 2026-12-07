import 'package:excaui/bloc/purchase/bloc/dpurchase_bloc.dart';
import 'package:excaui/ui/dashboard_page.dart';
import 'package:excaui/ui/excahub/reports_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// BLoC Imports
import 'package:excaui/bloc/dsale/bloc/dsale_bloc.dart';

import 'package:excaui/bloc/dbalance/bloc/dbalance_bloc.dart';
import 'package:excaui/bloc/excavator/bloc/excavator_bloc.dart';
import 'package:excaui/ui/theme/exca_theme.dart';

// UI Imports
import 'package:excaui/ui/dbalance/diesel_balance_list_page.dart';
import 'package:excaui/ui/disal/diesel_sale_list_page.dart';
import 'package:excaui/ui/excavator/excavator_daily_record.dart';
import 'package:excaui/ui/purchase/diesel_purchase_list_page.dart';

class HomeTabScreen extends StatefulWidget {
  const HomeTabScreen({Key? key}) : super(key: key);

  @override
  State<HomeTabScreen> createState() => _HomeTabScreenState();
}

class _HomeTabScreenState extends State<HomeTabScreen> {
  int _currentIndex = 0;
  static const Set<int> _disabledIndices = {2, 3, 4};
  // Tab တစ်ခုချင်းစီအတွက် ပြသမည့် Screen များ
  final List<Widget> _screens = [
    DashboardPage(),
    const ExcavatorRecordListScreen(),
    const DieselSaleListPage(),
    const DieselPurchaseListPage(),
    const DieselBalanceListPage(),
    const ReportsPage(),
  ];

  // Tab နှိပ်လိုက်သောအခါ သက်ဆိုင်ရာ BLoC Event များကို လှမ်းခေါ်ပေးမည့် Function
  void _onItemTapped(int index) {
    if (_disabledIndices.contains(index)) {
      // လိုအပ်ရင် message ပြလို့ရပါတယ် (ဥပမာ SnackBar)
      // ScaffoldMessenger.of(context).showSnackBar(
      //   const SnackBar(content: Text('ဤ Tab ကို လောလောဆယ် ပိတ်ထားပါသည်')),
      // );
      return;
    }
    setState(() {
      _currentIndex = index;
    });

    switch (index) {
      case 1:
        // Excavator Records Tab
        context.read<ExcavatorBloc>().add(
          FetchExcavatorRecords(page: 1, limit: 10),
        );
        break;
      case 2:
        // Diesel Sales Tab
        context.read<DsaleBloc>().add(FetchSalesEvent(page: 1, limit: 10));
        break;
      case 3:
        // Diesel Purchases Tab
        context.read<DpurchaseBloc>().add(
          FetchPurchasesEvent(page: 1, limit: 10),
        );
        break;
      case 4:
        // Diesel Balances Tab
        context.read<DbalanceBloc>().add(
          FetchBalancesEvent(page: 1, limit: 10),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      // IndexedStack သုံးထားသဖြင့် Tab ချိန်းသည့်အခါ Page Refresh မဖြစ်ဘဲ State မြဲနေမည်
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home, color: ExcaColors.yellow),
            label: 'ပင်မ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.precision_manufacturing_outlined),
            activeIcon: Icon(Icons.precision_manufacturing),
            label: 'စက်စာရင်း',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.work_outline, color: Color(0xFFBDBDBD)),
            activeIcon: Icon(Icons.work, color: Color(0xFFBDBDBD)),
            label: 'ဒီဇယ်အရောင်းစာရင်း',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart_outline),
            activeIcon: Icon(Icons.pie_chart),
            label: 'ဒီဇယ်အဝယ်စာရင်း',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.category_outlined, color: Color(0xFFBDBDBD)),
            activeIcon: Icon(Icons.category, color: Color(0xFFBDBDBD)),
            label: 'ဒီဇယ်စာရင်း',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: 'အစီရင်ခံစာ',
          ),
        ],
      ),
    );
  }
}
