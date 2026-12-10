import '../l10n/app_language.dart';

/// Thème choisi. Enum propre (et non `ThemeMode` de Flutter) pour garder
/// les préférences en pur Dart, testables sans Flutter.
enum AppThemeMode { system, light, dark }

/// Préférences de l'utilisateur, gardées sur l'appareil (aucune donnée
/// personnelle) : langue, thème, intro déjà vue.
final class AppPreferences {
  const AppPreferences({
    this.language = AppLanguage.en,
    this.themeMode = AppThemeMode.system,
    this.introSeenFor,
  });

  final AppLanguage language;
  final AppThemeMode themeMode;

  /// Date d'ouverture de l'événement pour laquelle l'intro animée a été
  /// vue : une nouvelle ouverture (ex. démo relancée) la rejoue.
  final String? introSeenFor;

  AppPreferences copyWith({
    AppLanguage? language,
    AppThemeMode? themeMode,
    String? introSeenFor,
  }) {
    return AppPreferences(
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      introSeenFor: introSeenFor ?? this.introSeenFor,
    );
  }

  Map<String, Object?> toJson() => <String, Object?>{
    'language': language.name,
    'theme_mode': themeMode.name,
    'intro_seen_for': introSeenFor,
  };

  /// Lecture tolérante : une valeur inconnue ou abîmée redonne le défaut,
  /// jamais une erreur.
  factory AppPreferences.fromJson(Map<String, Object?> json) {
    final Object? language = json['language'];
    final Object? theme = json['theme_mode'];
    final Object? intro = json['intro_seen_for'];
    return AppPreferences(
      language: AppLanguage.fromCode(language is String ? language : null),
      themeMode: AppThemeMode.values.firstWhere(
        (AppThemeMode m) => m.name == theme,
        orElse: () => AppThemeMode.system,
      ),
      introSeenFor: intro is String ? intro : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AppPreferences &&
      other.language == language &&
      other.themeMode == themeMode &&
      other.introSeenFor == introSeenFor;

  @override
  int get hashCode => Object.hash(language, themeMode, introSeenFor);
}
