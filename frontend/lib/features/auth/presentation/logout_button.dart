import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/sync/sync_controller.dart';
import 'auth_controller.dart';

/// Bouton de déconnexion. Prévient si des actions de jeu ne sont pas encore
/// envoyées : elles restent sur l'appareil et partiront à la reconnexion.
class LogoutButton extends ConsumerWidget {
  const LogoutButton({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final int pending = ref.read(syncControllerProvider).pendingCount;
    final bool confirmed =
        await showDialog<bool>(
          context: context,
          builder: (BuildContext context) => _LogoutDialog(pending: pending),
        ) ??
        false;
    if (!confirmed) return;
    await ref.read(authControllerProvider.notifier).logout();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: context.s.signOut,
      onPressed: () => _logout(context, ref),
      icon: const Icon(Icons.logout_rounded),
    );
  }
}

class _LogoutDialog extends StatelessWidget {
  const _LogoutDialog({required this.pending});

  final int pending;

  @override
  Widget build(BuildContext context) {
    final AppStrings s = context.s;
    final String message = pending == 0
        ? s.signOutNoPending
        : s.signOutPending(pending);
    return AlertDialog(
      title: Text(s.signOutQuestion),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(s.signOut),
        ),
      ],
    );
  }
}
