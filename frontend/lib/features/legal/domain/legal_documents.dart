/// Un document juridique affichable sans compte et hors ligne (section 12.3).
class LegalDocument {
  const LegalDocument({
    required this.title,
    required this.version,
    required this.sections,
  });

  final String title;
  final String version;
  final List<LegalSection> sections;
}

class LegalSection {
  const LegalSection(this.heading, this.paragraphs);

  final String heading;
  final List<String> paragraphs;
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
    title: 'Politique de confidentialité',
    version: termsVersion,
    sections: <LegalSection>[
      LegalSection('Responsable du traitement', <String>[
        'Les données sont traitées par l\'organisation de l\'événement Black '
            'Month Science. Son nom et son adresse de contact seront précisés '
            'ici avant l\'ouverture des inscriptions.',
      ]),
      LegalSection('Données collectées', <String>[
        'Prénom, nom, adresse email, mot de passe (enregistré sous forme '
            'chiffrée et irréversible), tranche d\'âge et, si vous les '
            'indiquez, téléphone et établissement ou organisation.',
        'Pendant l\'événement : votre présence à l\'entrée, les fiches que vous '
            'collectez, vos réponses aux quiz et vos points.',
      ]),
      LegalSection('Finalités', <String>[
        'Gérer les 300 places, vous envoyer votre code de vérification et votre '
            'billet, contrôler l\'accès le jour J, faire fonctionner les jeux '
            'et le classement, et produire des statistiques anonymes.',
      ]),
      LegalSection('Base légale', <String>[
        'Votre inscription, que vous demandez en acceptant ces conditions, et '
            'l\'intérêt légitime de l\'organisation à assurer la sécurité de '
            'l\'événement.',
      ]),
      LegalSection('Destinataires', <String>[
        'L\'équipe d\'organisation, selon le rôle de chacun : un bénévole qui '
            'scanne les billets ne voit que votre prénom, votre nom et votre '
            'numéro de billet.',
        'Sous-traitants techniques : l\'hébergeur de la plateforme, Brevo pour '
            'l\'envoi des emails et Cloudflare pour la protection contre les '
            'robots.',
      ]),
      LegalSection('Durée de conservation', <String>[
        'Vos données personnelles sont supprimées ou anonymisées 90 jours '
            'après l\'événement. Seules des statistiques anonymes sont '
            'conservées. Un compte dont l\'email n\'est pas vérifié est '
            'supprimé au bout de 24 heures.',
      ]),
      LegalSection('Sécurité', <String>[
        'Votre adresse email est chiffrée en base et n\'apparaît jamais en '
            'clair dans l\'application. Les accès sont limités par rôle et '
            'chaque consultation sensible est journalisée.',
      ]),
      LegalSection('Vos droits', <String>[
        'Vous pouvez accéder à vos données, les corriger, les supprimer ou vous '
            'opposer à leur traitement. Depuis votre profil, vous pouvez '
            'télécharger vos données et supprimer votre compte ; votre place '
            'est alors libérée.',
      ]),
      LegalSection('Mineurs', <String>[
        'Les participants de moins de 18 ans déclarent avoir l\'accord d\'un '
            'parent ou d\'un tuteur pour s\'inscrire.',
      ]),
      LegalSection('Classement public', <String>[
        'Seul votre pseudo, ou votre prénom suivi de l\'initiale de votre nom, '
            'apparaît dans le classement.',
      ]),
      LegalSection('Cookies', <String>[
        'Un seul cookie technique, nécessaire pour garder votre session '
            'ouverte. Aucun cookie publicitaire ni traceur.',
      ]),
    ],
  );

  static const LegalDocument terms = LegalDocument(
    title: 'Conditions d\'utilisation',
    version: termsVersion,
    sections: <LegalSection>[
      LegalSection('Objet', <String>[
        'La plateforme Black Month Science permet de s\'inscrire à '
            'l\'événement, de recevoir un billet et de jouer à des jeux sur la '
            'science africaine et gabonaise le jour de l\'événement.',
      ]),
      LegalSection('Inscription', <String>[
        'Une personne = un compte, avec des informations exactes. Les 300 '
            'places sont attribuées dans l\'ordre de vérification de l\'adresse '
            'email. Une fois complet, vous pouvez rejoindre la liste '
            'd\'attente.',
      ]),
      LegalSection('Billet', <String>[
        'Votre billet est personnel et non cessible. Un billet copié ou '
            'partagé peut être révoqué par l\'organisation.',
      ]),
      LegalSection('Jeux', <String>[
        'Une fiche collectée rapporte 10 points, une bonne réponse au quiz '
            '20 points, avec une seule tentative par question. À égalité, la '
            'personne qui a atteint le score en premier passe devant. En cas de '
            'litige, la décision finale revient à l\'organisation.',
      ]),
      LegalSection('Comportements interdits', <String>[
        'Triche, automatisation, tentative d\'accès non autorisé et '
            'usurpation d\'identité sont interdites.',
      ]),
      LegalSection('Propriété intellectuelle', <String>[
        'Les fiches scientifiques citent leurs sources. Les crédits et '
            'licences des images sont indiqués sous chaque image.',
      ]),
      LegalSection('Disponibilité', <String>[
        'Le service est fourni « en l\'état ». Des interruptions sont '
            'possibles ; vos actions de jeu faites hors ligne sont envoyées au '
            'retour du réseau.',
      ]),
      LegalSection('Suspension', <String>[
        'Un compte qui ne respecte pas ces conditions peut être suspendu ou '
            'supprimé.',
      ]),
      LegalSection('Droit applicable', <String>['Droit gabonais.']),
    ],
  );
}
