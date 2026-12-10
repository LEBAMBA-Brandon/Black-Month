import 'package:material_ui/material_ui.dart';

import 'app_language.dart';
import 'strings.dart';

export 'strings.dart';

/// Pont entre les textes (pur Dart, testables sans Flutter : voir
/// `strings.dart`) et l'arbre de widgets.
///
/// Raccourci : `context.s.retry`. La langue suit la `locale` de
/// `MaterialApp`, donc chaque écran se reconstruit quand elle change. Hors de
/// `MaterialApp` (écran d'erreur extrême) : anglais.
extension AppStringsContext on BuildContext {
  AppStrings get s => AppStrings(
    AppLanguage.fromCode(Localizations.maybeLocaleOf(this)?.languageCode),
  );
}
