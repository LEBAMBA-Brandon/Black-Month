import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/router/app_router.dart';
import 'core/sync/sync_controller.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_status_banners.dart';

class BlackMonthApp extends ConsumerWidget {
  const BlackMonthApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final GoRouter router = ref.watch(appRouterProvider);
    // Démarre la synchro hors ligne dès le lancement (provider keepAlive).
    ref.watch(syncControllerProvider.select((SyncState s) => s.pendingCount));

    return MaterialApp.router(
      title: 'Black Month Science',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: router,
      locale: const Locale('fr'),
      supportedLocales: const <Locale>[Locale('fr'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      // Bandeaux globaux (hors ligne, synchro, mise à jour) au-dessus de
      // toutes les pages.
      builder: (BuildContext context, Widget? child) => Column(
        children: <Widget>[
          const AppStatusBanners(),
          Expanded(child: child ?? const SizedBox.shrink()),
        ],
      ),
    );
  }
}
