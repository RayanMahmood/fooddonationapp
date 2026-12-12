import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/db/app_database.dart';
import '../../../core/strings/app_strings.dart';
import '../../../core/tokens/app_tokens.dart';
import '../../../core/widgets/custom_button.dart';
import '../../auth/presentation/auth_controller.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _darkMode = false;
  bool _largeText = false;
  bool _notifications = true;

  void _showSwitchAccountDialog() async {
    final repo = ref.read(authRepositoryProvider);
    final users = await repo.getAllUsers();
    final currentUser = ref.read(authProvider).user;

    if (!mounted) return;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(AppStrings.switchAccount),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                final isCurrent = user.id == currentUser?.id;
                return ListTile(
                  title: Text(user.name),
                  subtitle: Text('${user.role.toUpperCase()} (${user.email})'),
                  trailing: isCurrent
                      ? const Icon(Icons.check_circle, color: AppTokens.primary)
                      : null,
                  onTap: () async {
                    final navigator = Navigator.of(context);
                    final router = GoRouter.of(context);
                    navigator.pop();
                    await ref.read(authProvider.notifier).switchAccount(user.id);
                    if (user.role == 'donor') router.go('/donor/home');
                    if (user.role == 'ngo') {
                      router.go(user.ngoStatus == 'pending'
                          ? '/ngo-verification'
                          : '/ngo/dashboard');
                    }
                    if (user.role == 'volunteer') router.go('/volunteer/home');
                  },
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _resetDemoData() async {
    await AppDatabase.instance.resetDemoData();
    await ref.read(authProvider.notifier).checkCurrentUser();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Demo data reset to initial state!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.settings),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          children: [
            if (user != null) ...[
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppTokens.primary,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${user.role.toUpperCase()} • ${user.email}'),
                ),
              ),
              const SizedBox(height: 16),
            ],

            const ListTile(
              leading: Icon(Icons.language),
              title: Text(AppStrings.language),
              trailing: Text('English', style: TextStyle(color: AppTokens.mutedText)),
            ),
            const Divider(),

            SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text(AppStrings.darkMode),
              value: _darkMode,
              onChanged: (val) => setState(() => _darkMode = val),
            ),

            SwitchListTile(
              secondary: const Icon(Icons.text_fields),
              title: const Text(AppStrings.largeText),
              value: _largeText,
              onChanged: (val) => setState(() => _largeText = val),
            ),

            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: const Text(AppStrings.notifications),
              value: _notifications,
              onChanged: (val) => setState(() => _notifications = val),
            ),
            const Divider(),

            ListTile(
              leading: const Icon(Icons.help_outline),
              title: const Text(AppStrings.help),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {},
            ),

            ListTile(
              leading: const Icon(Icons.swap_horiz, color: AppTokens.primary),
              title: const Text(AppStrings.switchAccount,
                  style: TextStyle(color: AppTokens.primary, fontWeight: FontWeight.bold)),
              onTap: _showSwitchAccountDialog,
            ),

            if (user?.role == 'ngo' && user?.ngoStatus == 'pending')
              ListTile(
                leading: const Icon(Icons.verified_user, color: AppTokens.primary),
                title: const Text(AppStrings.approveNgoDebug,
                    style: TextStyle(color: AppTokens.primary, fontWeight: FontWeight.bold)),
                onTap: () async {
                  final router = GoRouter.of(context);
                  await ref.read(authProvider.notifier).approveNgoDebug(user!.id);
                  router.go('/ngo/dashboard');
                },
              ),

            ListTile(
              leading: const Icon(Icons.restore, color: AppTokens.mutedText),
              title: const Text(AppStrings.resetDemoData),
              onTap: _resetDemoData,
            ),

            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: CustomButton(
                label: AppStrings.logout,
                isOutlined: true,
                onPressed: () async {
                  await ref.read(authProvider.notifier).logout();
                  if (context.mounted) context.go('/login');
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
