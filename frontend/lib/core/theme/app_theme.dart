import 'package:material_ui/material_ui.dart';

/// Couleurs de marque. C'est le SEUL fichier qui contient des valeurs de
/// couleur : les widgets passent toujours par `Theme.of(context)`.
///
/// Palette « Gabon × Royaume-Uni » :
/// - Gabon : vert (principal), or (secondaire), bleu (accent du logo) ;
/// - Royaume-Uni : rouge (tertiaire), bleu marine (fonds sombres, dégradés).
abstract final class _BrandSeeds {
  static const Color green = Color(0xFF009E60);
  static const Color gold = Color(0xFFFCD116);
  static const Color blue = Color(0xFF3A75C4);
  static const Color red = Color(0xFFC8102E);
  static const Color navy = Color(0xFF012169);
  static const Color white = Color(0xFFFFFFFF);

  // Couleurs d'état du scanner et de la synchro (section 4.6, F-33).
  static const Color success = Color(0xFF1B8A3A);
  static const Color warning = Color(0xFFE08A00);
  static const Color danger = Color(0xFFC62828);
}

/// Couleurs sémantiques (vert = valide, orange = déjà validé, rouge = invalide),
/// exposées par une `ThemeExtension` pour rester adaptées au mode clair/sombre.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.success,
    required this.onSuccess,
    required this.warning,
    required this.onWarning,
    required this.danger,
    required this.onDanger,
  });

  final Color success;
  final Color onSuccess;
  final Color warning;
  final Color onWarning;
  final Color danger;
  final Color onDanger;

  /// Construit les couleurs d'état à partir des graines, avec un contraste
  /// garanti par l'algorithme tonal de Material 3.
  factory StatusColors.fromBrightness(Brightness brightness) {
    ColorScheme tone(Color seed) =>
        ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    final ColorScheme s = tone(_BrandSeeds.success);
    final ColorScheme w = tone(_BrandSeeds.warning);
    final ColorScheme d = tone(_BrandSeeds.danger);
    return StatusColors(
      success: s.primary,
      onSuccess: s.onPrimary,
      warning: w.primary,
      onWarning: w.onPrimary,
      danger: d.primary,
      onDanger: d.onPrimary,
    );
  }

  @override
  StatusColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? warning,
    Color? onWarning,
    Color? danger,
    Color? onDanger,
  }) {
    return StatusColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      danger: danger ?? this.danger,
      onDanger: onDanger ?? this.onDanger,
    );
  }

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) return this;
    return StatusColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      onDanger: Color.lerp(onDanger, other.onDanger, t)!,
    );
  }
}

/// Accès court : `context.statusColors.success`.
extension StatusColorsContext on BuildContext {
  StatusColors get statusColors =>
      Theme.of(this).extension<StatusColors>() ??
      StatusColors.fromBrightness(Theme.of(this).brightness);
}

/// Couleurs d'identité (logo, dégradés, confettis), identiques en clair et en
/// sombre. Pour du texte ou des fonds d'interface, utiliser `colorScheme`.
@immutable
class BrandColors extends ThemeExtension<BrandColors> {
  const BrandColors({
    required this.green,
    required this.gold,
    required this.blue,
    required this.red,
    required this.navy,
    required this.white,
  });

  static const BrandColors standard = BrandColors(
    green: _BrandSeeds.green,
    gold: _BrandSeeds.gold,
    blue: _BrandSeeds.blue,
    red: _BrandSeeds.red,
    navy: _BrandSeeds.navy,
    white: _BrandSeeds.white,
  );

  final Color green;
  final Color gold;
  final Color blue;
  final Color red;
  final Color navy;
  final Color white;

  /// Les cinq couleurs vives, pour les confettis et les orbites.
  List<Color> get festive => <Color>[green, gold, blue, red, white];

  @override
  BrandColors copyWith({
    Color? green,
    Color? gold,
    Color? blue,
    Color? red,
    Color? navy,
    Color? white,
  }) {
    return BrandColors(
      green: green ?? this.green,
      gold: gold ?? this.gold,
      blue: blue ?? this.blue,
      red: red ?? this.red,
      navy: navy ?? this.navy,
      white: white ?? this.white,
    );
  }

  @override
  BrandColors lerp(ThemeExtension<BrandColors>? other, double t) => this;
}

extension BrandColorsContext on BuildContext {
  BrandColors get brand =>
      Theme.of(this).extension<BrandColors>() ?? BrandColors.standard;
}

abstract final class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    // Le vert pilote le schéma ; or et bleu sont dérivés de leur propre graine
    // pour garder un contraste correct dans les deux modes.
    final ColorScheme base = ColorScheme.fromSeed(
      seedColor: _BrandSeeds.green,
      brightness: brightness,
    );
    final ColorScheme gold = ColorScheme.fromSeed(
      seedColor: _BrandSeeds.gold,
      brightness: brightness,
    );
    final ColorScheme red = ColorScheme.fromSeed(
      seedColor: _BrandSeeds.red,
      brightness: brightness,
    );
    // Fonds teintés de bleu marine (Royaume-Uni), surtout visibles en sombre.
    final ColorScheme navy = ColorScheme.fromSeed(
      seedColor: _BrandSeeds.navy,
      brightness: brightness,
    );
    final ColorScheme scheme = base.copyWith(
      secondary: gold.primary,
      onSecondary: gold.onPrimary,
      secondaryContainer: gold.primaryContainer,
      onSecondaryContainer: gold.onPrimaryContainer,
      tertiary: red.primary,
      onTertiary: red.onPrimary,
      tertiaryContainer: red.primaryContainer,
      onTertiaryContainer: red.onPrimaryContainer,
      surface: navy.surface,
      surfaceContainerLowest: navy.surfaceContainerLowest,
      surfaceContainerLow: navy.surfaceContainerLow,
      surfaceContainer: navy.surfaceContainer,
      surfaceContainerHigh: navy.surfaceContainerHigh,
      surfaceContainerHighest: navy.surfaceContainerHighest,
      inverseSurface: navy.inverseSurface,
      onInverseSurface: navy.onInverseSurface,
    );

    final ThemeData theme = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Roboto',
      visualDensity: VisualDensity.standard,
      extensions: [
        StatusColors.fromBrightness(brightness),
        BrandColors.standard,
      ],
    );

    const BorderRadius radius = BorderRadius.all(Radius.circular(14));
    return theme.copyWith(
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      cardTheme: const CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: radius),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest,
        border: const OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: scheme.error),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: const RoundedRectangleBorder(borderRadius: radius),
          textStyle: theme.textTheme.titleMedium,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: const RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      // Piste neutre : une barre à 0 % ne doit pas paraître pleine.
      progressIndicatorTheme: ProgressIndicatorThemeData(
        linearTrackColor: scheme.surfaceContainerHighest,
        circularTrackColor: scheme.surfaceContainerHighest,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.iOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }
}
