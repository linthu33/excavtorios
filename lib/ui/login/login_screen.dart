import 'package:excaui/bloc/user/cubit/user_cubit.dart';
import 'package:excaui/home_tab_screen.dart';
import 'package:excaui/ui/admin/admin_home_screen.dart';
import 'package:excaui/ui/renter/renter_home_screen.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'register_screen.dart';
// အောင်မြင်ပါက သွားမည့် Screen

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  // API Error message ကို ဖတ်ရှုရအောင် ပြောင်းလဲမည်
  String _friendlyError(String raw) {
    final clean = raw
        .replaceFirst('Exception: ', '')
        .replaceFirst('Error logging in: ', '')
        .replaceFirst('Error registering user: ', '')
        .trim();
    if (clean.toLowerCase().contains('invalid username or password')) {
      return 'Username သို့မဟုတ် Password မှားနေပါသည်။';
    }
    if (clean.contains('SocketException') ||
        clean.contains('Failed host lookup') ||
        clean.contains('Connection refused')) {
      return 'Server နှင့် ချိတ်ဆက်မရပါ။ Internet စစ်ပါ။';
    }
    return clean;
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submitLogin() {
    if (_formKey.currentState!.validate()) {
      // Cubit မှတဆင့် Login API ကို လှမ်းခေါ်မည်
      context.read<UserCubit>().loginUser(
            username: _usernameController.text.trim(),
            password: _passwordController.text.trim(),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.navy,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: BlocConsumer<UserCubit, UserState>(
              listener: (context, state) {
                // State သည် UserLoaded ဖြစ်ပါက Role အလိုက် Home Screen သို့ သွားမည်
                if (state is UserLoaded) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('အကောင့်ဝင်ခြင်း အောင်မြင်ပါသည်။'),
                      backgroundColor: ExcaColors.income,
                    ),
                  );
                  if (state.user.role == 'renter') {
                    // စက်ငှားသူ → Renter Home (စက်ရှာ/ငှားရမ်းမှု/ပရိုဖိုင်)
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const RenterHomeScreen()),
                    );
                  } else if (state.user.role == 'admin') {
                    // 🔐 Admin → အကောင့်ခွင့်ပြု Screen
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const AdminHomeScreen()),
                    );
                  } else {
                    // စက်ပိုင်ရှင်/Admin → POS Home (Page အားလုံး)
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => HomeTabScreen()),
                    );
                  }
                } else if (state is UserError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(_friendlyError(state.message)),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              builder: (context, state) {
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ExcaHub Logo
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.precision_manufacturing,
                          color: ExcaColors.yellow,
                          size: 34,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'ExcaHub',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'စက်လည်ပတ်မှုစာရင်း & ကုန်ကျစရိတ်ခြုံငုံသုံးသပ်ချက်',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Login Form Card
                    ExcaCard(
                      padding: const EdgeInsets.all(20),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextFormField(
                              controller: _usernameController,
                              textInputAction: TextInputAction.next,
                              decoration: const InputDecoration(
                                labelText: 'Username',
                                prefixIcon: Icon(Icons.person_outline),
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Username ကို ထည့်သွင်းပေးပါ။';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _passwordController,
                              obscureText: _obscurePassword,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                prefixIcon: const Icon(Icons.lock_outline),
                                border: const OutlineInputBorder(),
                                suffixIcon: IconButton(
                                  icon: Icon(
                                    _obscurePassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                  onPressed: () => setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  }),
                                ),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Password ကို ထည့်သွင်းပေးပါ။';
                                }
                                return null;
                              },
                              onFieldSubmitted: (_) => _submitLogin(),
                            ),
                            const SizedBox(height: 24),
                            // Loading ဖြစ်နေပါက Spinner ပြမည်
                            state is UserLoading
                                ? const Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : ExcaYellowButton(
                                    icon: Icons.login,
                                    label: 'အကောင့်ဝင်မည် (Login)',
                                    onTap: _submitLogin,
                                  ),
                            const SizedBox(height: 12),
                            TextButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const RegisterScreen(),
                                  ),
                                );
                              },
                              child: const Text(
                                'အကောင့်မရှိသေးပါလား? အကောင့်အသစ်ဖွင့်မည်',
                                style: TextStyle(
                                  color: ExcaColors.yellowDark,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
