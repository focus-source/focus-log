import 'package:material_ui/material_ui.dart';

/// Semantic earth-tone design tokens shared across Warm Parchment (Light)
/// and Warm Loam (Dark) modes, matching docs/design/DESIGN.md.
@immutable
class FocusLogPalette extends ThemeExtension<FocusLogPalette> {
  const FocusLogPalette({
    required this.canvas,
    required this.surface,
    required this.recessed,
    required this.borderHairline,
    required this.borderStrong,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.inkMuted,
    required this.moss,
    required this.mossOn,
    required this.mossContainer,
    required this.mossOnContainer,
    required this.terracotta,
    required this.terracottaOn,
    required this.terracottaContainer,
    required this.terracottaOnContainer,
    required this.olive,
    required this.oliveOn,
    required this.oliveContainer,
    required this.oliveOnContainer,
    required this.rust,
  });

  final Color canvas;
  final Color surface;
  final Color recessed;
  final Color borderHairline;
  final Color borderStrong;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color inkMuted;

  final Color moss;
  final Color mossOn;
  final Color mossContainer;
  final Color mossOnContainer;

  final Color terracotta;
  final Color terracottaOn;
  final Color terracottaContainer;
  final Color terracottaOnContainer;

  final Color olive;
  final Color oliveOn;
  final Color oliveContainer;
  final Color oliveOnContainer;

  final Color rust;

  static const FocusLogPalette light = FocusLogPalette(
    canvas: Color(0xFFF8F5EE),
    surface: Color(0xFFFFFDFA),
    recessed: Color(0xFFEFE9DD),
    borderHairline: Color(0xFFDBD2C3),
    borderStrong: Color(0xFFC8BCAA),
    inkPrimary: Color(0xFF1C1915),
    inkSecondary: Color(0xFF4E473E),
    inkMuted: Color(0xFF635B50),
    moss: Color(0xFF1F4A3F),
    mossOn: Color(0xFFFFFDFA),
    mossContainer: Color(0xFFE2EFEA),
    mossOnContainer: Color(0xFF17382F),
    terracotta: Color(0xFF9B4620),
    terracottaOn: Color(0xFFFFFDFA),
    terracottaContainer: Color(0xFFF8E8DF),
    terracottaOnContainer: Color(0xFF783416),
    olive: Color(0xFF3B5934),
    oliveOn: Color(0xFFFFFDFA),
    oliveContainer: Color(0xFFE6EFE2),
    oliveOnContainer: Color(0xFF294024),
    rust: Color(0xFF9B2C2C),
  );

  static const FocusLogPalette dark = FocusLogPalette(
    canvas: Color(0xFF151311),
    surface: Color(0xFF1F1C18),
    recessed: Color(0xFF2A2520),
    borderHairline: Color(0xFF3D362F),
    borderStrong: Color(0xFF544B41),
    inkPrimary: Color(0xFFF3EDE2),
    inkSecondary: Color(0xFFC4BBB0),
    inkMuted: Color(0xFF9C9286),
    moss: Color(0xFF74B8A1),
    mossOn: Color(0xFF0F241E),
    mossContainer: Color(0xFF1C332C),
    mossOnContainer: Color(0xFFC9E8DC),
    terracotta: Color(0xFFE69166),
    terracottaOn: Color(0xFF261107),
    terracottaContainer: Color(0xFF3A2218),
    terracottaOnContainer: Color(0xFFFAD6C3),
    olive: Color(0xFF8FBC83),
    oliveOn: Color(0xFF142111),
    oliveContainer: Color(0xFF20301D),
    oliveOnContainer: Color(0xFFD4E8CE),
    rust: Color(0xFFE57373),
  );

  static FocusLogPalette of(BuildContext context) {
    return Theme.of(context).extension<FocusLogPalette>() ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }

  @override
  FocusLogPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? recessed,
    Color? borderHairline,
    Color? borderStrong,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? inkMuted,
    Color? moss,
    Color? mossOn,
    Color? mossContainer,
    Color? mossOnContainer,
    Color? terracotta,
    Color? terracottaOn,
    Color? terracottaContainer,
    Color? terracottaOnContainer,
    Color? olive,
    Color? oliveOn,
    Color? oliveContainer,
    Color? oliveOnContainer,
    Color? rust,
  }) {
    return FocusLogPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      recessed: recessed ?? this.recessed,
      borderHairline: borderHairline ?? this.borderHairline,
      borderStrong: borderStrong ?? this.borderStrong,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
      moss: moss ?? this.moss,
      mossOn: mossOn ?? this.mossOn,
      mossContainer: mossContainer ?? this.mossContainer,
      mossOnContainer: mossOnContainer ?? this.mossOnContainer,
      terracotta: terracotta ?? this.terracotta,
      terracottaOn: terracottaOn ?? this.terracottaOn,
      terracottaContainer: terracottaContainer ?? this.terracottaContainer,
      terracottaOnContainer:
          terracottaOnContainer ?? this.terracottaOnContainer,
      olive: olive ?? this.olive,
      oliveOn: oliveOn ?? this.oliveOn,
      oliveContainer: oliveContainer ?? this.oliveContainer,
      oliveOnContainer: oliveOnContainer ?? this.oliveOnContainer,
      rust: rust ?? this.rust,
    );
  }

  @override
  FocusLogPalette lerp(ThemeExtension<FocusLogPalette>? other, double t) {
    if (other is! FocusLogPalette) {
      return this;
    }
    return FocusLogPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      recessed: Color.lerp(recessed, other.recessed, t)!,
      borderHairline: Color.lerp(borderHairline, other.borderHairline, t)!,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      moss: Color.lerp(moss, other.moss, t)!,
      mossOn: Color.lerp(mossOn, other.mossOn, t)!,
      mossContainer: Color.lerp(mossContainer, other.mossContainer, t)!,
      mossOnContainer: Color.lerp(mossOnContainer, other.mossOnContainer, t)!,
      terracotta: Color.lerp(terracotta, other.terracotta, t)!,
      terracottaOn: Color.lerp(terracottaOn, other.terracottaOn, t)!,
      terracottaContainer:
          Color.lerp(terracottaContainer, other.terracottaContainer, t)!,
      terracottaOnContainer:
          Color.lerp(terracottaOnContainer, other.terracottaOnContainer, t)!,
      olive: Color.lerp(olive, other.olive, t)!,
      oliveOn: Color.lerp(oliveOn, other.oliveOn, t)!,
      oliveContainer: Color.lerp(oliveContainer, other.oliveContainer, t)!,
      oliveOnContainer:
          Color.lerp(oliveOnContainer, other.oliveOnContainer, t)!,
      rust: Color.lerp(rust, other.rust, t)!,
    );
  }
}

/// Manages active Light ("Warm Parchment"), Dark ("Warm Loam"), or System mode.
class FocusLogThemeController extends ChangeNotifier {
  FocusLogThemeController([ThemeMode initial = ThemeMode.system])
    : _mode = initial;

  ThemeMode _mode;
  ThemeMode get mode => _mode;

  void setThemeMode(ThemeMode next) {
    if (_mode == next) {
      return;
    }
    _mode = next;
    notifyListeners();
  }
}

final class FocusLogTheme {
  FocusLogTheme._();

  static const Color focusMoss = Color(0xFF1F4A3F);
  static const Color shieldTerracotta = Color(0xFF9B4620);
  static const Color restorativeOlive = Color(0xFF3B5934);

  static const List<FontFeature> tabularFigures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  static ThemeData light() => _build(FocusLogPalette.light, Brightness.light);

  static ThemeData dark() => _build(FocusLogPalette.dark, Brightness.dark);

  static ThemeData _build(FocusLogPalette p, Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final scheme = ColorScheme(
      brightness: brightness,
      primary: p.moss,
      onPrimary: p.mossOn,
      primaryContainer: p.mossContainer,
      onPrimaryContainer: p.mossOnContainer,
      secondary: p.olive,
      onSecondary: p.oliveOn,
      secondaryContainer: p.oliveContainer,
      onSecondaryContainer: p.oliveOnContainer,
      tertiary: p.terracotta,
      onTertiary: p.terracottaOn,
      tertiaryContainer: p.terracottaContainer,
      onTertiaryContainer: p.terracottaOnContainer,
      error: p.rust,
      onError: isDark ? const Color(0xFF290B0B) : const Color(0xFFFFFDFA),
      errorContainer:
          isDark ? const Color(0xFF3B1C1C) : const Color(0xFFFBE9E9),
      onErrorContainer: isDark ? const Color(0xFFFAD4D4) : p.rust,
      surface: p.surface,
      onSurface: p.inkPrimary,
      surfaceContainerHighest: p.recessed,
      onSurfaceVariant: p.inkSecondary,
      outline: p.borderStrong,
      outlineVariant: p.borderHairline,
      shadow: Colors.black,
      scrim: Colors.black54,
      inverseSurface: p.inkPrimary,
      onInverseSurface: p.surface,
      inversePrimary: isDark ? FocusLogPalette.light.moss : FocusLogPalette.dark.moss,
    );

    final baseText = isDark
        ? Typography.material2021().white
        : Typography.material2021().black;

    final textTheme = baseText
        .apply(
          bodyColor: p.inkPrimary,
          displayColor: p.inkPrimary,
        )
        .copyWith(
          displayLarge: baseText.displayLarge?.copyWith(
            fontSize: 52,
            fontWeight: FontWeight.w600,
            letterSpacing: -1.5,
            fontFeatures: tabularFigures,
            color: p.inkPrimary,
          ),
          displayMedium: baseText.displayMedium?.copyWith(
            fontSize: 42,
            fontWeight: FontWeight.w600,
            letterSpacing: -1.0,
            fontFeatures: tabularFigures,
            color: p.inkPrimary,
          ),
          headlineSmall: baseText.headlineSmall?.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.3,
            height: 1.25,
            color: p.inkPrimary,
          ),
          titleMedium: baseText.titleMedium?.copyWith(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
            color: p.inkPrimary,
          ),
          titleSmall: baseText.titleSmall?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: p.inkPrimary,
          ),
          bodyLarge: baseText.bodyLarge?.copyWith(
            fontSize: 15,
            height: 1.5,
            color: p.inkPrimary,
          ),
          bodyMedium: baseText.bodyMedium?.copyWith(
            fontSize: 14,
            height: 1.5,
            color: p.inkSecondary,
          ),
          bodySmall: baseText.bodySmall?.copyWith(
            fontSize: 12.5,
            height: 1.45,
            color: p.inkMuted,
          ),
          labelLarge: baseText.labelLarge?.copyWith(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.canvas,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.canvas,
        foregroundColor: p.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall?.copyWith(fontSize: 20),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: p.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: p.borderHairline, width: 1),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.recessed,
        labelStyle: TextStyle(color: p.inkSecondary),
        hintStyle: TextStyle(color: p.inkMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.borderHairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.borderHairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: p.moss, width: 1.8),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: p.recessed,
        selectedColor: p.mossContainer,
        labelStyle: TextStyle(
          color: p.inkPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: TextStyle(
          color: p.mossOnContainer,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(color: p.borderHairline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 50),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          side: BorderSide(color: p.borderStrong),
          foregroundColor: p.inkPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 44),
          foregroundColor: p.moss,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        elevation: 0,
        indicatorColor: p.mossContainer,
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
          (Set<WidgetState> states) => TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? p.mossOnContainer
                : p.inkSecondary,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
          (Set<WidgetState> states) => IconThemeData(
            color: states.contains(WidgetState.selected)
                ? p.mossOnContainer
                : p.inkSecondary,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: p.borderHairline,
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.moss,
        linearTrackColor: p.recessed,
      ),
    );
  }
}
