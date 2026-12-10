import '../../../core/l10n/app_strings.dart';
import '../domain/registration.dart';

/// Textes de la connexion et de l'inscription (anglais / français).
extension AuthStrings on AppStrings {
  // --- Connexion -----------------------------------------------------------
  String get signInTitle => t('Sign in', 'Connexion');
  String get signIn => t('Sign in', 'Se connecter');
  String get notRegisteredYet =>
      t('Not registered yet?', 'Pas encore inscrit ?');
  String get createAccount => t('Create my account', 'Créer mon compte');
  String get emailLabel => t('Email address', 'Adresse email');
  String get passwordLabel => t('Password', 'Mot de passe');
  String get showPassword => t('Show password', 'Afficher le mot de passe');
  String get hidePassword => t('Hide password', 'Masquer le mot de passe');
  String get wrongCredentials =>
      t('Incorrect email or password.', 'Email ou mot de passe incorrect.');

  // --- Inscription ---------------------------------------------------------
  String get registerTitle => t('Registration', 'Inscription');
  String get preparingTicket =>
      t('Preparing your ticket…', 'Préparation de votre billet…');
  String get alreadyRegistered =>
      t('Already registered? Sign in', 'Déjà inscrit ? Se connecter');
  String get alreadyHaveCode =>
      t('I already have a code', 'J\'ai déjà reçu un code');
  String get joinWaitlist =>
      t('Join the waiting list', 'Rejoindre la liste d\'attente');
  String get optionalFieldsHint => t(
    'Fields marked "optional" can be left empty.',
    'Les champs marqués « facultatif » peuvent rester vides.',
  );
  String get firstNameLabel => t('First name', 'Prénom');
  String get firstNameSubject => t('The first name', 'Le prénom');
  String get lastNameLabel => t('Last name', 'Nom');
  String get lastNameSubject => t('The last name', 'Le nom');
  String get emailHelper => t(
    'Your code and ticket will be sent there.',
    'Votre code et votre billet y seront envoyés.',
  );
  String passwordHelper(int n) =>
      t('At least $n characters.', 'Au moins $n caractères.');
  String get phoneLabel => t('Phone (optional)', 'Téléphone (facultatif)');
  String get organizationLabel => t(
    'School or organisation (optional)',
    'Établissement ou organisation (facultatif)',
  );
  String get parentalConsentLabel => t(
    'I declare that I have the consent of a parent or guardian to register.',
    'Je déclare avoir l\'accord d\'un parent ou d\'un tuteur pour m\'inscrire.',
  );
  String get parentalConsentMissing => t(
    'Consent from a parent or guardian is required.',
    'L\'accord d\'un parent ou d\'un tuteur est obligatoire.',
  );
  String get acceptTermsLabel => t(
    'I accept the terms of use and the privacy policy.',
    'J\'accepte les conditions d\'utilisation et la politique de confidentialité.',
  );
  String get acceptTermsMissing => t(
    'You must accept the terms to register.',
    'Vous devez accepter les conditions pour vous inscrire.',
  );
  String get turnstileHint => t(
    'Complete the anti-bot check above.',
    'Validez la vérification anti-robot ci-dessus.',
  );
  String get turnstileFailedRetry => t(
    'The anti-bot check failed. Complete it again and retry.',
    'La vérification anti-robot a échoué. Validez-la de nouveau puis réessayez.',
  );
  String get turnstileLoading => t(
    'Loading the anti-bot check…',
    'Chargement de la vérification anti-robot…',
  );
  String get turnstileLoadError => t(
    'The anti-bot check could not load. Check your connection and try again.',
    'La vérification anti-robot n\'a pas pu se charger. Vérifiez votre connexion puis réessayez.',
  );
  String get submitWaitlist =>
      t('Put me on the waiting list', 'M\'inscrire sur la liste d\'attente');
  String get submitRegistration =>
      t('Get my verification code', 'Recevoir mon code de vérification');
  String get ageGroupLabel => t('Age group', 'Tranche d\'âge');
  String get ageGroupMissing =>
      t('Select your age group.', 'Indiquez votre tranche d\'âge.');
  String ageGroup(AgeGroup group) => switch (group) {
    AgeGroup.under18 => t('Under 18', 'Moins de 18 ans'),
    AgeGroup.adult => t('18 and over', '18 ans et plus'),
  };
  String get termsLink => t('Terms of use', 'Conditions d\'utilisation');
  String get privacyLink => t('Privacy', 'Confidentialité');

  // --- Places et états -------------------------------------------------
  String get seatsLoading =>
      t('Loading available seats…', 'Chargement des places disponibles…');
  String get seatsUnavailable => t(
    'Seat count unavailable for now.',
    'Nombre de places indisponible pour le moment.',
  );
  String seatsRemaining(int seats) => switch (seats) {
    <= 0 => t('Full: no seats left', 'Complet : il ne reste aucune place'),
    1 => t('Only one seat left!', 'Plus qu\'une seule place !'),
    _ => t('$seats seats left', '$seats places restantes'),
  };
  String get fullTitle => t('Registration full', 'Inscriptions complètes');
  String get fullMessage => t(
    'All 300 seats have been taken. You can join the waiting list: if a seat opens up, you will get an email and have 48 hours to confirm it.',
    'Les 300 places ont toutes été attribuées. Vous pouvez rejoindre la liste d\'attente : si une place se libère, vous recevrez un email et aurez 48 heures pour la confirmer.',
  );
  String get closedTitle => t('Registration closed', 'Inscriptions fermées');
  String get closedMessage => t(
    'Registration is not open right now. Come back later or follow the organisers\' announcements.',
    'Les inscriptions ne sont pas ouvertes pour le moment. Revenez plus tard ou suivez les annonces de l\'organisation.',
  );
  String get lastSeatTakenTitle => t(
    'The last seat was just taken',
    'La dernière place vient d\'être prise',
  );
  String get lastSeatTakenMessage => t(
    'Your email address is verified, but all 300 seats are now taken. Join the waiting list: if a seat opens up, you will get an email and have 48 hours to confirm it.',
    'Votre adresse email est bien vérifiée, mais les 300 places sont désormais attribuées. Rejoignez la liste d\'attente : si une place se libère, vous recevrez un email et aurez 48 heures pour la confirmer.',
  );
  String get noThanks => t('No thanks', 'Non merci');
  String get waitlistedTitle =>
      t('You are on the waiting list', 'Vous êtes sur la liste d\'attente');
  String waitlistedMessage(int? position) => position == null
      ? t(
          'Got it! If a seat opens up, we will email you: you will then have 48 hours to confirm it.',
          'C\'est noté ! Si une place se libère, nous vous enverrons un email : vous aurez alors 48 heures pour la confirmer.',
        )
      : t(
          'Got it! You are number $position. If a seat opens up, we will email you: you will then have 48 hours to confirm it.',
          'C\'est noté ! Vous êtes en position $position. Si une place se libère, nous vous enverrons un email : vous aurez alors 48 heures pour la confirmer.',
        );
  String get existingCodeEmail => t(
    'Email address used to register',
    'Adresse email utilisée à l\'inscription',
  );
  String get continueLabel => t('Continue', 'Continuer');

  // --- Code de vérification ---------------------------------------------
  String get checkEmailTitle => t('Check your email', 'Vérifiez votre email');
  String checkEmailMessage(String email) => t(
    'Enter the 6-digit code sent to $email. It is valid for 10 minutes. Remember to check your spam folder.',
    'Saisissez le code à 6 chiffres envoyé à $email. Il est valable 10 minutes. Pensez à regarder dans les courriers indésirables.',
  );
  String get codeExpired => t(
    'This code has expired (valid for 10 minutes). Request a new one below.',
    'Ce code a expiré (validité : 10 minutes). Demandez-en un nouveau ci-dessous.',
  );
  String get noPendingRegistration => t(
    'No pending registration for this address. It may have expired (24 h): start the registration again.',
    'Aucune inscription en attente pour cette adresse. Elle a peut-être expiré (24 h) : recommencez l\'inscription.',
  );
  String get confirmRegistration =>
      t('Confirm my registration', 'Valider mon inscription');
  String get changeEmail =>
      t('Change my email address', 'Modifier mon adresse email');
  String resendCode(int seconds) => seconds == 0
      ? t('Resend the code', 'Renvoyer le code')
      : t('Resend the code in $seconds s', 'Renvoyer le code dans $seconds s');
}
