import 'package:excaui/ui/renter/machine_browse_page.dart';
import 'package:excaui/ui/renter/renter_bookings_page.dart';
import 'package:excaui/ui/renter/renter_profile_page.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';

/// စက်ငှားသူ (Renter) Home — Bottom Nav ၃ ခု:
/// စက်ရှာရန် / ငှားရမ်းမှုများ / ပရိုဖိုင်
class RenterHomeScreen extends StatefulWidget {
  const RenterHomeScreen({Key? key}) : super(key: key);

  @override
  State<RenterHomeScreen> createState() => _RenterHomeScreenState();
}

class _RenterHomeScreenState extends State<RenterHomeScreen> {
  int _currentIndex = 0;

  // Tab ပြန်ကူးလျှင် စာရင်းများ refresh လုပ်ရန် (Owner စက်အသစ်/status ပြောင်းလဲမှု ချက်ချင်းမြင်ရန်)
  final GlobalKey<MachineBrowsePageState> _browseKey =
      GlobalKey<MachineBrowsePageState>();
  final GlobalKey<RenterBookingsPageState> _bookingsKey =
      GlobalKey<RenterBookingsPageState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.pageBg,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          MachineBrowsePage(key: _browseKey),
          RenterBookingsPage(key: _bookingsKey),
          const RenterProfilePage(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) {
          setState(() => _currentIndex = i);
          // Tab ပြန်ဖွင့်လျှင် နောက်ဆုံး data ကို ပြန်ဆွဲမည်
          if (i == 0) _browseKey.currentState?.refresh();
          if (i == 1) _bookingsKey.currentState?.refresh();
        },
        type: BottomNavigationBarType.fixed,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search, color: ExcaColors.yellow),
            label: 'စက်ရှာရန်',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment_outlined),
            activeIcon: Icon(Icons.assignment, color: ExcaColors.yellow),
            label: 'ငှားရမ်းမှုများ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person, color: ExcaColors.yellow),
            label: 'ပရိုဖိုင်',
          ),
        ],
      ),
    );
  }
}
