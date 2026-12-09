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
}
