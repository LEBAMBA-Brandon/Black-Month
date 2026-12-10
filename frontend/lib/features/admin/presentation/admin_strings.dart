import '../../../core/l10n/app_strings.dart';
import '../../waiting_room/domain/event_status.dart';
import '../domain/admin_models.dart';

/// Textes du back-office (anglais / français).
extension AdminStrings on AppStrings {
  String get adminTitle => t('Admin dashboard', 'Tableau de bord');
  String get eventControl => t('Event control', 'Pilotage de l\'événement');
  String phaseLabel(EventPhase phase) => switch (phase) {
    EventPhase.waiting => t('Waiting', 'En attente'),
    EventPhase.open => t('Games open', 'Jeux ouverts'),
    EventPhase.closed => t('Closed', 'Terminé'),
  };
  String get manualOverride => t('Forced by admin', 'Forcé par l\'admin');
  String get scheduleMode => t('Automatic schedule', 'Calendrier automatique');
  String opensIn(String d) => t('Opens in $d', 'Ouverture dans $d');
  String closesIn(String d) => t('Closes in $d', 'Clôture dans $d');
  String opensAtLabel(String when) => t('Opening: $when', 'Ouverture : $when');
  String closesAtLabel(String when) => t('Closing: $when', 'Clôture : $when');
  String get demoTitle => t('Presentation demo', 'Démo de présentation');
  String get demoHelp => t(
    'Starts a 10-minute countdown for every participant, then the intro and the games.',
    'Lance un compte à rebours de 10 minutes pour tous les participants, puis l\'intro et les jeux.',
  );
  String get demoButton => t('Start in 10 min', 'Démarrer dans 10 min');
  String get demoConfirm => t(
    'The event will open in 10 minutes for everyone. Continue?',
    'L\'événement ouvrira dans 10 minutes pour tout le monde. Continuer ?',
  );
  String get demoStarted => t(
    'Countdown started: opening in 10 minutes.',
    'Compte à rebours lancé : ouverture dans 10 minutes.',
  );
  String get openNow => t('Open now', 'Ouvrir maintenant');
  String get closeNow => t('Close games', 'Fermer les jeux');
  String get backToSchedule => t('Back to schedule', 'Revenir au calendrier');
  String get openNowConfirm => t(
    'Open the games for everyone right now?',
    'Ouvrir les jeux pour tout le monde maintenant ?',
  );
  String get closeNowConfirm => t(
    'Close the games for everyone? Players will see the end screen.',
    'Fermer les jeux pour tout le monde ? Les joueurs verront l\'écran de fin.',
  );
  String get done => t('Done.', 'C\'est fait.');
  String get registrationSwitch =>
      t('Registration open', 'Inscriptions ouvertes');
  String seatsTaken(int taken, int capacity) => t(
    '$taken / $capacity seats taken',
    '$taken / $capacity places attribuées',
  );

  String get kpiVerified => t('Registered', 'Inscrits');
  String get kpiPending => t('Pending email', 'Email à vérifier');
  String get kpiWaitlisted => t('Waiting list', 'Liste d\'attente');
  String get kpiSessions => t('Games played', 'Parties jouées');
  String get kpiPlayers => t('Active players', 'Joueurs actifs');
  String get kpiAverage => t('Average score', 'Score moyen');
  String get kpiAccuracy => t('Accuracy', 'Bonnes réponses');
  String get kpiPlayTime => t('Total play time', 'Temps de jeu total');

  String get registrationsChart =>
      t('Registrations, last 7 days', 'Inscriptions des 7 derniers jours');
  String get gamesSection => t('Games', 'Jeux');
  String gamePlays(int n) => t('$n games', '$n parties');
  String get best => t('Best', 'Record');
  String get average => t('Average', 'Moyenne');
  String get hardestQuestions =>
      t('Hardest questions', 'Questions les plus difficiles');
  String successRate(int p, int n) =>
      t('$p% success · $n answers', '$p % de réussite · $n réponses');
  String get noAnswersYet => t('No answers yet.', 'Pas encore de réponses.');

  String get participantsTitle => t('Participants', 'Participants');
  String get searchHint => t(
    'Search by name, exact email or ticket (BM-0042)',
    'Rechercher : nom, email exact ou billet (BM-0042)',
  );
  String get allStatuses => t('All', 'Tous');
  String participantStatus(ParticipantStatus status) => switch (status) {
    ParticipantStatus.verified => t('Registered', 'Inscrit'),
    ParticipantStatus.pending => t('Pending', 'En attente'),
    ParticipantStatus.waitlisted => t('Waiting list', 'Liste d\'attente'),
    ParticipantStatus.disabled => t('Disabled', 'Désactivé'),
  };
  String get colName => t('Name', 'Nom');
  String get colEmail => t('Email', 'Email');
  String get colStatus => t('Status', 'Statut');
  String get colTicket => t('Ticket', 'Billet');
  String get colGames => t('Games', 'Parties');
  String get colBest => t('Best', 'Record');
  String get colPlayTime => t('Play time', 'Temps');
  String get noParticipants =>
      t('No participant matches.', 'Aucun participant ne correspond.');
  String pageOf(int page, int last, int total) => t(
    'Page $page of $last · $total participants',
    'Page $page sur $last · $total participants',
  );
  String get previousPage => t('Previous page', 'Page précédente');
  String get nextPage => t('Next page', 'Page suivante');
  String get refresh => t('Refresh', 'Actualiser');
}
