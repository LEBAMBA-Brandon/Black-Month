import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/layout/breakpoints.dart';
import '../../auth/domain/auth_user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/logout_button.dart';

/// Accueil des jeux, affiché quand le serveur déclare l'événement ouvert.
///
/// Les deux jeux du MVP sont décrits ici. Leurs écrans (scan des fiches,
/// quiz, classement) arrivent avec le lot « Jeux », alimentés par
/// `GET /games` (F-31 : le catalogue vient de la base).
class GamesHubScreen extends ConsumerWidget {
  const GamesHubScreen({super.key});

  static const _GameCard _hunt = _GameCard(
    icon: Icons.qr_code_scanner_rounded,
    title: 'Chasse aux savants',
    description:
        'Trouvez les QR codes cachés sur le lieu et collectez les fiches des '
        'scientifiques. 10 points par fiche.',
    tone: _CardTone.primary,
  );

  static const _GameCard _quiz = _GameCard(
    icon: Icons.quiz_rounded,
    title: 'Quiz des savants',
    description:
        'Chaque fiche collectée débloque des questions. 20 points par bonne '
        'réponse, une seule tentative.',
    tone: _CardTone.tertiary,
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AuthUser? user = ref.watch(authControllerProvider).value;
    final bool wide = WindowSize.of(context) != WindowSize.compact;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Les jeux sont ouverts'),
        actions: const <Widget>[LogoutButton()],
      ),
      body: ResponsiveCenter(
        maxWidth: 960,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              user == null
                  ? 'À vous de jouer !'
                  : 'À vous de jouer, ${user.firstName} !',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 24),
            if (wide)
              const IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Expanded(child: _hunt),
                    SizedBox(width: 16),
                    Expanded(child: _quiz),
                  ],
                ),
              )
            else
              const Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[_hunt, SizedBox(height: 16), _quiz],
              ),
          ],
        ),
      ),
    );
  }
}

enum _CardTone { primary, tertiary }

class _GameCard extends StatelessWidget {
  const _GameCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.tone,
  });

  final IconData icon;
  final String title;
  final String description;
  final _CardTone tone;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final TextTheme text = Theme.of(context).textTheme;
    final (Color background, Color foreground) = switch (tone) {
      _CardTone.primary => (scheme.primaryContainer, scheme.onPrimaryContainer),
      _CardTone.tertiary => (
        scheme.tertiaryContainer,
        scheme.onTertiaryContainer,
      ),
    };
    return Card(
      color: background,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(icon, size: 40, color: foreground),
            const SizedBox(height: 12),
            Text(title, style: text.titleLarge?.copyWith(color: foreground)),
            const SizedBox(height: 8),
            Text(
              description,
              style: text.bodyMedium?.copyWith(color: foreground),
            ),
          ],
        ),
      ),
    );
  }
}
