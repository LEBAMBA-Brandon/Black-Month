import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/validation/form_validators.dart';
import '../../../../core/widgets/form_error_message.dart';
import '../../../waiting_room/domain/event_status.dart';
import '../registration_controller.dart';

/// Compteur de places restantes, relu toutes les 20 s (F-05).
class SeatsRemainingBanner extends StatelessWidget {
  const SeatsRemainingBanner({
    super.key,
    required this.event,
    required this.isLoading,
  });

  final EventStatus? event;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final StatusColors status = context.statusColors;
    final EventStatus? e = event;

    if (e == null) {
      return Text(
        isLoading
            ? 'Chargement des places disponibles…'
            : 'Nombre de places indisponible pour le moment.',
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      );
    }

    final int seats = e.seatsRemaining;
    // Moins de 10 % des places : on passe en couleur d'alerte.
    final bool low = seats > 0 && seats <= 30;
    final Color background = seats <= 0
        ? theme.colorScheme.errorContainer
        : (low ? status.warning : theme.colorScheme.primaryContainer);
    final Color foreground = seats <= 0
        ? theme.colorScheme.onErrorContainer
        : (low ? status.onWarning : theme.colorScheme.onPrimaryContainer);
    final String label = switch (seats) {
      <= 0 => 'Complet : il ne reste aucune place',
      1 => 'Plus qu\'une seule place !',
      _ => '$seats places restantes',
    };

    return Semantics(
      liveRegion: true,
      child: Card(
        color: background,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.event_seat_rounded, color: foreground),
              const SizedBox(width: 10),
              Flexible(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    label,
                    key: ValueKey<int>(seats),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Les 300 places sont prises : le formulaire est remplacé (F-06), avec la
/// liste d'attente en option (F-07).
class RegistrationsFullView extends StatelessWidget {
  const RegistrationsFullView({super.key, required this.onJoinWaitlist});

  final VoidCallback onJoinWaitlist;

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      icon: Icons.event_busy_rounded,
      title: 'Inscriptions complètes',
      message:
          'Les 300 places ont toutes été attribuées. Vous pouvez rejoindre la '
          'liste d\'attente : si une place se libère, vous recevrez un email '
          'et aurez 48 heures pour la confirmer.',
      actions: <Widget>[
        FilledButton(
          onPressed: onJoinWaitlist,
          child: const Text('Rejoindre la liste d\'attente'),
        ),
        TextButton(
          onPressed: () => context.go(RoutePaths.login),
          child: const Text('Déjà inscrit ? Se connecter'),
        ),
      ],
    );
  }
}

/// Inscriptions fermées par l'organisation (F-46).
class RegistrationClosedView extends StatelessWidget {
  const RegistrationClosedView({super.key});

  @override
  Widget build(BuildContext context) {
    return _InfoCard(
      icon: Icons.lock_clock_rounded,
      title: 'Inscriptions fermées',
      message:
          'Les inscriptions ne sont pas ouvertes pour le moment. Revenez plus '
          'tard ou suivez les annonces de l\'organisation.',
      actions: <Widget>[
        TextButton(
          onPressed: () => context.go(RoutePaths.login),
          child: const Text('Déjà inscrit ? Se connecter'),
        ),
      ],
    );
  }
}

/// Le code était bon, mais la dernière place vient d'être prise.
class SeatsFullView extends ConsumerWidget {
  const SeatsFullView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RegistrationState state = ref.watch(registrationControllerProvider);
    final RegistrationController controller = ref.read(
      registrationControllerProvider.notifier,
    );
    return _InfoCard(
      icon: Icons.hourglass_top_rounded,
      title: 'La dernière place vient d\'être prise',
      message:
          'Votre adresse email est bien vérifiée, mais les 300 places sont '
          'désormais attribuées. Rejoignez la liste d\'attente : si une place '
          'se libère, vous recevrez un email et aurez 48 heures pour la '
          'confirmer.',
      error: state.failure?.message,
      actions: <Widget>[
        FilledButton(
          onPressed: state.isSubmitting ? null : controller.joinWaitlist,
          child: state.isSubmitting
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                )
              : const Text('Rejoindre la liste d\'attente'),
        ),
        TextButton(
          onPressed: state.isSubmitting
              ? null
              : () => context.go(RoutePaths.login),
          child: const Text('Non merci'),
        ),
      ],
    );
  }
}

/// Inscrit sur la liste d'attente.
class WaitlistedView extends StatelessWidget {
  const WaitlistedView({super.key, this.position});

  final int? position;

  @override
  Widget build(BuildContext context) {
    final String rank = position == null
        ? ''
        : ' Vous êtes en position $position.';
    return _InfoCard(
      icon: Icons.how_to_reg_rounded,
      title: 'Vous êtes sur la liste d\'attente',
      message:
          'C\'est noté !$rank Si une place se libère, nous vous enverrons un '
          'email : vous aurez alors 48 heures pour la confirmer.',
      actions: <Widget>[
        FilledButton.tonal(
          onPressed: () => context.go(RoutePaths.login),
          child: const Text('Retour à l\'accueil'),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.message,
    required this.actions,
    this.error,
  });

  final IconData icon;
  final String title;
  final String message;
  final List<Widget> actions;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Icon(icon, size: 56, color: theme.colorScheme.tertiary),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            if (error != null) ...<Widget>[
              const SizedBox(height: 16),
              FormErrorMessage(message: error!),
            ],
            const SizedBox(height: 24),
            ...actions.expand(
              (Widget a) => <Widget>[a, const SizedBox(height: 8)],
            ),
          ],
        ),
      ),
    );
  }
}

/// Demande l'email quand l'utilisateur a déjà reçu un code (onglet fermé
/// entre l'envoi du formulaire et la saisie du code).
class ExistingCodeDialog extends StatefulWidget {
  const ExistingCodeDialog({super.key});

  @override
  State<ExistingCodeDialog> createState() => _ExistingCodeDialogState();
}

class _ExistingCodeDialogState extends State<ExistingCodeDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_email.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('J\'ai déjà reçu un code'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _email,
          autofocus: true,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(
            labelText: 'Adresse email utilisée à l\'inscription',
          ),
          validator: FormValidators.email,
          onFieldSubmitted: (_) => _confirm(),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Annuler'),
        ),
        FilledButton(onPressed: _confirm, child: const Text('Continuer')),
      ],
    );
  }
}
