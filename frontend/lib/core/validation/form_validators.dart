/// Validations côté client (F-02). Le serveur refait les mêmes contrôles :
/// celles-ci servent seulement à afficher l'erreur plus tôt.
abstract final class FormValidators {
  static final RegExp _email = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$",
  );

  static const int participantPasswordMinLength = 10;

  static String? email(String? value) {
    final String v = value?.trim() ?? '';
    if (v.isEmpty) return 'Saisissez votre adresse email.';
    if (!_email.hasMatch(v)) {
      return 'Adresse email invalide (exemple : nom@domaine.com).';
    }
    return null;
  }

  /// À la connexion, on ne vérifie que la présence : un mot de passe du staff
  /// fait 14 caractères, celui d'un participant 10 (section 10.2).
  static String? requiredPassword(String? value) {
    if (value == null || value.isEmpty) return 'Saisissez votre mot de passe.';
    return null;
  }

  /// À l'inscription : au moins 10 caractères.
  static String? newPassword(String? value) {
    if (value == null || value.isEmpty) return 'Choisissez un mot de passe.';
    if (value.length < participantPasswordMinLength) {
      return 'Au moins $participantPasswordMinLength caractères.';
    }
    return null;
  }

  static String? requiredText(String? value, {required String label}) {
    if (value == null || value.trim().isEmpty) return '$label est obligatoire.';
    return null;
  }

  /// Lettres (accents compris), espaces, tirets et apostrophes.
  static final RegExp _name = RegExp(
    r"^[\p{L}][\p{L}\p{M}' \-]*$",
    unicode: true,
  );

  static String? personName(String? value, {required String label}) {
    final String v = value?.trim() ?? '';
    if (v.isEmpty) return '$label est obligatoire.';
    if (v.length > 60) return '$label : 60 caractères au maximum.';
    if (!_name.hasMatch(v)) {
      return '$label : lettres, espaces, tirets et apostrophes uniquement.';
    }
    return null;
  }

  /// Téléphone facultatif : 8 à 15 chiffres, `+` initial accepté
  /// (ex. +241 77 12 34 56).
  static String? optionalPhone(String? value) {
    final String v = (value ?? '').replaceAll(RegExp(r'[\s.\-()]'), '');
    if (v.isEmpty) return null;
    if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(v)) {
      return 'Numéro invalide (exemple : +241 77 12 34 56).';
    }
    return null;
  }

  static String? optionalText(String? value, {int maxLength = 120}) {
    if ((value?.trim().length ?? 0) > maxLength) {
      return '$maxLength caractères au maximum.';
    }
    return null;
  }

  /// Code de vérification : exactement 6 chiffres (F-03).
  static String? verificationCode(String? value) {
    final String v = value?.trim() ?? '';
    if (v.isEmpty) return 'Saisissez le code reçu par email.';
    if (!RegExp(r'^[0-9]{6}$').hasMatch(v)) {
      return 'Le code contient 6 chiffres.';
    }
    return null;
  }
}
