import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/layout/breakpoints.dart';
import '../../../core/widgets/state_views.dart';
import '../../auth/domain/auth_user.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/logout_button.dart';
import '../domain/event_status.dart';
import 'event_status_controller.dart';

/// Salle d'attente (F-15 à F-17) : compte à rebours calé sur le serveur.
/// À zéro, le controller redemande l'état et le router bascule vers les jeux.
class WaitingRoomScreen extends ConsumerWidget {
  const WaitingRoomScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<EventStatus> status = ref.watch(
      eventStatusControllerProvider,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Salle d\'attente'),
        actions: const <Widget>[LogoutButton()],
      ),
      body: switch (status) {
        AsyncData<EventStatus>(:final EventStatus value) => _WaitingContent(
          status: value,
        ),
        AsyncError<EventStatus>(:final Object error) => AppErrorView(
          error: error,
          onRetry: () => ref.invalidate(eventStatusControllerProvider),
        ),
        _ => const AppLoadingView(
          label: 'Récupération de l\'heure officielle…',
        ),
      },
    );
  }
}

class _WaitingContent extends ConsumerWidget {
  const _WaitingContent({required this.status});

  final EventStatus status;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final AuthUser? user = ref.watch(authControllerProvider).value;
    final bool closed = status.phase == EventPhase.closed;

    return ResponsiveCenter(
      maxWidth: 720,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (user != null)
            Text(
              'Bonjour ${user.firstName} !',
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 8),
          Text(
            closed
                ? 'Les jeux sont terminés. Merci d\'avoir participé !'
                : 'Les jeux ouvrent dans',
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          if (!closed) const _CountdownCard(),
          const SizedBox(height: 16),
          _OpeningInfo(status: status),
        ],
      ),
    );
  }
}

class _CountdownCard extends ConsumerWidget {
  const _CountdownCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final Duration remaining =
        ref.watch(openingCountdownProvider).value ?? Duration.zero;
    final CountdownParts parts = splitCountdown(remaining);
    final bool reachedZero = remaining == Duration.zero;

    return Card(
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 12),
        child: reachedZero
            ? const _OpeningNow()
            : Semantics(
                label:
                    '${parts.days} jours, ${parts.hours} heures, '
                    '${parts.minutes} minutes et ${parts.seconds} secondes',
                excludeSemantics: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    _CountdownUnit(value: parts.days, label: 'jours'),
                    _CountdownUnit(value: parts.hours, label: 'heures'),
                    _CountdownUnit(value: parts.minutes, label: 'minutes'),
                    _CountdownUnit(value: parts.seconds, label: 'secondes'),
                  ],
                ),
              ),
      ),
    );
  }
}

class _CountdownUnit extends StatelessWidget {
  const _CountdownUnit({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool large = WindowSize.of(context) != WindowSize.compact;
    final TextStyle? numberStyle =
        (large ? theme.textTheme.displayMedium : theme.textTheme.headlineLarge)
            ?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: Text(
            value.toString().padLeft(2, '0'),
            key: ValueKey<int>(value),
            style: numberStyle,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}

class _OpeningNow extends StatelessWidget {
  const _OpeningNow();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      children: <Widget>[
        CircularProgressIndicator(color: theme.colorScheme.onPrimaryContainer),
        const SizedBox(height: 12),
        Text(
          'Ouverture en cours…',
          style: theme.textTheme.titleLarge?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
      ],
    );
  }
}

/// Date d'ouverture en heure de Libreville, et avertissement si l'état vient
/// du cache (pas de réseau).
class _OpeningInfo extends StatelessWidget {
  const _OpeningInfo({required this.status});

  final EventStatus status;

  /// Libreville = UTC+1, sans heure d'été (section 7).
  static const Duration _librevilleOffset = Duration(hours: 1);

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final DateFormat format = DateFormat("EEEE d MMMM yyyy 'à' HH'h'mm", 'fr');
    final String opening = format.format(
      status.opensAt.toUtc().add(_librevilleOffset),
    );
    final String updated = DateFormat('HH:mm', 'fr').format(status.fetchedAt);
    return Column(
      children: <Widget>[
        Text(
          'Ouverture : $opening (heure de Libreville)',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        if (status.isStale) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            'Hors ligne : dernière mise à jour à $updated. '
            'L\'ouverture réelle sera confirmée par le serveur.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
