import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/branding/brand_logo.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/widgets/settings_buttons.dart';
import '../../auth/presentation/logout_button.dart';
import 'games_strings.dart';

/// Onglets de l'espace joueur.
enum PlayerTab {
  games(
    RoutePaths.games,
    Icons.sports_esports_outlined,
    Icons.sports_esports_rounded,
  ),
  leaderboard(
    RoutePaths.leaderboard,
    Icons.leaderboard_outlined,
    Icons.leaderboard_rounded,
  ),
  profile(
    RoutePaths.profile,
    Icons.person_outline_rounded,
    Icons.person_rounded,
  );

  const PlayerTab(this.path, this.icon, this.selectedIcon);

  final String path;
  final IconData icon;
  final IconData selectedIcon;

  String label(AppStrings s) => switch (this) {
    PlayerTab.games => s.navGames,
    PlayerTab.leaderboard => s.navLeaderboard,
    PlayerTab.profile => s.navProfile,
  };
}

/// Cadre commun des pages joueur : en-tête avec le logo, langue, thème,
/// déconnexion ; barre de navigation en bas sur téléphone, rail latéral sur
/// tablette et ordinateur.
class PlayerShell extends StatelessWidget {
  const PlayerShell({super.key, required this.tab, required this.body});

  final PlayerTab tab;
  final Widget body;

  void _go(BuildContext context, int index) {
    final PlayerTab target = PlayerTab.values[index];
    if (target != tab) context.go(target.path);
  }

  @override
  Widget build(BuildContext context) {
    final AppStrings s = context.s;
    final bool compact = WindowSize.of(context) == WindowSize.compact;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: const BrandWordmark(logoSize: 34),
        actions: const <Widget>[
          SettingsButtons(),
          LogoutButton(),
          SizedBox(width: 8),
        ],
      ),
      body: compact
          ? body
          : Row(
              children: <Widget>[
                NavigationRail(
                  selectedIndex: tab.index,
                  onDestinationSelected: (int i) => _go(context, i),
                  labelType: NavigationRailLabelType.all,
                  groupAlignment: -0.85,
                  destinations: <NavigationRailDestination>[
                    for (final PlayerTab t in PlayerTab.values)
                      NavigationRailDestination(
                        icon: Icon(t.icon),
                        selectedIcon: Icon(t.selectedIcon),
                        label: Text(t.label(s)),
                      ),
                  ],
                ),
                const VerticalDivider(width: 1),
                Expanded(child: body),
              ],
            ),
      bottomNavigationBar: compact
          ? NavigationBar(
              selectedIndex: tab.index,
              onDestinationSelected: (int i) => _go(context, i),
              destinations: <NavigationDestination>[
                for (final PlayerTab t in PlayerTab.values)
                  NavigationDestination(
                    icon: Icon(t.icon),
                    selectedIcon: Icon(t.selectedIcon),
                    label: t.label(s),
                  ),
              ],
            )
          : null,
    );
  }
}
