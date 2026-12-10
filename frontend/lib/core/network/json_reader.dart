/// Lecture typée et stricte d'un objet JSON, sans `dynamic`.
///
/// Un champ absent ou du mauvais type lève une [FormatException], que
/// `guardApiCall` transforme en `UnknownFailure` : l'appli affiche un
/// message clair au lieu de planter.
extension type const JsonReader(Map<String, Object?> json) {
  String str(String key) => _get<String>(key);

  String? strOrNull(String key) {
    final Object? v = json[key];
    return v is String ? v : null;
  }

  int integer(String key) {
    final Object? v = json[key];
    if (v is int) return v;
    if (v is double) return v.round();
    throw FormatException('Champ entier attendu : $key');
  }

  int? integerOrNull(String key) {
    final Object? v = json[key];
    if (v is int) return v;
    if (v is double) return v.round();
    return null;
  }

  bool boolean(String key) => _get<bool>(key);

  DateTime dateTime(String key) => DateTime.parse(str(key));

  DateTime? dateTimeOrNull(String key) {
    final String? v = strOrNull(key);
    return v == null ? null : DateTime.tryParse(v);
  }

  JsonReader object(String key) => JsonReader(_asMap(json[key], key));

  JsonReader? objectOrNull(String key) {
    final Object? v = json[key];
    return v is Map ? JsonReader(_asMap(v, key)) : null;
  }

  List<JsonReader> objects(String key) {
    final Object? v = json[key];
    if (v is! List) throw FormatException('Liste attendue : $key');
    return <JsonReader>[
      for (final Object? item in v) JsonReader(_asMap(item, key)),
    ];
  }

  T _get<T>(String key) {
    final Object? v = json[key];
    if (v is T) return v;
    throw FormatException('Champ $T attendu : $key');
  }

  static Map<String, Object?> _asMap(Object? v, String key) {
    if (v is Map<String, Object?>) return v;
    if (v is Map) return Map<String, Object?>.from(v);
    throw FormatException('Objet attendu : $key');
  }
}
