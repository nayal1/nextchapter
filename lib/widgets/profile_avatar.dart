import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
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

    final c = AppColors.of(context);
    final text = Theme.of(context).textTheme;

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: c.primary,
                child: Text(
                  auth.initial,
                  style: TextStyle(color: c.onPrimary, fontSize: 22),
                ),
              ),
              const SizedBox(height: 12),
              Text(auth.displayName, style: text.titleLarge),
              Text(auth.email ?? '', style: text.bodySmall),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () async {
                  await auth.logout();
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                },
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Log out'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = AppColors.of(context);
    final auth = context.watch<AuthProvider>();

    return Padding(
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
    );
  }
}