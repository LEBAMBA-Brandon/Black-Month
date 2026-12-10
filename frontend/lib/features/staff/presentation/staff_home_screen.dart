import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/widgets/settings_buttons.dart';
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
    final AppStrings s = context.s;
    final AuthUser? user = ref.watch(authControllerProvider).value;
    final UserRole role = user?.role ?? UserRole.participant;
    final bool canAdmin =
        role == UserRole.editor || role == UserRole.superAdmin;

    final List<_StaffSpace> spaces = <_StaffSpace>[
      if (canAdmin)
        _StaffSpace(
          icon: Icons.dashboard_rounded,
          title: s.t('Admin dashboard', 'Tableau de bord'),
          subtitle: s.t(
            'Event control, presentation demo, statistics, participants',
            'Pilotage de l\'événement, démo, statistiques, participants',
          ),
          route: RoutePaths.admin,
        ),
      if (role == UserRole.scanner || role == UserRole.superAdmin)
        _StaffSpace(
          icon: Icons.qr_code_scanner_rounded,
          title: s.t('Access control', 'Contrôle d\'accès'),
          subtitle: s.t(
            'Scan tickets at the entrance',
            'Scanner les billets à l\'entrée',
          ),
        ),
      if (canAdmin)
        _StaffSpace(
          icon: Icons.menu_book_rounded,
          title: s.t('Fact sheets and questions', 'Fiches et questions'),
          subtitle: s.t(
            'Create, publish and print the QR codes of the sheets',
            'Créer, publier et imprimer les QR des fiches',
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(s.t('Staff area', 'Espace staff')),
        actions: const <Widget>[
          SettingsButtons(),
          LogoutButton(),
          SizedBox(width: 8),
        ],
      ),
      body: ResponsiveCenter(
        maxWidth: 720,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              user == null
                  ? s.t('Welcome', 'Bienvenue')
                  : s.t(
                      'Welcome, ${user.firstName}',
                      'Bienvenue, ${user.firstName}',
                    ),
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                avatar: Icon(
                  Icons.badge_outlined,
                  color: theme.colorScheme.primary,
                ),
                label: Text(roleLabel(s, role)),
              ),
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

/// Nom du rôle dans la langue choisie (la couche domaine reste neutre).
String roleLabel(AppStrings s, UserRole role) => switch (role) {
  UserRole.participant => s.t('Participant', 'Participant'),
  UserRole.scanner => s.t('Scanner', 'Contrôleur'),
  UserRole.editor => s.t('Editor', 'Éditeur'),
  UserRole.superAdmin => s.t('Super admin', 'Super-admin'),
};

class _StaffSpace {
  const _StaffSpace({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.route,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  /// Écran déjà disponible ; `null` = livré dans un prochain lot.
  final String? route;
}

class _StaffSpaceTile extends StatelessWidget {
  const _StaffSpaceTile({required this.space});

  final _StaffSpace space;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final String? route = space.route;
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Icon(space.icon, color: theme.colorScheme.tertiary),
        title: Text(space.title),
        subtitle: Text(
          route == null
              ? '${space.subtitle}\n${s.t('Coming in a next release.', 'Disponible dans une prochaine version.')}'
              : space.subtitle,
        ),
        isThreeLine: route == null,
        enabled: route != null,
        trailing: route == null
            ? null
            : const Icon(Icons.chevron_right_rounded),
        onTap: route == null ? null : () => context.go(route),
      ),
    );
  }
}
