import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sembast/sembast.dart';

import 'app.dart';
import 'core/l10n/app_strings.dart';
import 'core/preferences/app_preferences.dart';
import 'core/preferences/preferences_controller.dart';
import 'core/preferences/preferences_store.dart';
import 'core/storage/local_database.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // URLs propres : /attente au lieu de /#/attente. Nginx renvoie index.html
  // pour toute route inconnue (try_files).
  usePathUrlStrategy();

  _installErrorHandlers();
  await initializeDateFormatting('en');
  await initializeDateFormatting('fr');

  final Database database = await openLocalDatabase();
  // Langue et thème lus AVANT le premier affichage : pas de flash.
  final AppPreferences preferences = await loadInitialPreferences(database);

  runApp(
    ProviderScope(
      overrides: [
        localDatabaseProvider.overrideWithValue(database),
        initialPreferencesProvider.overrideWithValue(preferences),
      ],
      child: const BlackMonthApp(),
    ),
  );
}

/// Aucune erreur ne doit faire planter l'appli devant l'utilisateur :
/// on journalise, et un widget en erreur affiche un message clair.
void _installErrorHandlers() {
  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (Object error, StackTrace stack) {
    debugPrint('Unhandled error: $error');
    return true;
  };
  if (kReleaseMode) {
    ErrorWidget.builder = (FlutterErrorDetails details) =>
        const _BrokenWidget();
  }
}

class _BrokenWidget extends StatelessWidget {
  const _BrokenWidget();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          context.s.brokenWidget,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.error,
          ),
        ),
      ),
    );
  }
}
