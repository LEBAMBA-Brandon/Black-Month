import 'package:material_ui/material_ui.dart';

import '../branding/brand_logo.dart';
import '../errors/app_failure.dart';
import '../l10n/app_strings.dart';
import '../layout/breakpoints.dart';

/// Écran de chargement centré, avec un texte pour dire ce qui se passe.
class AppLoadingView extends StatelessWidget {
  const AppLoadingView({super.key, this.label});

  /// `null` : « Chargement… » dans la langue courante.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(label ?? context.s.loading, style: theme.textTheme.bodyLarge),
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
            context.s.failure(failure),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          if (onRetry != null) ...<Widget>[
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(context.s.retry),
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
        const BrandLogo(size: 72, spin: true),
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
          context.s.tagline,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
