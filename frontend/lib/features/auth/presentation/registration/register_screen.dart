import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/widgets/settings_buttons.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../waiting_room/domain/event_status.dart';
import '../../../waiting_room/presentation/event_status_controller.dart';
import '../auth_strings.dart';
import '../registration_controller.dart';
import 'registration_form_view.dart';
import 'registration_status_views.dart';
import 'verification_code_view.dart';

/// Inscription à la plateforme ET à l'événement (une place sur 300).
///
/// Parcours : formulaire -> code reçu par email -> place attribuée -> salle
/// d'attente. Une seule route : l'étape est portée par le controller, l'email
/// n'apparaît jamais dans l'URL.
class RegisterScreen extends ConsumerWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final RegistrationStep step = ref.watch(
      registrationControllerProvider.select((RegistrationState s) => s.step),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(context.s.registerTitle),
        actions: const <Widget>[SettingsButtons(), SizedBox(width: 8)],
        leading: step is FormStep
            ? BackButton(onPressed: () => context.go(RoutePaths.login))
            : null,
        automaticallyImplyLeading: false,
      ),
      body: ResponsiveCenter(
        maxWidth: 600,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          switchInCurve: Curves.easeOut,
          child: KeyedSubtree(
            key: ValueKey<Type>(step.runtimeType),
            child: switch (step) {
              FormStep() => const _FormStepView(),
              CodeStep() => VerificationCodeView(step: step),
              SeatsFullStep() => const SeatsFullView(),
              WaitlistedStep(:final position) => WaitlistedView(
                position: position,
              ),
              CompletedStep() => AppLoadingView(
                label: context.s.preparingTicket,
              ),
            },
          ),
        ),
      ),
    );
  }
}

/// Étape « formulaire » : compteur de places, puis formulaire, ou écran
/// « complet » / « fermé » selon l'état de l'événement.
class _FormStepView extends ConsumerStatefulWidget {
  const _FormStepView();

  @override
  ConsumerState<_FormStepView> createState() => _FormStepViewState();
}

class _FormStepViewState extends ConsumerState<_FormStepView> {
  /// Complet : l'utilisateur a choisi de s'inscrire pour la liste d'attente.
  bool _wantsWaitlist = false;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<EventStatus> status = ref.watch(
      eventStatusControllerProvider,
    );
    final EventStatus? event = status.value;

    if (event != null && !event.registrationOpen) {
      return const RegistrationClosedView();
    }

    final bool full = event != null && event.seatsRemaining <= 0;
    if (full && !_wantsWaitlist) {
      return RegistrationsFullView(
        onJoinWaitlist: () => setState(() => _wantsWaitlist = true),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SeatsRemainingBanner(event: event, isLoading: status.isLoading),
        const SizedBox(height: 16),
        RegistrationFormView(waitlistMode: full),
        const SizedBox(height: 8),
        const _AlreadyRegisteredLinks(),
      ],
    );
  }
}

class _AlreadyRegisteredLinks extends ConsumerWidget {
  const _AlreadyRegisteredLinks();

  Future<void> _askEmailForCode(BuildContext context, WidgetRef ref) async {
    final String? email = await showDialog<String>(
      context: context,
      builder: (BuildContext context) => const ExistingCodeDialog(),
    );
    if (email == null || email.isEmpty) return;
    ref.read(registrationControllerProvider.notifier).enterExistingCode(email);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      children: <Widget>[
        TextButton(
          onPressed: () => context.go(RoutePaths.login),
          child: Text(context.s.alreadyRegistered),
        ),
        TextButton(
          onPressed: () => _askEmailForCode(context, ref),
          child: Text(context.s.alreadyHaveCode),
        ),
      ],
    );
  }
}
