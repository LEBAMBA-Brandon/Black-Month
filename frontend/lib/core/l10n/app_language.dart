/// Langues de la plateforme : anglais par défaut, français en option.
enum AppLanguage {
  en,
  fr;

  /// Nom de la langue dans sa propre langue (pour le sélecteur).
  String get nativeName => switch (this) {
    AppLanguage.en => 'English',
    AppLanguage.fr => 'Français',
  };

  /// Code court affiché sur le bouton de bascule.
  String get shortCode => name.toUpperCase();

  AppLanguage get other =>
      this == AppLanguage.en ? AppLanguage.fr : AppLanguage.en;

  static AppLanguage fromCode(String? code) =>
      code == 'fr' ? AppLanguage.fr : AppLanguage.en;
}
