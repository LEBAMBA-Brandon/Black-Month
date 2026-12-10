import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/validation/form_validators.dart';
import '../../../../core/widgets/form_error_message.dart';
import '../auth_strings.dart';
import '../registration_controller.dart';

/// Saisie du code à 6 chiffres envoyé par email (F-03) : valable 10 minutes,
/// 5 essais, renvoi possible après 60 secondes.
class VerificationCodeView extends ConsumerStatefulWidget {
  const VerificationCodeView({super.key, required this.step});

  final CodeStep step;

  @override
  ConsumerState<VerificationCodeView> createState() =>
      _VerificationCodeViewState();
}

class _VerificationCodeViewState extends ConsumerState<VerificationCodeView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    await ref
        .read(registrationControllerProvider.notifier)
        .verifyCode(_code.text);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AppStrings s = context.s;
    final RegistrationState state = ref.watch(registrationControllerProvider);
    final bool loading = state.isSubmitting;
    final AppFailure? failure = state.failure;
    final String? codeError = failure is ValidationFailure
        ? failure.fieldError('code') ?? s.failure(failure)
        : null;
    final String? globalError = switch (failure) {
      null || ValidationFailure() => null,
      OtpExpiredFailure() => s.codeExpired,
      NotFoundFailure() => s.noPendingRegistration,
      _ => s.failure(failure),
    };

    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Icon(
                Icons.mark_email_unread_outlined,
                size: 48,
                color: theme.colorScheme.tertiary,
              ),
              const SizedBox(height: 12),
              Text(
                s.checkEmailTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                s.checkEmailMessage(widget.step.email),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
              if (widget.step.info != null) ...<Widget>[
                const SizedBox(height: 16),
                FormInfoMessage(message: widget.step.info!),
              ],
              const SizedBox(height: 20),
              TextFormField(
                controller: _code,
                enabled: !loading,
                autofocus: true,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                autofillHints: const <String>[AutofillHints.oneTimeCode],
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
                style: theme.textTheme.headlineMedium?.copyWith(
                  letterSpacing: 12,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
                decoration: InputDecoration(
                  hintText: '••••••',
                  errorText: codeError,
                  errorMaxLines: 2,
                ),
                validator: (String? v) =>
                    FormValidators.verificationCode(v, s: s),
                // 6 chiffres saisis (ou collés) : envoi automatique.
                onChanged: (String value) {
                  if (value.length == 6 && !loading) unawaited(_submit());
                },
                onFieldSubmitted: (_) => _submit(),
              ),
              if (globalError != null) ...<Widget>[
                const SizedBox(height: 16),
                FormErrorMessage(message: globalError),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: loading ? null : _submit,
                child: loading
                    ? const SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      )
                    : Text(s.confirmRegistration),
              ),
              const SizedBox(height: 12),
              _ResendButton(
                availableAt: widget.step.resendAvailableAt,
                enabled: !loading,
              ),
              TextButton(
                onPressed: loading
                    ? null
                    : ref.read(registrationControllerProvider.notifier).restart,
                child: Text(s.changeEmail),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// « Renvoyer le code », avec le compte à rebours des 60 secondes.
class _ResendButton extends ConsumerStatefulWidget {
  const _ResendButton({required this.availableAt, required this.enabled});

  final DateTime availableAt;
  final bool enabled;

  @override
  ConsumerState<_ResendButton> createState() => _ResendButtonState();
}

class _ResendButtonState extends ConsumerState<_ResendButton> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {});
      if (_remaining() == Duration.zero) _ticker?.cancel();
    });
  }

  @override
  void didUpdateWidget(_ResendButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.availableAt != widget.availableAt) {
      _ticker?.cancel();
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {});
        if (_remaining() == Duration.zero) _ticker?.cancel();
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Duration _remaining() {
    final Duration d = widget.availableAt.difference(
      ref.read(registrationClockProvider)(),
    );
    return d.isNegative ? Duration.zero : d;
  }

  @override
  Widget build(BuildContext context) {
    final int seconds = _remaining().inSeconds;
    final bool canResend = seconds == 0 && widget.enabled;
    return OutlinedButton.icon(
      onPressed: canResend
          ? ref.read(registrationControllerProvider.notifier).resendCode
          : null,
      icon: const Icon(Icons.refresh_rounded),
      label: Text(context.s.resendCode(seconds)),
    );
  }
}
