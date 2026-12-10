import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/layout/breakpoints.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/validation/form_validators.dart';
import '../../../../core/widgets/form_error_message.dart';
import '../../domain/registration.dart';
import '../auth_strings.dart';
import '../registration_controller.dart';
import '../turnstile/turnstile_field.dart';

/// Formulaire d'inscription (F-01, F-02, F-08).
///
/// Les mêmes règles sont revérifiées par le serveur : les erreurs 422 qu'il
/// renvoie s'affichent sous le champ concerné.
class RegistrationFormView extends ConsumerStatefulWidget {
  const RegistrationFormView({super.key, this.waitlistMode = false});

  /// Complet : le formulaire sert à rejoindre la liste d'attente.
  final bool waitlistMode;

  @override
  ConsumerState<RegistrationFormView> createState() =>
      _RegistrationFormViewState();
}

class _RegistrationFormViewState extends ConsumerState<RegistrationFormView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _firstName = TextEditingController();
  final TextEditingController _lastName = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _organization = TextEditingController();

  AgeGroup? _ageGroup;
  bool _acceptTerms = false;
  bool _parentalConsent = false;
  bool _obscurePassword = true;
  String? _turnstileToken;
  bool _showTurnstileHint = false;

  @override
  void dispose() {
    for (final TextEditingController c in <TextEditingController>[
      _firstName,
      _lastName,
      _email,
      _password,
      _phone,
      _organization,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    final bool valid = _formKey.currentState?.validate() ?? false;
    final String? token = _turnstileToken;
    setState(() => _showTurnstileHint = token == null);
    if (!valid || token == null || _ageGroup == null) return;

    TextInput.finishAutofillContext();
    await ref
        .read(registrationControllerProvider.notifier)
        .submitForm(
          RegistrationForm(
            firstName: _firstName.text,
            lastName: _lastName.text,
            email: _email.text,
            password: _password.text,
            phone: _phone.text,
            organization: _organization.text,
            ageGroup: _ageGroup!,
            acceptTerms: _acceptTerms,
            parentalConsent: _parentalConsent,
            turnstileToken: token,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final RegistrationState state = ref.watch(registrationControllerProvider);
    final bool loading = state.isSubmitting;
    final AppFailure? failure = state.failure;
    final ValidationFailure? validation = failure is ValidationFailure
        ? failure
        : null;
    String? serverError(String field) => validation?.fieldError(field);

    // Erreur globale : tout sauf une 422 qui a des erreurs par champ.
    final String? globalError = switch (failure) {
      null => null,
      ValidationFailure(fields: final Map<String, String> f)
          when f.isNotEmpty =>
        null,
      BadRequestFailure() => s.turnstileFailedRetry,
      _ => s.failure(failure),
    };

    final bool wide = WindowSize.of(context) != WindowSize.compact;
    final Widget firstNameField = TextFormField(
      controller: _firstName,
      enabled: !loading,
      textCapitalization: TextCapitalization.words,
      autofillHints: const <String>[AutofillHints.givenName],
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: s.firstNameLabel,
        errorText: serverError('first_name'),
      ),
      validator: (String? v) =>
          FormValidators.personName(v, label: s.firstNameSubject, s: s),
    );
    final Widget lastNameField = TextFormField(
      controller: _lastName,
      enabled: !loading,
      textCapitalization: TextCapitalization.words,
      autofillHints: const <String>[AutofillHints.familyName],
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        labelText: s.lastNameLabel,
        errorText: serverError('last_name'),
      ),
      validator: (String? v) =>
          FormValidators.personName(v, label: s.lastNameSubject, s: s),
    );

    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  widget.waitlistMode ? s.joinWaitlist : s.createAccount,
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  s.optionalFieldsHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(child: firstNameField),
                      const SizedBox(width: 12),
                      Expanded(child: lastNameField),
                    ],
                  )
                else ...<Widget>[
                  firstNameField,
                  const SizedBox(height: 16),
                  lastNameField,
                ],
                const SizedBox(height: 16),
                TextFormField(
                  controller: _email,
                  enabled: !loading,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const <String>[AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: s.emailLabel,
                    helperText: s.emailHelper,
                    prefixIcon: const Icon(Icons.alternate_email_rounded),
                    errorText: serverError('email'),
                  ),
                  validator: (String? v) => FormValidators.email(v, s: s),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _password,
                  enabled: !loading,
                  obscureText: _obscurePassword,
                  autofillHints: const <String>[AutofillHints.newPassword],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: s.passwordLabel,
                    helperText: s.passwordHelper(
                      FormValidators.participantPasswordMinLength,
                    ),
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    errorText: serverError('password'),
                    suffixIcon: IconButton(
                      tooltip: _obscurePassword
                          ? s.showPassword
                          : s.hidePassword,
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                      ),
                    ),
                  ),
                  validator: (String? v) => FormValidators.newPassword(v, s: s),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _phone,
                  enabled: !loading,
                  keyboardType: TextInputType.phone,
                  autofillHints: const <String>[AutofillHints.telephoneNumber],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    labelText: s.phoneLabel,
                    prefixIcon: const Icon(Icons.phone_outlined),
                    errorText: serverError('phone'),
                  ),
                  validator: (String? v) =>
                      FormValidators.optionalPhone(v, s: s),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _organization,
                  enabled: !loading,
                  textCapitalization: TextCapitalization.sentences,
                  autofillHints: const <String>[AutofillHints.organizationName],
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: s.organizationLabel,
                    prefixIcon: const Icon(Icons.school_outlined),
                    errorText: serverError('organization'),
                  ),
                  validator: (String? v) =>
                      FormValidators.optionalText(v, s: s),
                ),
                const SizedBox(height: 20),
                _AgeGroupField(
                  value: _ageGroup,
                  enabled: !loading,
                  serverError: serverError('age_group'),
                  onChanged: (AgeGroup value) => setState(() {
                    _ageGroup = value;
                    if (value == AgeGroup.adult) _parentalConsent = false;
                  }),
                ),
                if (_ageGroup == AgeGroup.under18)
                  _ConsentCheckbox(
                    value: _parentalConsent,
                    enabled: !loading,
                    serverError: serverError('parental_consent'),
                    label: s.parentalConsentLabel,
                    missingMessage: s.parentalConsentMissing,
                    onChanged: (bool v) => setState(() => _parentalConsent = v),
                  ),
                _ConsentCheckbox(
                  value: _acceptTerms,
                  enabled: !loading,
                  serverError: serverError('accept_terms'),
                  label: s.acceptTermsLabel,
                  missingMessage: s.acceptTermsMissing,
                  onChanged: (bool v) => setState(() => _acceptTerms = v),
                ),
                const _LegalLinks(),
                const SizedBox(height: 12),
                TurnstileField(
                  resetCount: state.turnstileResetCount,
                  onTokenChanged: (String? token) => setState(() {
                    _turnstileToken = token;
                    if (token != null) _showTurnstileHint = false;
                  }),
                ),
                if (_showTurnstileHint)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      s.turnstileHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                if (globalError != null) ...<Widget>[
                  const SizedBox(height: 16),
                  FormErrorMessage(message: globalError),
                ],
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: loading ? null : _submit,
                  child: loading
                      ? const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5),
                        )
                      : Text(
                          widget.waitlistMode
                              ? s.submitWaitlist
                              : s.submitRegistration,
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Choix obligatoire de la tranche d'âge, validé avec le formulaire.
class _AgeGroupField extends StatelessWidget {
  const _AgeGroupField({
    required this.value,
    required this.enabled,
    required this.onChanged,
    this.serverError,
  });

  final AgeGroup? value;
  final bool enabled;
  final ValueChanged<AgeGroup> onChanged;
  final String? serverError;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    return FormField<AgeGroup>(
      initialValue: value,
      validator: (_) => value == null ? s.ageGroupMissing : null,
      builder: (FormFieldState<AgeGroup> field) {
        final String? error = field.errorText ?? serverError;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(s.ageGroupLabel, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<AgeGroup>(
              emptySelectionAllowed: true,
              showSelectedIcon: false,
              segments: <ButtonSegment<AgeGroup>>[
                for (final AgeGroup group in AgeGroup.values)
                  ButtonSegment<AgeGroup>(
                    value: group,
                    label: Text(s.ageGroup(group)),
                    enabled: enabled,
                  ),
              ],
              selected: <AgeGroup>{?value},
              onSelectionChanged: (Set<AgeGroup> selection) {
                if (selection.isEmpty) return;
                onChanged(selection.first);
                field.didChange(selection.first);
              },
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 6, left: 12),
                child: Text(
                  error,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Case à cocher obligatoire, jamais pré-cochée (section 12.3).
class _ConsentCheckbox extends StatelessWidget {
  const _ConsentCheckbox({
    required this.value,
    required this.enabled,
    required this.label,
    required this.missingMessage,
    required this.onChanged,
    this.serverError,
  });

  final bool value;
  final bool enabled;
  final String label;
  final String missingMessage;
  final ValueChanged<bool> onChanged;
  final String? serverError;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return FormField<bool>(
      initialValue: value,
      validator: (_) => value ? null : missingMessage,
      builder: (FormFieldState<bool> field) {
        final String? error = field.errorText ?? serverError;
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: CheckboxListTile(
            value: value,
            enabled: enabled,
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: Text(label, style: theme.textTheme.bodyMedium),
            subtitle: error == null
                ? null
                : Text(
                    error,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
            onChanged: (bool? checked) {
              final bool v = checked ?? false;
              onChanged(v);
              field.didChange(v);
            },
          ),
        );
      },
    );
  }
}

/// Liens vers les textes juridiques. `push` (et non `go`) : on revient au
/// formulaire sans perdre la saisie.
class _LegalLinks extends StatelessWidget {
  const _LegalLinks();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 4,
      children: <Widget>[
        TextButton.icon(
          onPressed: () => context.push(RoutePaths.terms),
          icon: const Icon(Icons.description_outlined, size: 18),
          label: Text(context.s.termsLink),
        ),
        TextButton.icon(
          onPressed: () => context.push(RoutePaths.privacy),
          icon: const Icon(Icons.privacy_tip_outlined, size: 18),
          label: Text(context.s.privacyLink),
        ),
      ],
    );
  }
}
