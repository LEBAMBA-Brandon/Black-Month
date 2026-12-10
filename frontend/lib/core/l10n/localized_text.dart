import 'app_language.dart';
import '../network/json_reader.dart';

/// Texte de contenu fourni par le serveur dans les deux langues
/// (`{"en": "...", "fr": "..."}`) : questions, titres des jeux.
final class LocalizedText {
  const LocalizedText({required this.en, required this.fr});

  factory LocalizedText.fromJson(JsonReader json) =>
      LocalizedText(en: json.str('en'), fr: json.str('fr'));

  final String en;
  final String fr;

  String of(AppLanguage language) => switch (language) {
    AppLanguage.en => en,
    // Repli sur l'anglais si la traduction manque.
    AppLanguage.fr => fr.isEmpty ? en : fr,
  };

  @override
  bool operator ==(Object other) =>
      other is LocalizedText && other.en == en && other.fr == fr;

  @override
  int get hashCode => Object.hash(en, fr);
}
