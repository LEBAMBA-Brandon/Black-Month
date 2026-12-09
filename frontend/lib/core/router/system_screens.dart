import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/auth_controller.dart';
import '../layout/breakpoints.dart';
import '../widgets/state_views.dart';
import 'route_paths.dart';

/// Affiché pendant que la session est rétablie au démarrage. En cas d'erreur
/// (compte désactivé, panne), propose de réessayer au lieu de bloquer.
class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Object? error = ref.watch(authControllerProvider).error;
    return Scaffold(
      body: error == null
          ? const ResponsiveCenter(
              maxWidth: 420,
              child: Column(
                children: <Widget>[
                  BrandTitle(),
                  SizedBox(height: 32),
                  AppLoadingView(label: 'Ouverture de votre session…'),
                ],
              ),
            )
          : AppErrorView(
              error: error,
              onRetry: ref.read(authControllerProvider.notifier).retry,
            ),
    );
  }
}

class ForbiddenScreen extends StatelessWidget {
  const ForbiddenScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _MessageScreen(
      icon: Icons.lock_outline_rounded,
      title: 'Accès refusé',
      message: 'Cette page est réservée à un autre rôle.',
    );
  }
}

class NotFoundScreen extends StatelessWidget {
  const NotFoundScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _MessageScreen(
      icon: Icons.explore_off_rounded,
      title: 'Page introuvable',
      message: 'Le lien est peut-être incomplet ou a expiré.',
    );
  }
}

class _MessageScreen extends StatelessWidget {
  const _MessageScreen({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      body: ResponsiveCenter(
        maxWidth: 420,
        child: Column(
          children: <Widget>[
            Icon(icon, size: 64, color: theme.colorScheme.tertiary),
            const SizedBox(height: 16),
            Text(title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            FilledButton.tonal(
              onPressed: () => context.go(RoutePaths.home),
              child: const Text('Retour à l\'accueil'),
            ),
          ],
        ),
      ),
    );
  }
}
