import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
      tooltip: 'Se déconnecter',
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
    final String message = pending == 0
        ? 'Vous pourrez vous reconnecter à tout moment.'
        : 'Vous avez $pending action(s) de jeu pas encore envoyée(s). Elles '
              'restent sur cet appareil et partiront quand vous vous '
              'reconnecterez.';
    return AlertDialog(
      title: const Text('Se déconnecter ?'),
      content: Text(message),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Se déconnecter'),
        ),
      ],
    );
  }
}
