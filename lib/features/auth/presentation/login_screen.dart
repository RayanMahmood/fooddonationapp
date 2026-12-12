import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../core/widgets/custom_text_field.dart';
import '../../../core/widgets/status_chip.dart';
import 'auth_controller.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController(text: 'donor@foodshare.org');
  final _passwordController = TextEditingController(text: 'password123');
  String _selectedRole = 'donor';

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _selectRole(String role) {
    setState(() {
      _selectedRole = role;
      if (role == 'donor') {
        _emailController.text = 'donor@foodshare.org';
        _passwordController.text = 'password123';
      } else if (role == 'ngo') {
        _emailController.text = 'rizq@foodshare.org';
        _passwordController.text = 'password123';
      } else if (role == 'volunteer') {
        _emailController.text = 'volunteer@foodshare.org';
        _passwordController.text = 'password123';
      }
    });
  }

  void _onLogin() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await ref.read(authProvider.notifier).login(
          _emailController.text.trim(),
          _passwordController.text,
        );

    if (success && mounted) {
      final user = ref.read(authProvider).user;
      if (user != null) {
        if (user.role == 'donor') context.go('/donor/home');
        if (user.role == 'ngo') {
          context.go(user.ngoStatus == 'pending' ? '/ngo-verification' : '/ngo/dashboard');
        }
        if (user.role == 'volunteer') context.go('/volunteer/home');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Center(
                  child: Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      color: AppTokens.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.volunteer_activism,
                      size: 32,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  AppStrings.appName,
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 4),
                Text(
                  AppStrings.tagline,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),

                // Role selection chips
                Text(
                  AppStrings.role,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    StatusChip(
                      label: AppStrings.donor,
                      isSelected: _selectedRole == 'donor',
                      onTap: () => _selectRole('donor'),
                    ),
                    StatusChip(
                      label: AppStrings.ngo,
                      isSelected: _selectedRole == 'ngo',
                      onTap: () => _selectRole('ngo'),
                    ),
                    StatusChip(
                      label: AppStrings.volunteer,
                      isSelected: _selectedRole == 'volunteer',
                      onTap: () => _selectRole('volunteer'),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                CustomTextField(
                  controller: _emailController,
                  label: AppStrings.email,
                  hint: 'name@example.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) return 'Enter email';
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                CustomTextField(
                  controller: _passwordController,
                  label: AppStrings.password,
                  hint: '••••••••',
                  obscureText: true,
                  validator: (val) {
                    if (val == null || val.isEmpty) return 'Enter password';
                    return null;
                  },
                ),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push('/forgot-password'),
                    child: const Text(
                      AppStrings.forgotPassword,
                      style: TextStyle(color: AppTokens.primary),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                if (authState.error != null) ...[
                  Text(
                    authState.error!,
                    style: const TextStyle(color: AppTokens.error, fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                ],

                CustomButton(
                  label: AppStrings.login,
                  isLoading: authState.isLoading,
                  onPressed: _onLogin,
                ),
                const SizedBox(height: 16),

                CustomButton(
                  label: AppStrings.register,
                  isOutlined: true,
                  onPressed: () => context.push('/register'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
