import '../l10n/app_language.dart';
import '../l10n/strings.dart';

/// Validations côté client (F-02). Le serveur refait les mêmes contrôles :
/// celles-ci servent seulement à afficher l'erreur plus tôt.
///
/// Chaque validateur reçoit les textes de la langue courante ([s], anglais
/// par défaut) : `validator: (v) => FormValidators.email(v, s: context.s)`.
abstract final class FormValidators {
  static const AppStrings _en = AppStrings(AppLanguage.en);

  static final RegExp _email = RegExp(
    r"^[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)+$",
  );

  static const int participantPasswordMinLength = 10;

  static String? email(String? value, {AppStrings s = _en}) {
    final String v = value?.trim() ?? '';
    if (v.isEmpty) return s.emailRequired;
    if (!_email.hasMatch(v)) return s.emailInvalid;
    return null;
  }

  /// À la connexion, on ne vérifie que la présence : un mot de passe du staff
  /// fait 14 caractères, celui d'un participant 10 (section 10.2).
  static String? requiredPassword(String? value, {AppStrings s = _en}) {
    if (value == null || value.isEmpty) return s.passwordRequired;
    return null;
  }

  /// À l'inscription : au moins 10 caractères.
  static String? newPassword(String? value, {AppStrings s = _en}) {
    if (value == null || value.isEmpty) return s.passwordChoose;
    if (value.length < participantPasswordMinLength) {
      return s.passwordMin(participantPasswordMinLength);
    }
    return null;
  }

  static String? requiredText(
    String? value, {
    required String label,
    AppStrings s = _en,
  }) {
    if (value == null || value.trim().isEmpty) return s.fieldRequired(label);
    return null;
  }

  /// Lettres (accents compris), espaces, tirets et apostrophes.
  static final RegExp _name = RegExp(
    r"^[\p{L}][\p{L}\p{M}' \-]*$",
    unicode: true,
  );

  static String? personName(
    String? value, {
    required String label,
    AppStrings s = _en,
  }) {
    final String v = value?.trim() ?? '';
    if (v.isEmpty) return s.fieldRequired(label);
    if (v.length > 60) return s.fieldMax(label, 60);
    if (!_name.hasMatch(v)) return s.fieldLettersOnly(label);
    return null;
  }

  /// Téléphone facultatif : 8 à 15 chiffres, `+` initial accepté
  /// (ex. +241 77 12 34 56).
  static String? optionalPhone(String? value, {AppStrings s = _en}) {
    final String v = (value ?? '').replaceAll(RegExp(r'[\s.\-()]'), '');
    if (v.isEmpty) return null;
    if (!RegExp(r'^\+?[0-9]{8,15}$').hasMatch(v)) return s.phoneInvalid;
    return null;
  }

  static String? optionalText(
    String? value, {
    int maxLength = 120,
    AppStrings s = _en,
  }) {
    if ((value?.trim().length ?? 0) > maxLength) return s.maxChars(maxLength);
    return null;
  }

  /// Code de vérification : exactement 6 chiffres (F-03).
  static String? verificationCode(String? value, {AppStrings s = _en}) {
    final String v = value?.trim() ?? '';
    if (v.isEmpty) return s.codeRequired;
    if (!RegExp(r'^[0-9]{6}$').hasMatch(v)) return s.codeFormat;
    return null;
  }
}
