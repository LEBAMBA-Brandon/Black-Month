import 'package:black_month/core/router/route_paths.dart';
import 'package:black_month/core/router/router_redirect.dart';
import 'package:black_month/features/auth/domain/auth_user.dart';
import 'package:black_month/features/waiting_room/domain/event_status.dart';
import 'package:test/test.dart';

String? redirect(
  String location, {
  required SessionStatus session,
  EventPhase? phase,
  bool introSeen = true,
}) => resolveRedirect(
  location: Uri.parse(location),
  session: session,
  phase: phase,
  introSeen: introSeen,
);

void main() {
  const SessionStatus participant = SessionSignedIn(UserRole.participant);
  const SessionStatus scanner = SessionSignedIn(UserRole.scanner);

  group('session inconnue', () {
    test('affiche le splash en mémorisant la page demandée', () {
      expect(
        redirect('/jeux', session: const SessionUnknown()),
        '/splash?from=%2Fjeux',
      );
      expect(redirect('/splash', session: const SessionUnknown()), isNull);
    });
  });

  group('non connecté', () {
    test('toute page privée mène à la connexion', () {
      expect(
        redirect('/attente', session: const SessionSignedOut()),
        '/login?from=%2Fattente',
      );
      expect(redirect('/login', session: const SessionSignedOut()), isNull);
    });
  });

  group('pages publiques', () {
    test("un visiteur peut ouvrir l'inscription et les textes juridiques", () {
      expect(
        redirect('/inscription', session: const SessionSignedOut()),
        isNull,
      );
      expect(
        redirect('/legal/conditions', session: const SessionSignedOut()),
        isNull,
      );
      expect(
        redirect('/legal/confidentialite', session: const SessionUnknown()),
        isNull,
      );
    });

    test('lien direct vers /inscription : y revient après le splash', () {
      expect(
        redirect('/inscription', session: const SessionUnknown()),
        '/splash?from=%2Finscription',
      );
      expect(
        redirect(
          '/splash?from=%2Finscription',
          session: const SessionSignedOut(),
        ),
        '/inscription',
      );
    });

    test("inscription terminée : direction la salle d'attente", () {
      expect(
        redirect(
          '/inscription',
          session: participant,
          phase: EventPhase.waiting,
        ),
        RoutePaths.waitingRoom,
      );
    });
  });

  group('participant', () {
    test('va en salle d\'attente tant que les jeux sont fermés', () {
      expect(
        redirect('/login', session: participant, phase: EventPhase.waiting),
        RoutePaths.waitingRoom,
      );
      expect(
        redirect('/jeux', session: participant, phase: EventPhase.waiting),
        RoutePaths.waitingRoom,
      );
    });

    test('bascule vers les jeux à l\'ouverture', () {
      expect(
        redirect('/attente', session: participant, phase: EventPhase.open),
        RoutePaths.games,
      );
      expect(
        redirect('/jeux', session: participant, phase: EventPhase.open),
        isNull,
      );
    });

    test('phase inconnue = salle d\'attente (le serveur décide)', () {
      expect(redirect('/', session: participant), RoutePaths.waitingRoom);
    });

    test('n\'accède jamais à l\'espace staff', () {
      expect(
        redirect('/staff', session: participant, phase: EventPhase.open),
        RoutePaths.forbidden,
      );
    });

    test(
      'revient à la page demandée avant la connexion si elle est permise',
      () {
        expect(
          redirect(
            '/login?from=%2Fjeux',
            session: participant,
            phase: EventPhase.open,
          ),
          '/jeux',
        );
        expect(
          redirect(
            '/login?from=%2Fjeux',
            session: participant,
            phase: EventPhase.waiting,
          ),
          RoutePaths.waitingRoom,
        );
      },
    );

    test('refuse une redirection vers un site externe', () {
      expect(
        redirect(
          '/login?from=https%3A%2F%2Fevil.example',
          session: participant,
          phase: EventPhase.waiting,
        ),
        RoutePaths.waitingRoom,
      );
      expect(
        redirect(
          '/login?from=%2F%2Fevil.example',
          session: participant,
          phase: EventPhase.waiting,
        ),
        RoutePaths.waitingRoom,
      );
    });
  });

  group('staff', () {
    test('arrive sur l\'espace staff et ne joue pas', () {
      expect(redirect('/login', session: scanner), RoutePaths.staff);
      expect(
        redirect('/jeux', session: scanner, phase: EventPhase.open),
        RoutePaths.staff,
      );
      expect(redirect('/staff', session: scanner), isNull);
    });
  });

  group('intro et administration', () {
    const SessionStatus editor = SessionSignedIn(UserRole.editor);
    const SessionStatus admin = SessionSignedIn(UserRole.superAdmin);

    test("à l'ouverture, l'intro passe avant les jeux, une seule fois", () {
      expect(
        redirect(
          '/attente',
          session: participant,
          phase: EventPhase.open,
          introSeen: false,
        ),
        RoutePaths.intro,
      );
      expect(
        redirect(
          '/jeux/quiz',
          session: participant,
          phase: EventPhase.open,
          introSeen: false,
        ),
        RoutePaths.intro,
      );
      expect(
        redirect(
          '/intro',
          session: participant,
          phase: EventPhase.open,
          introSeen: false,
        ),
        isNull,
      );
      expect(
        redirect('/jeux/quiz', session: participant, phase: EventPhase.open),
        isNull,
      );
    });

    test("pas d'intro ni de partie avant l'ouverture", () {
      expect(
        redirect('/intro', session: participant, phase: EventPhase.waiting),
        RoutePaths.waitingRoom,
      );
      expect(
        redirect('/jeux/qcm', session: participant, phase: EventPhase.waiting),
        RoutePaths.waitingRoom,
      );
    });

    test('profil et classement restent accessibles au joueur', () {
      expect(
        redirect('/profil', session: participant, phase: EventPhase.waiting),
        isNull,
      );
      expect(
        redirect(
          '/classement',
          session: participant,
          phase: EventPhase.waiting,
        ),
        isNull,
      );
    });

    test("l'administration est réservée aux éditeurs et super-admins", () {
      expect(redirect('/login', session: admin), RoutePaths.admin);
      expect(redirect('/admin', session: editor), isNull);
      expect(redirect('/admin', session: scanner), RoutePaths.forbidden);
      expect(redirect('/admin', session: participant), RoutePaths.forbidden);
      expect(redirect('/profil', session: admin), RoutePaths.admin);
    });
  });
}
