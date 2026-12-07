// main.dart

import 'package:excaui/bloc/dashboard/cubit/dashboard_cubit.dart';
import 'package:excaui/bloc/prebind/cubit/prebind_cubit.dart';
import 'package:excaui/bloc/purchase/bloc/dpurchase_bloc.dart';
import 'package:excaui/repo/dashboard_repository.dart';import 'package:excaui/repo/diesel_balance_repository.dart';
import 'package:excaui/repo/diesel_purchase_repository.dart';
import 'package:excaui/repo/diesel_sale_repository.dart';
import 'package:excaui/repo/excavator_repository.dart';
import 'package:excaui/repo/prebind_repo.dart';
import 'package:excaui/repo/rental_repositories.dart';
import 'package:excaui/repo/user_repo.dart';
import 'package:excaui/bloc/user/cubit/user_cubit.dart';
import 'package:excaui/ui/login/login_screen.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// BLoCs
import 'package:excaui/bloc/dsale/bloc/dsale_bloc.dart';

import 'package:excaui/bloc/dbalance/bloc/dbalance_bloc.dart';
import 'package:excaui/bloc/excavator/bloc/excavator_bloc.dart';
import 'package:excaui/constant/app_session.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  // 🔐 Owner isolation — အရင် session (user id) ကို ပြန်ဖတ်မည်
  await AppSession.load();
  //print(AppConfigUrl.baseapiV1 + AppConfigUrl.apiKey);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider(create: (_) => ExcavatorRepository()),
        RepositoryProvider(create: (_) => DieselSaleRepository()),
        RepositoryProvider(create: (_) => DieselPurchaseRepository()),
        RepositoryProvider(create: (_) => DieselBalanceRepository()),
        RepositoryProvider(create: (_) => PrebindRepo()),
        RepositoryProvider(create: (_) => DashboardRepository()),
        RepositoryProvider(create: (_) => UserRepository()),
        RepositoryProvider(create: (_) => MachineRepository()),
        RepositoryProvider(create: (_) => RentalRequestRepository()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                ExcavatorBloc(repository: context.read<ExcavatorRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                DsaleBloc(repository: context.read<DieselSaleRepository>()),
          ),
          BlocProvider(
            create: (context) => DpurchaseBloc(
              repository: context.read<DieselPurchaseRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => DbalanceBloc(
              repository: context.read<DieselBalanceRepository>(),
            ),
          ),
          BlocProvider(
            create: (context) => PrebindCubit(context.read<PrebindRepo>()),
          ),
          BlocProvider(
            create: (context) =>
                DashboardCubit(repository: context.read<DashboardRepository>()),
          ),
          BlocProvider(
            create: (context) =>
                UserCubit(userRepository: context.read<UserRepository>()),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'ExcaHub',
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: ExcaColors.yellow,
            ).copyWith(
              primary: ExcaColors.yellow,
              secondary: ExcaColors.navy,
              surface: ExcaColors.pageBg,
            ),
            scaffoldBackgroundColor: ExcaColors.pageBg,
            appBarTheme: const AppBarTheme(
              backgroundColor: ExcaColors.navy,
              foregroundColor: ExcaColors.yellow,
              iconTheme: IconThemeData(color: ExcaColors.yellow),
              elevation: 0,
              centerTitle: false,
            ),
            bottomNavigationBarTheme: const BottomNavigationBarThemeData(
              backgroundColor: ExcaColors.navy,
              selectedItemColor: ExcaColors.yellow,
              unselectedItemColor: Colors.white54,
              type: BottomNavigationBarType.fixed,
            ),
            floatingActionButtonTheme: const FloatingActionButtonThemeData(
              backgroundColor: ExcaColors.yellow,
              foregroundColor: Colors.black87,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            cardTheme: CardThemeData(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: ExcaColors.border),
              ),
            ),
          ),
          home: const LoginScreen(),
        ),
      ),
    );
  }
}
