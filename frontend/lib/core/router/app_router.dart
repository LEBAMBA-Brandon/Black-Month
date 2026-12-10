import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/admin/presentation/admin_screen.dart';
import '../../features/auth/domain/auth_user.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/registration/register_screen.dart';
import '../../features/games/presentation/games_hub_screen.dart';
import '../../features/games/presentation/leaderboard_screen.dart';
import '../../features/games/presentation/play/game_play_screen.dart';
import '../../features/intro/presentation/intro_screen.dart';
import '../../features/legal/domain/legal_documents.dart';
import '../../features/legal/presentation/legal_document_screen.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/staff/presentation/staff_home_screen.dart';
import '../../features/waiting_room/domain/event_status.dart';
import '../../features/waiting_room/presentation/event_status_controller.dart';
import '../../features/waiting_room/presentation/waiting_room_screen.dart';
import '../preferences/app_preferences.dart';
import '../preferences/preferences_controller.dart';
import 'route_paths.dart';
import 'router_redirect.dart';
import 'system_screens.dart';

part 'app_router.g.dart';

/// Convertit l'état Riverpod de la session en [SessionStatus] pour le router.
SessionStatus sessionStatusOf(AsyncValue<AuthUser?> auth) => switch (auth) {
  AsyncData<AuthUser?>(:final AuthUser? value) =>
    value == null ? const SessionSignedOut() : SessionSignedIn(value.role),
  _ => const SessionUnknown(),
};

/// Router unique de l'appli.
///
/// Note pédagogique : avec GetX on aurait des `GetMiddleware` par route. Ici
/// une seule fonction `redirect` décide pour toutes les routes, et le router
/// se réévalue tout seul quand la session ou la phase de l'événement change
/// (`refreshListenable`).
@Riverpod(keepAlive: true)
GoRouter appRouter(Ref ref) {
  final ValueNotifier<int> refresh = ValueNotifier<int>(0);
  ref.listen(authControllerProvider, (_, _) => refresh.value++);
  ref.listen(currentEventPhaseProvider, (_, _) => refresh.value++);
  // Intro vue : le router se réévalue pour passer de /intro aux jeux.
  ref.listen(preferencesControllerProvider, (
    AppPreferences? previous,
    AppPreferences next,
  ) {
    if (previous?.introSeenFor != next.introSeenFor) refresh.value++;
  });

  final GoRouter router = GoRouter(
    initialLocation: RoutePaths.home,
    refreshListenable: refresh,
    debugLogDiagnostics: false,
    redirect: (BuildContext context, GoRouterState state) {
      final SessionStatus session = sessionStatusOf(
        ref.read(authControllerProvider),
      );
      final EventPhase? phase = ref.read(currentEventPhaseProvider);
      final EventStatus? event = ref.read(eventStatusControllerProvider).value;
      final String? seen = ref.read(preferencesControllerProvider).introSeenFor;
      return resolveRedirect(
        location: state.uri,
        session: session,
        phase: phase,
        introSeen: event == null || seen == introKeyFor(event),
      );
    },
    routes: <RouteBase>[
      GoRoute(
        path: RoutePaths.home,
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: RoutePaths.splash,
        builder: (BuildContext context, GoRouterState state) =>
            const SplashScreen(),
      ),
      GoRoute(
        path: RoutePaths.login,
        builder: (BuildContext context, GoRouterState state) =>
            const LoginScreen(),
      ),
      GoRoute(
        path: RoutePaths.register,
        builder: (BuildContext context, GoRouterState state) =>
            const RegisterScreen(),
      ),
      GoRoute(
        path: RoutePaths.terms,
        builder: (BuildContext context, GoRouterState state) =>
            const LegalDocumentScreen(document: LegalDocuments.terms),
      ),
      GoRoute(
        path: RoutePaths.privacy,
        builder: (BuildContext context, GoRouterState state) =>
            const LegalDocumentScreen(document: LegalDocuments.privacy),
      ),
      GoRoute(
        path: RoutePaths.waitingRoom,
        builder: (BuildContext context, GoRouterState state) =>
            const WaitingRoomScreen(),
      ),
      GoRoute(
        path: RoutePaths.games,
        builder: (BuildContext context, GoRouterState state) =>
            const GamesHubScreen(),
      ),
      GoRoute(
        path: RoutePaths.intro,
        builder: (BuildContext context, GoRouterState state) =>
            const IntroScreen(),
      ),
      GoRoute(
        path: '${RoutePaths.games}/:code',
        builder: (BuildContext context, GoRouterState state) =>
            GamePlayScreen(gameCode: state.pathParameters['code'] ?? 'quiz'),
      ),
      GoRoute(
        path: RoutePaths.leaderboard,
        builder: (BuildContext context, GoRouterState state) =>
            const LeaderboardScreen(),
      ),
      GoRoute(
        path: RoutePaths.profile,
        builder: (BuildContext context, GoRouterState state) =>
            const ProfileScreen(),
      ),
      GoRoute(
        path: RoutePaths.admin,
        builder: (BuildContext context, GoRouterState state) =>
            const AdminScreen(),
      ),
      GoRoute(
        path: RoutePaths.staff,
        builder: (BuildContext context, GoRouterState state) =>
            const StaffHomeScreen(),
      ),
      GoRoute(
        path: RoutePaths.forbidden,
        builder: (BuildContext context, GoRouterState state) =>
            const ForbiddenScreen(),
      ),
    ],
    errorBuilder: (BuildContext context, GoRouterState state) =>
        const NotFoundScreen(),
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
}
