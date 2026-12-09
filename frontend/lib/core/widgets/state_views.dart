import 'package:material_ui/material_ui.dart';

import '../errors/app_failure.dart';
import '../layout/breakpoints.dart';

/// Écran de chargement centré, avec un texte pour dire ce qui se passe.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key, this.label = 'Chargement…'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(label, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

/// Erreur affichée proprement, avec un bouton « Réessayer » si possible.
/// N'importe quelle erreur est acceptée : l'appli ne montre jamais une trace
/// technique à l'utilisateur.
class AppErrorView extends StatelessWidget {
  const AppErrorView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppFailure failure = error is AppFailure
        ? error as AppFailure
        : const UnknownFailure();
    final IconData icon = switch (failure) {
      NetworkFailure() => Icons.wifi_off_rounded,
      ServerFailure() => Icons.cloud_off_rounded,
      ForbiddenFailure() || GamesNotOpenFailure() => Icons.lock_outline_rounded,
      _ => Icons.error_outline_rounded,
    };
    return ResponsiveCenter(
      maxWidth: 420,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 56, color: theme.colorScheme.error),
          const SizedBox(height: 16),
          Text(
            failure.message,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          if (onRetry != null) ...<Widget>[
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Réessayer'),
            ),
          ],
        ],
      ),
    );
  }
}

/// Titre de l'appli, réutilisé sur les écrans d'accueil.
class BrandTitle extends StatelessWidget {
  const BrandTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: <Widget>[
        Icon(Icons.science_rounded, size: 48, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          'Black Month Science',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Scientifiques, découvertes et faits d\'Afrique et du Gabon',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
