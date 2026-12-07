import 'package:excaui/bloc/user/cubit/user_cubit.dart';
import 'package:excaui/ui/login/login_screen.dart';
import 'package:excaui/ui/theme/exca_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  bool _obscurePassword = true;
  String _selectedRole = 'owner'; // 'owner' (စက်ပိုင်ရှင်) / 'renter' (စက်ငှားသူ)

  // API Error message ကို ဖတ်ရှုရအောင် ပြောင်းလဲမည်
  String _friendlyError(String raw) {
    final clean = raw
        .replaceFirst('Exception: ', '')
        .replaceFirst('Error registering user: ', '')
        .replaceFirst('Error logging in: ', '')
        .trim();
    if (clean.toLowerCase().contains('duplicate key') ||
        clean.toLowerCase().contains('e11000')) {
      return 'ဤ Username ဖြင့် အကောင့်ရှိပြီးသားဖြစ်နေပါသည်။';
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
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _submitRegister() {
    if (_formKey.currentState!.validate()) {
      // Cubit မှတဆင့် Register API ကို လှမ်းခေါ်မည် (role ပါပို့မည်)
      context.read<UserCubit>().registerUser(
            name: _nameController.text.trim(),
            username: _usernameController.text.trim(),
            password: _passwordController.text.trim(),
            role: _selectedRole,
          );
    }
  }

  // Role ရွေးချယ်ကတ်
  Widget _buildRoleCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String roleValue,
  }) {
    final bool selected = _selectedRole == roleValue;
    return Material(
      color: selected ? ExcaColors.yellowSoft : Colors.white,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => setState(() => _selectedRole = roleValue),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? ExcaColors.yellowDark : ExcaColors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 24,
                color: selected ? Colors.black87 : Colors.grey,
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: selected ? Colors.black87 : Colors.grey,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(fontSize: 9, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ExcaColors.navy,
      appBar: const ExcaHubAppBar(title: 'အကောင့်အသစ်ဖွင့်ခြင်း'),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: BlocConsumer<UserCubit, UserState>(
              listener: (context, state) {
                if (state is UserLoaded) {
                  // Register အောင်မြင်လျှင် Login Screen သို့ ပြန်သွားမည်
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'အကောင့်ဖွင့်ခြင်း အောင်မြင်ပါသည်။ Admin ခွင့်ပြုချက် ရရှိပြီးမှ အကောင့်ဝင်နိုင်ပါမည်။',
                      ),
                      backgroundColor: ExcaColors.income,
                      duration: Duration(seconds: 4),
                    ),
                  );
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LoginScreen(),
                    ),
                  );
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
                return ExcaCard(
                  padding: const EdgeInsets.all(20),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const Text(
                          'အကောင့်အသစ်ဖွင့်မည်',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            labelText: 'အမည် (Full Name)',
                            prefixIcon: Icon(Icons.badge_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'အမည် ကို ထည့်သွင်းပေးပါ။';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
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
                          textInputAction: TextInputAction.next,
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
                            if (value.trim().length < 4) {
                              return 'Password သည် စာလုံး ၄ လုံးအနည်းဆုံး ရှိရမည်။';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        // Role ရွေးချယ်ရန် (စက်ပိုင်ရှင် / စက်ငှားသူ)
                        const Text(
                          'သင်သည် မည်သို့အသုံးပြုသူ ဖြစ်ပါသလဲ?',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: _buildRoleCard(
                                icon: Icons.precision_manufacturing,
                                title: 'စက်ပိုင်ရှင်',
                                subtitle: 'POS စာရင်းစနစ်',
                                roleValue: 'owner',
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildRoleCard(
                                icon: Icons.person_search_outlined,
                                title: 'စက်ငှားသူ',
                                subtitle: 'စက်များရှာဖွေရန်',
                                roleValue: 'renter',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _confirmPasswordController,
                          obscureText: _obscurePassword,
                          decoration: const InputDecoration(
                            labelText: 'Password အတည်ပြု',
                            prefixIcon: Icon(Icons.lock_reset_outlined),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Password အတည်ပြု ထည့်သွင်းပေးပါ။';
                            }
                            if (value.trim() !=
                                _passwordController.text.trim()) {
                              return 'Password နှစ်ခု မတူညီပါ။';
                            }
                            return null;
                          },
                          onFieldSubmitted: (_) => _submitRegister(),
                        ),
                        const SizedBox(height: 24),
                        // Loading ဖြစ်နေပါက Spinner ပြမည်
                        state is UserLoading
                            ? const Center(
                                child: CircularProgressIndicator(),
                              )
                            : ExcaYellowButton(
                                icon: Icons.app_registration,
                                label: 'အကောင့်အသစ်ဖွင့်မည် (Register)',
                                onTap: _submitRegister,
                              ),
                        const SizedBox(height: 12),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            'အကောင့်ရှိပြီးသားလား? အကောင့်ဝင်မည်',
                            style: TextStyle(
                              color: ExcaColors.yellowDark,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
