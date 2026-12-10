import '../../../core/l10n/localized_text.dart';

/// Un document juridique affichable sans compte et hors ligne (section 12.3),
/// en anglais et en français.
class LegalDocument {
  const LegalDocument({
    required this.title,
    required this.version,
    required this.sections,
  });

  final LocalizedText title;
  final String version;
  final List<LegalSection> sections;
}

class LegalSection {
  const LegalSection(this.heading, this.paragraphs);

  final LocalizedText heading;
  final List<LocalizedText> paragraphs;
}

/// Textes juridiques embarqués dans l'appli (consultables hors ligne).
///
/// BROUILLON rédigé d'après la section 12 du cahier des charges. Restent à
/// fixer par l'organisation (décisions ouvertes, section 14.3) : l'organisme
/// responsable du traitement, l'adresse de contact pour les droits et la
/// démarche auprès de l'APDPVP. Changer [termsVersion] oblige chaque
/// participant à accepter la nouvelle version (section 12.3).
abstract final class LegalDocuments {
  static const String termsVersion = '2026-12-09-brouillon';

  /// Vrai tant que les textes n'ont pas été validés : un bandeau le signale.
  static const bool isDraft = true;

  static const LegalDocument privacy = LegalDocument(
    title: LocalizedText(
      en: 'Privacy policy',
      fr: 'Politique de confidentialité',
    ),
    version: termsVersion,
    sections: <LegalSection>[
      LegalSection(
        LocalizedText(en: 'Data controller', fr: 'Responsable du traitement'),
        <LocalizedText>[
          LocalizedText(
            en:
                'Data is processed by the organisers of the Black Month '
                'Science event. Their name and contact address will be given '
                'here before registration opens.',
            fr:
                'Les données sont traitées par l\'organisation de l\'événement '
                'Black Month Science. Son nom et son adresse de contact seront '
                'précisés ici avant l\'ouverture des inscriptions.',
          ),
        ],
      ),
      LegalSection(
        LocalizedText(en: 'Data collected', fr: 'Données collectées'),
        <LocalizedText>[
          LocalizedText(
            en:
                'First name, last name, email address, password (stored in an '
                'encrypted, irreversible form), age group and, if you provide '
                'them, phone number and school or organisation.',
            fr:
                'Prénom, nom, adresse email, mot de passe (enregistré sous forme '
                'chiffrée et irréversible), tranche d\'âge et, si vous les '
                'indiquez, téléphone et établissement ou organisation.',
          ),
          LocalizedText(
            en:
                'During the event: your check-in at the entrance, the fact '
                'sheets you collect, your game answers and your points.',
            fr:
                'Pendant l\'événement : votre présence à l\'entrée, les fiches '
                'que vous collectez, vos réponses aux jeux et vos points.',
          ),
        ],
      ),
      LegalSection(
        LocalizedText(en: 'Purposes', fr: 'Finalités'),
        <LocalizedText>[
          LocalizedText(
            en:
                'Managing the 300 seats, sending your verification code and '
                'your ticket, checking access on the day, running the games '
                'and the leaderboard, and producing anonymous statistics.',
            fr:
                'Gérer les 300 places, vous envoyer votre code de vérification '
                'et votre billet, contrôler l\'accès le jour J, faire '
                'fonctionner les jeux et le classement, et produire des '
                'statistiques anonymes.',
          ),
        ],
      ),
      LegalSection(
        LocalizedText(en: 'Legal basis', fr: 'Base légale'),
        <LocalizedText>[
          LocalizedText(
            en:
                'Your registration, which you request by accepting these '
                'terms, and the organisers\' legitimate interest in keeping '
                'the event safe.',
            fr:
                'Votre inscription, que vous demandez en acceptant ces '
                'conditions, et l\'intérêt légitime de l\'organisation à '
                'assurer la sécurité de l\'événement.',
          ),
        ],
      ),
      LegalSection(
        LocalizedText(en: 'Recipients', fr: 'Destinataires'),
        <LocalizedText>[
          LocalizedText(
            en:
                'The organising team, according to each person\'s role: a '
                'volunteer scanning tickets only sees your first name, last '
                'name and ticket number.',
            fr:
                'L\'équipe d\'organisation, selon le rôle de chacun : un '
                'bénévole qui scanne les billets ne voit que votre prénom, '
                'votre nom et votre numéro de billet.',
          ),
          LocalizedText(
            en:
                'Technical processors: the platform host, Brevo for sending '
                'emails and Cloudflare for bot protection.',
            fr:
                'Sous-traitants techniques : l\'hébergeur de la plateforme, '
                'Brevo pour l\'envoi des emails et Cloudflare pour la '
                'protection contre les robots.',
          ),
        ],
      ),
      LegalSection(
        LocalizedText(en: 'Retention period', fr: 'Durée de conservation'),
        <LocalizedText>[
          LocalizedText(
            en:
                'Your personal data is deleted or anonymised 90 days after the '
                'event. Only anonymous statistics are kept. An account whose '
                'email is not verified is deleted after 24 hours.',
            fr:
                'Vos données personnelles sont supprimées ou anonymisées 90 '
                'jours après l\'événement. Seules des statistiques anonymes '
                'sont conservées. Un compte dont l\'email n\'est pas vérifié '
                'est supprimé au bout de 24 heures.',
          ),
        ],
      ),
      LegalSection(LocalizedText(en: 'Security', fr: 'Sécurité'), <
        LocalizedText
      >[
        LocalizedText(
          en:
              'Your email address is encrypted in the database and never '
              'shown in full in the app. Access is limited by role and every '
              'sensitive lookup is logged.',
          fr:
              'Votre adresse email est chiffrée en base et n\'apparaît jamais '
              'en clair dans l\'application. Les accès sont limités par rôle '
              'et chaque consultation sensible est journalisée.',
        ),
      ]),
      LegalSection(LocalizedText(en: 'Your rights', fr: 'Vos droits'), <
        LocalizedText
      >[
        LocalizedText(
          en:
              'You can access, correct or delete your data, or object to its '
              'processing. From your profile you can download your data and '
              'delete your account; your seat is then released.',
          fr:
              'Vous pouvez accéder à vos données, les corriger, les supprimer '
              'ou vous opposer à leur traitement. Depuis votre profil, vous '
              'pouvez télécharger vos données et supprimer votre compte ; '
              'votre place est alors libérée.',
        ),
      ]),
      LegalSection(LocalizedText(en: 'Minors', fr: 'Mineurs'), <LocalizedText>[
        LocalizedText(
          en:
              'Participants under 18 confirm that a parent or guardian has '
              'agreed to their registration.',
          fr:
              'Les participants de moins de 18 ans déclarent avoir l\'accord '
              'd\'un parent ou d\'un tuteur pour s\'inscrire.',
        ),
      ]),
      LegalSection(
        LocalizedText(en: 'Public leaderboard', fr: 'Classement public'),
        <LocalizedText>[
          LocalizedText(
            en:
                'Only your nickname, or your first name followed by the '
                'initial of your last name, appears on the leaderboard.',
            fr:
                'Seul votre pseudo, ou votre prénom suivi de l\'initiale de '
                'votre nom, apparaît dans le classement.',
          ),
        ],
      ),
      LegalSection(
        LocalizedText(
          en: 'Cookies and local storage',
          fr: 'Cookies et stockage local',
        ),
        <LocalizedText>[
          LocalizedText(
            en:
                'A single technical cookie, needed to keep you signed in. Your '
                'language and theme choices are stored on your device only. '
                'No advertising cookies or trackers.',
            fr:
                'Un seul cookie technique, nécessaire pour garder votre session '
                'ouverte. Vos choix de langue et de thème restent sur votre '
                'appareil. Aucun cookie publicitaire ni traceur.',
          ),
        ],
      ),
    ],
  );

  static const LegalDocument terms = LegalDocument(
    title: LocalizedText(en: 'Terms of use', fr: 'Conditions d\'utilisation'),
    version: termsVersion,
    sections: <LegalSection>[
      LegalSection(LocalizedText(en: 'Purpose', fr: 'Objet'), <LocalizedText>[
        LocalizedText(
          en:
              'The Black Month Science platform lets you register for the '
              'event, receive a ticket and play games about African and '
              'Gabonese science on the day of the event.',
          fr:
              'La plateforme Black Month Science permet de s\'inscrire à '
              'l\'événement, de recevoir un billet et de jouer à des jeux sur '
              'la science africaine et gabonaise le jour de l\'événement.',
        ),
      ]),
      LegalSection(
        LocalizedText(en: 'Registration', fr: 'Inscription'),
        <LocalizedText>[
          LocalizedText(
            en:
                'One person = one account, with accurate information. The 300 '
                'seats are allocated in the order email addresses are '
                'verified. Once full, you can join the waiting list.',
            fr:
                'Une personne = un compte, avec des informations exactes. Les '
                '300 places sont attribuées dans l\'ordre de vérification de '
                'l\'adresse email. Une fois complet, vous pouvez rejoindre la '
                'liste d\'attente.',
          ),
        ],
      ),
      LegalSection(LocalizedText(en: 'Ticket', fr: 'Billet'), <LocalizedText>[
        LocalizedText(
          en:
              'Your ticket is personal and non-transferable. A copied or '
              'shared ticket may be revoked by the organisers.',
          fr:
              'Votre billet est personnel et non cessible. Un billet copié '
              'ou partagé peut être révoqué par l\'organisation.',
        ),
      ]),
      LegalSection(LocalizedText(en: 'Games', fr: 'Jeux'), <LocalizedText>[
        LocalizedText(
          en:
              'Scores are computed by the server: points for each correct '
              'answer, a speed bonus and a streak bonus. Games can be '
              'replayed; only your best score per game counts in the '
              'leaderboard. In case of dispute, the organisers have the '
              'final say.',
          fr:
              'Les scores sont calculés par le serveur : des points par bonne '
              'réponse, un bonus de rapidité et un bonus de série. Les jeux '
              'peuvent être rejoués ; seul votre meilleur score par jeu '
              'compte au classement. En cas de litige, la décision finale '
              'revient à l\'organisation.',
        ),
      ]),
      LegalSection(
        LocalizedText(
          en: 'Prohibited behaviour',
          fr: 'Comportements interdits',
        ),
        <LocalizedText>[
          LocalizedText(
            en:
                'Cheating, automation, unauthorised access attempts and '
                'impersonation are prohibited.',
            fr:
                'Triche, automatisation, tentative d\'accès non autorisé et '
                'usurpation d\'identité sont interdites.',
          ),
        ],
      ),
      LegalSection(
        LocalizedText(
          en: 'Intellectual property',
          fr: 'Propriété intellectuelle',
        ),
        <LocalizedText>[
          LocalizedText(
            en:
                'Scientific content cites its sources. Image credits and '
                'licences are shown under each image.',
            fr:
                'Les contenus scientifiques citent leurs sources. Les crédits '
                'et licences des images sont indiqués sous chaque image.',
          ),
        ],
      ),
      LegalSection(
        LocalizedText(en: 'Availability', fr: 'Disponibilité'),
        <LocalizedText>[
          LocalizedText(
            en: 'The service is provided "as is". Interruptions may occur.',
            fr:
                'Le service est fourni « en l\'état ». Des interruptions sont '
                'possibles.',
          ),
        ],
      ),
      LegalSection(
        LocalizedText(en: 'Suspension', fr: 'Suspension'),
        <LocalizedText>[
          LocalizedText(
            en:
                'An account that does not comply with these terms may be '
                'suspended or deleted.',
            fr:
                'Un compte qui ne respecte pas ces conditions peut être '
                'suspendu ou supprimé.',
          ),
        ],
      ),
      LegalSection(
        LocalizedText(en: 'Governing law', fr: 'Droit applicable'),
        <LocalizedText>[
          LocalizedText(en: 'Gabonese law.', fr: 'Droit gabonais.'),
        ],
      ),
    ],
  );
}
