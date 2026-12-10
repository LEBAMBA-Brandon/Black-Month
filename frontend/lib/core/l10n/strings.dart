import 'package:intl/intl.dart';

import '../errors/app_failure.dart';
import 'app_language.dart';

/// Textes de l'interface, en anglais et en français côte à côte.
///
/// Chaque fonctionnalité ajoute ses textes par une `extension` sur
/// [AppStrings] dans son propre dossier (ex. `games_strings.dart`) : tout est
/// typé, une faute de nom est une erreur de compilation, et les deux langues
/// restent à une ligne l'une de l'autre.
///
/// Note pédagogique : en GetX on écrirait `'key'.tr` avec des maps de
/// traductions ; ici, pas de clé en chaîne de caractères, donc pas de clé
/// manquante découverte en production. Pour une vingtaine de langues, on
/// passerait aux fichiers ARB de `flutter gen-l10n`.
final class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  bool get isFrench => language == AppLanguage.fr;

  String get localeName => language.name;

  /// Choisit le texte de la langue courante. Public pour les extensions.
  String t(String en, String fr) => isFrench ? fr : en;

  // --- Commun -------------------------------------------------------------
  String get appName => 'Black Month Science';
  String get tagline => t(
    'Scientists, discoveries and facts from Africa and Gabon',
    'Scientifiques, découvertes et faits d\'Afrique et du Gabon',
  );
  String get loading => t('Loading…', 'Chargement…');
  String get retry => t('Try again', 'Réessayer');
  String get back => t('Back', 'Retour');
  String get close => t('Close', 'Fermer');
  String get cancel => t('Cancel', 'Annuler');
  String get confirm => t('Confirm', 'Confirmer');
  String get save => t('Save', 'Enregistrer');
  String get signOut => t('Sign out', 'Se déconnecter');
  String get profile => t('Profile', 'Profil');
  String get games => t('Games', 'Jeux');
  String get leaderboard => t('Leaderboard', 'Classement');
  String get admin => t('Admin', 'Admin');
  String get languageLabel => t('Language', 'Langue');
  String get switchLanguage => t('Passer en français', 'Switch to English');
  String get theme => t('Theme', 'Thème');
  String get themeSystem => t('System', 'Système');
  String get themeLight => t('Light', 'Clair');
  String get themeDark => t('Dark', 'Sombre');
  String get brokenWidget => t(
    'This part of the screen could not be displayed. Go back or reload the page.',
    'Cette partie de l\'écran n\'a pas pu s\'afficher. Revenez en arrière ou rechargez la page.',
  );

  // --- Écrans système ---------------------------------------------------
  String get openingSession =>
      t('Opening your session…', 'Ouverture de votre session…');
  String get forbiddenTitle => t('Access denied', 'Accès refusé');
  String get forbiddenMessage => t(
    'This page is reserved for another role.',
    'Cette page est réservée à un autre rôle.',
  );
  String get notFoundTitle => t('Page not found', 'Page introuvable');
  String get notFoundMessage => t(
    'The link may be incomplete or expired.',
    'Le lien est peut-être incomplet ou a expiré.',
  );
  String get backHome => t('Back to home', 'Retour à l\'accueil');
  String get signOutQuestion => t('Sign out?', 'Se déconnecter ?');
  String get signOutNoPending => t(
    'You can sign back in at any time.',
    'Vous pourrez vous reconnecter à tout moment.',
  );
  String signOutPending(int n) => t(
    'You have $n game action(s) not sent yet. They stay on this device and will be sent when you sign back in.',
    'Vous avez $n action(s) de jeu pas encore envoyée(s). Elles restent sur cet appareil et partiront quand vous vous reconnecterez.',
  );

  // --- Bandeaux -------------------------------------------------------------
  String pendingActions(int n) => n <= 1
      ? t('$n pending action', '$n action en attente')
      : t('$n pending actions', '$n actions en attente');
  String syncing(String actions) =>
      t('Syncing… $actions', 'Synchronisation… $actions');
  String get offline => t('Offline', 'Hors ligne');
  String offlineWith(String actions) =>
      t('Offline — $actions', 'Hors ligne — $actions');
  String get gotIt => t('Got it', 'J\'ai compris');
  String get updateAvailable =>
      t('A new version is available.', 'Une nouvelle version est disponible.');
  String get update => t('Update', 'Mettre à jour');

  // --- Nombres, durées et dates ----------------------------------------
  String number(int value) =>
      NumberFormat.decimalPattern(localeName).format(value);

  String percent(int value) => isFrench ? '$value %' : '$value%';

  /// « Score : 120 » en français, « Score: 120 » en anglais.
  String labelValue(String label, String value) =>
      isFrench ? '$label : $value' : '$label: $value';

  /// « 1 h 05 min », « 3 min 20 s », « 45 s ».
  String duration(Duration d) {
    final int h = d.inHours;
    final int m = d.inMinutes.remainder(60);
    final int s = d.inSeconds.remainder(60);
    if (h > 0) return '$h h ${m.toString().padLeft(2, '0')} min';
    if (m > 0) return '$m min ${s.toString().padLeft(2, '0')} s';
    return '$s s';
  }

  String dateTime(DateTime value) =>
      DateFormat.yMMMd(localeName).add_Hm().format(value.toLocal());

  String shortDate(DateTime value) =>
      DateFormat.MMMd(localeName).format(value.toLocal());

  String weekday(DateTime value) =>
      DateFormat.E(localeName).format(value.toLocal());

  // --- Erreurs -------------------------------------------------------------
  /// Message à afficher pour une erreur : celui du serveur s'il en a envoyé
  /// un (déjà traduit grâce à l'en-tête Accept-Language), sinon le nôtre.
  String failure(Object error) {
    final AppFailure f = error is AppFailure ? error : const UnknownFailure();
    final String? fromServer = f.serverMessage;
    if (fromServer != null && fromServer.isNotEmpty) return fromServer;
    return switch (f) {
      BadRequestFailure() => t(
        'The request could not be processed. Please try again.',
        'La demande n\'a pas pu être traitée. Réessayez.',
      ),
      UnauthenticatedFailure() => t(
        'Your session has expired. Please sign in again.',
        'Votre session a expiré. Reconnectez-vous.',
      ),
      GamesNotOpenFailure() => t(
        'The games are not open yet.',
        'Les jeux ne sont pas encore ouverts.',
      ),
      ForbiddenFailure() => t(
        'You do not have access to this page.',
        'Vous n\'avez pas accès à cette page.',
      ),
      NotFoundFailure() => t('Not found.', 'Élément introuvable.'),
      ConflictFailure() => t(
        'This action conflicts with the current state. Refresh and try again.',
        'Cette action est en conflit avec l\'état actuel. Actualisez puis réessayez.',
      ),
      OtpExpiredFailure() => t(
        'This code has expired. Request a new one.',
        'Ce code a expiré. Demandez-en un nouveau.',
      ),
      ValidationFailure() => t(
        'Some fields need to be corrected.',
        'Certains champs sont à corriger.',
      ),
      RateLimitedFailure(:final Duration? retryAfter) =>
        retryAfter == null
            ? t(
                'Too many attempts. Wait a moment before trying again.',
                'Trop de tentatives. Patientez un instant avant de réessayer.',
              )
            : t(
                'Too many attempts. Try again in ${retryAfter.inSeconds} seconds.',
                'Trop de tentatives. Réessayez dans ${retryAfter.inSeconds} secondes.',
              ),
      ServerFailure(:final bool isMaintenance) =>
        isMaintenance
            ? t(
                'The platform is under maintenance. Your game actions are kept and will be sent when it is back.',
                'La plateforme est en maintenance. Vos actions de jeu sont gardées et seront envoyées dès son retour.',
              )
            : t(
                'The server ran into a problem. Nothing is lost: try again in a moment.',
                'Le serveur rencontre un souci. Rien n\'est perdu : réessayez dans un instant.',
              ),
      NetworkFailure() => t(
        'No connection. Your game actions will be sent when you are back online.',
        'Pas de connexion. Vos actions de jeu seront envoyées au retour du réseau.',
      ),
      UnknownFailure() => t(
        'Something unexpected happened. Please try again.',
        'Une erreur inattendue est survenue. Réessayez.',
      ),
    };
  }

  // --- Validation des formulaires -----------------------------------------
  String get emailRequired =>
      t('Enter your email address.', 'Saisissez votre adresse email.');
  String get emailInvalid => t(
    'Invalid email address (example: name@domain.com).',
    'Adresse email invalide (exemple : nom@domaine.com).',
  );
  String get passwordRequired =>
      t('Enter your password.', 'Saisissez votre mot de passe.');
  String get passwordChoose =>
      t('Choose a password.', 'Choisissez un mot de passe.');
  String passwordMin(int n) =>
      t('At least $n characters.', 'Au moins $n caractères.');
  String fieldRequired(String label) =>
      t('$label is required.', '$label est obligatoire.');
  String fieldMax(String label, int n) =>
      t('$label: $n characters maximum.', '$label : $n caractères au maximum.');
  String fieldLettersOnly(String label) => t(
    '$label: letters, spaces, hyphens and apostrophes only.',
    '$label : lettres, espaces, tirets et apostrophes uniquement.',
  );
  String get phoneInvalid => t(
    'Invalid number (example: +241 77 12 34 56).',
    'Numéro invalide (exemple : +241 77 12 34 56).',
  );
  String maxChars(int n) =>
      t('$n characters maximum.', '$n caractères au maximum.');
  String get codeRequired => t(
    'Enter the code you received by email.',
    'Saisissez le code reçu par email.',
  );
  String get codeFormat =>
      t('The code has 6 digits.', 'Le code contient 6 chiffres.');
}
