import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
import '../screens/account_screen.dart';
import '../theme/app_theme.dart';
import '../utils/auth_guard.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key});

  Future<void> _onTap(BuildContext context) async {
    final auth = context.read<AuthProvider>();

    if (!auth.isLoggedIn) {
      await requireLogin(context);
      return;
    }
    if (!context.mounted) return;

    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const AccountScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final auth = context.watch<AuthProvider>();
    final isDark = context.watch<ThemeProvider>().isDark;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: isDark ? 'Light theme' : 'Dark theme',
          onPressed: () => context.read<ThemeProvider>().toggle(),
          icon: Icon(
            isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 4, right: 16),
          child: GestureDetector(
            onTap: () => _onTap(context),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: c.primary,
              child: auth.isLoggedIn
                  ? Text(
                      auth.initial,
                      style: TextStyle(color: c.onPrimary, fontSize: 13),
                    )
                  : Icon(Icons.person_outline, size: 18, color: c.onPrimary),
            ),
          ),
        ),
      ],
    );
  }
}