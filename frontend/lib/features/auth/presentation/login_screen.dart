import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_failure.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/layout/breakpoints.dart';
import '../../../core/router/route_paths.dart';
import '../../../core/validation/form_validators.dart';
import '../../../core/widgets/form_error_message.dart';
import '../../../core/widgets/settings_buttons.dart';
import '../../../core/widgets/state_views.dart';
import 'auth_strings.dart';
import 'login_controller.dart';

/// Connexion des participants et du staff. La redirection après succès est
/// faite par le router (garde par état), pas par l'écran.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      appBar: _SettingsBar(),
      body: ResponsiveCenter(
        maxWidth: 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            BrandTitle(),
            SizedBox(height: 32),
            _LoginCard(),
            SizedBox(height: 16),
            _RegisterLink(),
          ],
        ),
      ),
    );
  }
}

/// Barre discrète avec les boutons de langue et de thème.
class _SettingsBar extends StatelessWidget implements PreferredSizeWidget {
  const _SettingsBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.transparent,
      actions: const <Widget>[SettingsButtons(), SizedBox(width: 8)],
    );
  }
}

/// Lien vers l'inscription, l'entrée principale des participants.
class _RegisterLink extends StatelessWidget {
  const _RegisterLink();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        Text(context.s.notRegisteredYet, style: theme.textTheme.bodyMedium),
        TextButton(
          onPressed: () => context.go(RoutePaths.register),
          child: Text(context.s.createAccount),
        ),
      ],
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard();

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
            Text(context.s.signInTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 20),
            const _LoginForm(),
          ],
        ),
      ),
    );
  }
}

class _LoginForm extends ConsumerStatefulWidget {
  const _LoginForm();

  @override
  ConsumerState<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends ConsumerState<_LoginForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _password = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    TextInput.finishAutofillContext();
    await ref
        .read(loginControllerProvider.notifier)
        .submit(email: _email.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final AppStrings s = context.s;
    final AsyncValue<void> state = ref.watch(loginControllerProvider);
    final bool loading = state.isLoading;
    final Object? error = state.error;
    final ValidationFailure? validation = error is ValidationFailure
        ? error
        : null;
    // Les erreurs de champ viennent de l'API (422) quand elle en renvoie.
    final AppFailure? globalError = switch (error) {
      ValidationFailure(fields: final Map<String, String> f)
          when f.isNotEmpty =>
        null,
      AppFailure() => error,
      null => null,
      _ => const UnknownFailure(),
    };

    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            TextFormField(
              controller: _email,
              enabled: !loading,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const <String>[AutofillHints.email],
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: s.emailLabel,
                prefixIcon: const Icon(Icons.alternate_email_rounded),
                errorText: validation?.fieldError('email'),
              ),
              validator: (String? v) => FormValidators.email(v, s: s),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              enabled: !loading,
              obscureText: _obscure,
              autofillHints: const <String>[AutofillHints.password],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: s.passwordLabel,
                prefixIcon: const Icon(Icons.lock_outline_rounded),
                errorText: validation?.fieldError('password'),
                suffixIcon: IconButton(
                  tooltip: _obscure ? s.showPassword : s.hidePassword,
                  onPressed: () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
              validator: (String? v) =>
                  FormValidators.requiredPassword(v, s: s),
            ),
            if (globalError != null) ...<Widget>[
              const SizedBox(height: 16),
              // Un 401 au login = mauvais identifiants, avec un message neutre
              // qui ne révèle pas si le compte existe (F-09).
              FormErrorMessage(
                message: globalError is UnauthenticatedFailure
                    ? s.wrongCredentials
                    : s.failure(globalError),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              onPressed: loading ? null : _submit,
              child: loading
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : Text(s.signIn),
            ),
          ],
        ),
      ),
    );
  }
}
