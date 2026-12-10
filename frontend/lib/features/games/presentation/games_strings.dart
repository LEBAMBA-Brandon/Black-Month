import '../../../core/l10n/app_strings.dart';
import '../domain/game_models.dart';

/// Textes des écrans joueur : salle d'attente, intro, jeux, classement,
/// profil (anglais / français).
extension GamesStrings on AppStrings {
  // --- Salle d'attente -----------------------------------------------------
  String get waitingRoomTitle => t('Waiting room', 'Salle d\'attente');
  String get fetchingOfficialTime =>
      t('Getting the official time…', 'Récupération de l\'heure officielle…');
  String hello(String name) => t('Hello $name!', 'Bonjour $name !');
  String get gamesOpenIn => t('The games open in', 'Les jeux ouvrent dans');
  String get gamesOver => t(
    'The games are over. Thank you for taking part!',
    'Les jeux sont terminés. Merci d\'avoir participé !',
  );
  String get openingNow => t('Opening…', 'Ouverture en cours…');
  String get unitDays => t('days', 'jours');
  String get unitHours => t('hours', 'heures');
  String get unitMinutes => t('minutes', 'minutes');
  String get unitSeconds => t('seconds', 'secondes');
  String countdownSemantics(int d, int h, int m, int s) => t(
    '$d days, $h hours, $m minutes and $s seconds',
    '$d jours, $h heures, $m minutes et $s secondes',
  );
  String openingAt(String when) => t(
    'Opening: $when (Libreville time)',
    'Ouverture : $when (heure de Libreville)',
  );
  String staleStatus(String time) => t(
    'Offline: last updated at $time. The actual opening will be confirmed by the server.',
    'Hors ligne : dernière mise à jour à $time. L\'ouverture réelle sera confirmée par le serveur.',
  );
  String get waitingTipsTitle => t('While you wait', 'En attendant');
  List<String> get waitingTips => isFrench
      ? <String>[
          'Il y a 2 milliards d\'années, des réacteurs nucléaires naturels ont fonctionné à Oklo, au Gabon.',
          'Deux jeux vous attendent : un Vrai ou Faux éclair et un Défi Science à 4 choix.',
          'Plus vous répondez vite, plus vous marquez. Les séries de bonnes réponses donnent des bonus.',
          'Vous pouvez rejouer autant que vous voulez : seul votre meilleur score compte au classement.',
        ]
      : <String>[
          'Two billion years ago, natural nuclear reactors ran at Oklo, in Gabon.',
          'Two games are waiting for you: Lightning True or False and a 4-choice Science Challenge.',
          'The faster you answer, the more you score. Answer streaks earn bonuses.',
          'Play as often as you like: only your best score counts on the leaderboard.',
        ];

  // --- Intro --------------------------------------------------------------
  String get introPresents => t('Black Month presents', 'Black Month présente');
  String get introTitle => t('Science of Africa', 'Science d\'Afrique');
  String get introSubtitle => t(
    'From Oklo to the Moon: the minds that changed the world.',
    'D\'Oklo à la Lune : les esprits qui ont changé le monde.',
  );
  String get introGo => t('The games are open!', 'Les jeux sont ouverts !');
  String get introStart => t('Let\'s play', 'C\'est parti');
  String get skip => t('Skip', 'Passer');

  // --- Navigation joueur ------------------------------------------------
  String get navGames => t('Games', 'Jeux');
  String get navLeaderboard => t('Leaderboard', 'Classement');
  String get navProfile => t('Profile', 'Profil');

  // --- Hub des jeux ------------------------------------------------------
  String get chooseGame => t('Choose your challenge', 'Choisissez votre défi');
  String get chooseGameSubtitle => t(
    'Two games, one leaderboard. Your best score in each game counts.',
    'Deux jeux, un classement. Votre meilleur score dans chaque jeu compte.',
  );
  String questionsCount(int n, int seconds) =>
      t('$n questions · $seconds s each', '$n questions · $seconds s chacune');
  String get bestScore => t('Best score', 'Meilleur score');
  String get playsLabel => t('Games played', 'Parties jouées');
  String get notPlayedYet => t('Not played yet', 'Pas encore joué');
  String get play => t('Play', 'Jouer');
  String get playAgain => t('Play again', 'Rejouer');
  String gameKindLabel(GameKind kind) => switch (kind) {
    GameKind.quiz => t('Quiz', 'Quiz'),
    GameKind.qcm => t('Multiple choice', 'QCM'),
  };

  // --- Partie --------------------------------------------------------------
  String get startingGame =>
      t('Shuffling the questions…', 'Mélange des questions…');
  String questionOf(int i, int n) =>
      t('Question $i of $n', 'Question $i sur $n');
  String get scoreLabel => t('Score', 'Score');
  String streakLabel(int n) => t('$n in a row', '$n d\'affilée');
  String get correct => t('Correct!', 'Bonne réponse !');
  String get wrong => t('Not quite…', 'Raté…');
  String get timeUp => t('Time\'s up!', 'Temps écoulé !');
  String pointsGained(int p) => t('+$p points', '+$p points');
  String get next => t('Next', 'Suivante');
  String get seeResults => t('See my results', 'Voir mon bilan');
  String get quitGame => t('Quit the game', 'Quitter la partie');
  String get quitQuestion => t('Quit this game?', 'Quitter la partie ?');
  String get quitMessage => t(
    'Your answers so far will be kept and counted.',
    'Vos réponses déjà données sont gardées et comptées.',
  );
  String get keepPlaying => t('Keep playing', 'Continuer');
  String get quit => t('Quit', 'Quitter');
  String get answerFailed => t(
    'Your answer could not be sent. Choose again.',
    'Votre réponse n\'a pas pu être envoyée. Choisissez à nouveau.',
  );
  String get calculatingResult =>
      t('Calculating your score…', 'Calcul de votre score…');
  String secondsLeft(int s) => t('$s seconds left', '$s secondes restantes');

  // --- Bilan -----------------------------------------------------------------
  String get newRecord => t('New personal best!', 'Nouveau record !');
  String get wellPlayed => t('Well played!', 'Bien joué !');
  String get gameOverTitle => t('Game over', 'Partie terminée');
  String previousBest(String score) =>
      t('Previous best: $score', 'Ancien record : $score');
  String get accuracyLabel => t('Accuracy', 'Précision');
  String get bestStreakLabel => t('Best streak', 'Meilleure série');
  String get timeLabel => t('Time', 'Temps');
  String get rankLabel => t('Rank', 'Rang');
  String correctOf(int c, int n) => t('$c / $n correct', '$c / $n justes');
  String get backToGames => t('Back to games', 'Retour aux jeux');
  String get seeLeaderboard => t('See the leaderboard', 'Voir le classement');

  // --- Classement --------------------------------------------------------
  String get leaderboardTitle => t('Leaderboard', 'Classement');
  String playersCount(int n) =>
      n <= 1 ? t('$n player', '$n joueur') : t('$n players', '$n joueurs');
  String get you => t('You', 'Vous');
  String get yourRank => t('Your rank', 'Votre rang');
  String get leaderboardEmpty => t(
    'No scores yet. Be the first on the board!',
    'Aucun score pour l\'instant. Soyez le premier au tableau !',
  );
  String get notRankedYet => t(
    'Play a game to appear in the ranking.',
    'Jouez une partie pour apparaître au classement.',
  );
  String get pointsShort => t('pts', 'pts');

  // --- Profil --------------------------------------------------------------
  String get profileTitle => t('My profile', 'Mon profil');
  String get totalScore => t('Total score', 'Score total');
  String rankOf(int rank, int players) =>
      t('#$rank of $players', '${rank == 1 ? '1er' : '${rank}e'} sur $players');
  String get playTimeLabel => t('Play time', 'Temps de jeu');
  String get gamesPlayedLabel => t('Games played', 'Parties jouées');
  String get ticketLabel => t('Ticket', 'Billet');
  String memberSince(String date) =>
      t('Member since $date', 'Membre depuis le $date');
  String get perGameTitle => t('By game', 'Par jeu');
  String get averageScore => t('Average', 'Moyenne');
  String get recentGamesTitle => t('Recent games', 'Dernières parties');
  String get noGamesYet => t(
    'You have not played yet. Your stats will appear here.',
    'Vous n\'avez pas encore joué. Vos statistiques apparaîtront ici.',
  );
  String get preferencesTitle => t('Preferences', 'Préférences');
}
