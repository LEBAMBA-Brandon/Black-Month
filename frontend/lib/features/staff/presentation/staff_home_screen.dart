import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/layout/breakpoints.dart';
import '../../auth/domain/auth_user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/logout_button.dart';

/// Accueil du staff : chaque rôle ne voit que ses espaces (section 2).
/// Un scanner ne voit jamais l'administration. Le serveur revérifie le rôle
/// sur chaque route : ce filtrage ne sert qu'à l'ergonomie.
class StaffHomeScreen extends ConsumerWidget {
  const StaffHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AuthUser? user = ref.watch(authControllerProvider).value;
    final UserRole role = user?.role ?? UserRole.participant;

    final List<_StaffSpace> spaces = <_StaffSpace>[
      if (role == UserRole.scanner || role == UserRole.superAdmin)
        const _StaffSpace(
          icon: Icons.qr_code_scanner_rounded,
          title: 'Contrôle d\'accès',
          subtitle: 'Scanner les billets à l\'entrée',
          lot: 'Scanner',
        ),
      if (role == UserRole.editor || role == UserRole.superAdmin)
        const _StaffSpace(
          icon: Icons.menu_book_rounded,
          title: 'Fiches et quiz',
          subtitle: 'Créer, publier et imprimer les QR des fiches',
          lot: 'Admin',
        ),
      if (role == UserRole.superAdmin)
        const _StaffSpace(
          icon: Icons.dashboard_rounded,
          title: 'Administration',
          subtitle: 'Participants, ouverture des jeux, staff, audit',
          lot: 'Admin',
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Espace staff'),
        actions: const <Widget>[LogoutButton()],
      ),
      body: ResponsiveCenter(
        maxWidth: 720,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              user == null ? 'Bienvenue' : 'Bienvenue, ${user.firstName}',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Chip(
              avatar: Icon(
                Icons.badge_outlined,
                color: theme.colorScheme.primary,
              ),
              label: Text(role.label),
            ),
            const SizedBox(height: 24),
            for (final _StaffSpace space in spaces) ...<Widget>[
              _StaffSpaceTile(space: space),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}

class _StaffSpace {
  const _StaffSpace({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.lot,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// Lot du planning (section 14.1) qui livrera cet espace.
  final String lot;
}

class _StaffSpaceTile extends StatelessWidget {
  const _StaffSpaceTile({required this.space});

  final _StaffSpace space;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(space.icon, color: theme.colorScheme.tertiary),
        title: Text(space.title),
        subtitle: Text(
          '${space.subtitle}\nLivré avec le lot « ${space.lot} ».',
        ),
        isThreeLine: true,
        enabled: false,
      ),
    );
  }
}
