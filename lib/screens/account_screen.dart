import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/orders_provider.dart';
import '../providers/settings_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../utils/auth_guard.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/empty_state.dart';
import 'change_password_screen.dart';
import 'edit_profile_screen.dart';
import 'purchases_screen.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  void _open(BuildContext context, Widget screen) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    await context.read<AuthProvider>().logout();
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    final auth = context.watch<AuthProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;
    final personalized = context.watch<SettingsProvider>().personalized;
    final ordersCount = context.watch<OrdersProvider>().count;

    if (!auth.isLoggedIn) {
      return Scaffold(
        appBar: AppBar(title: const Text('Account')),
        body: EmptyState(
          icon: Icons.person_outline,
          title: 'Sign in to see your account',
          message: 'Your profile and purchases are kept in your account.',
          actionLabel: 'Sign in',
          onAction: () => requireLogin(context),
        ),
        bottomNavigationBar: const AppBottomNav(),
      );
    }

    Widget section(List<Widget> children) => Card(
          margin: EdgeInsets.zero,
          color: c.surface,
          surfaceTintColor: Colors.transparent,
          elevation: 2,
          shadowColor: c.shadow,
          shape: AppTheme.cardShape,
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        );

    Widget menuTile(
      IconData icon,
      String title,
      VoidCallback onTap, {
      String? subtitle,
    }) =>
        ListTile(
          leading: Icon(icon, color: c.primary),
          title: Text(title, style: text.bodyMedium),
          subtitle: subtitle == null
              ? null
              : Text(subtitle, style: text.bodySmall),
          trailing: Icon(Icons.chevron_right, color: c.muted),
          onTap: onTap,
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Account')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundColor: c.primary,
                child: Text(
                  auth.initial,
                  style: TextStyle(color: c.onPrimary, fontSize: 32),
                ),
              ),
              const SizedBox(height: 12),
              Text(auth.displayName, style: text.headlineMedium),
              Text(auth.email ?? '', style: text.bodySmall),
              if (auth.phone.isNotEmpty) Text(auth.phone, style: text.bodySmall),
            ],
          ),
          const SizedBox(height: 24),

          section([
            menuTile(
              Icons.edit_outlined,
              'Edit Profile',
              () => _open(context, const EditProfileScreen()),
            ),
            Divider(height: 1, color: c.border),
            menuTile(
              Icons.lock_outline,
              'Change Password',
              () => _open(context, const ChangePasswordScreen()),
            ),
            Divider(height: 1, color: c.border),
            menuTile(
              Icons.receipt_long_outlined,
              'Previous Purchases',
              () => _open(context, const PurchasesScreen()),
              subtitle: ordersCount == 0
                  ? 'No orders yet'
                  : '$ordersCount order${ordersCount == 1 ? '' : 's'}',
            ),
          ]),
          const SizedBox(height: 16),

          section([
            SwitchListTile(
              secondary: Icon(Icons.dark_mode_outlined, color: c.primary),
              title: Text('Dark mode', style: text.bodyMedium),
              value: isDark,
              onChanged: (_) => context.read<ThemeProvider>().toggle(),
            ),
            Divider(height: 1, color: c.border),
            SwitchListTile(
              secondary: Icon(Icons.auto_awesome_outlined, color: c.primary),
              title: Text('Personalized recommendations', style: text.bodyMedium),
              subtitle: Text(
                'Suggest books based on your favorites',
                style: text.bodySmall,
              ),
              value: personalized,
              onChanged: (value) =>
                  context.read<SettingsProvider>().setPersonalized(value),
            ),
          ]),
          const SizedBox(height: 24),

          OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout, size: 18),
            label: const Text('Log out'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 50),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const AppBottomNav(),
    );
  }
}