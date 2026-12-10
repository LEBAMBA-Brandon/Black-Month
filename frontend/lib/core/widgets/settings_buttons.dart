import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_strings.dart';
import '../preferences/preferences_controller.dart';

/// Bouton « FR » / « EN » : bascule la langue de toute l'appli.
class LanguageToggleButton extends ConsumerWidget {
  const LanguageToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppStrings s = context.s;
    final ThemeData theme = Theme.of(context);
    return Tooltip(
      message: s.switchLanguage,
      child: TextButton(
        onPressed: () =>
            ref.read(preferencesControllerProvider.notifier).toggleLanguage(),
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: const StadiumBorder(),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (Widget child, Animation<double> animation) =>
              ScaleTransition(scale: animation, child: child),
          child: Row(
            key: ValueKey<String>(s.language.name),
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.translate_rounded, size: 18),
              const SizedBox(width: 6),
              Text(
                // On affiche la langue vers laquelle on bascule.
                s.language.other.shortCode,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bouton soleil / lune : bascule entre thème clair et sombre.
class ThemeToggleButton extends ConsumerWidget {
  const ThemeToggleButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppStrings s = context.s;
    final Brightness brightness = Theme.of(context).brightness;
    final bool dark = brightness == Brightness.dark;
    return IconButton(
      tooltip: dark ? s.themeLight : s.themeDark,
      onPressed: () => ref
          .read(preferencesControllerProvider.notifier)
          .toggleTheme(currentlyDark: dark),
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 400),
        transitionBuilder: (Widget child, Animation<double> animation) =>
            RotationTransition(
              turns: Tween<double>(begin: 0.5, end: 1).animate(animation),
              child: FadeTransition(opacity: animation, child: child),
            ),
        child: Icon(
          dark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          key: ValueKey<bool>(dark),
        ),
      ),
    );
  }
}

/// Les deux boutons côte à côte, pour les barres d'en-tête.
class SettingsButtons extends StatelessWidget {
  const SettingsButtons({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[LanguageToggleButton(), ThemeToggleButton()],
    );
  }
}
