import 'package:material_ui/material_ui.dart';

/// Semantic container colors for count line item status.
@immutable
class CountStatusColors extends ThemeExtension<CountStatusColors> {
  const CountStatusColors({
    required this.matchedContainer,
    required this.onMatchedContainer,
    required this.overContainer,
    required this.onOverContainer,
  });

  final Color matchedContainer;
  final Color onMatchedContainer;
  final Color overContainer;
  final Color onOverContainer;

  static const light = CountStatusColors(
    matchedContainer: Color(0xFFD8F3DC),
    onMatchedContainer: Color(0xFF0B3D1A),
    overContainer: Color(0xFFFFD6D6),
    onOverContainer: Color(0xFF5C0A0D),
  );

  static const dark = CountStatusColors(
    matchedContainer: Color(0xFF1F4D2B),
    onMatchedContainer: Color(0xFFC3EFCB),
    overContainer: Color(0xFF6B1A1E),
    onOverContainer: Color(0xFFFFDAD8),
  );

  @override
  CountStatusColors copyWith({
    Color? matchedContainer,
    Color? onMatchedContainer,
    Color? overContainer,
    Color? onOverContainer,
  }) {
    return CountStatusColors(
      matchedContainer: matchedContainer ?? this.matchedContainer,
      onMatchedContainer: onMatchedContainer ?? this.onMatchedContainer,
      overContainer: overContainer ?? this.overContainer,
      onOverContainer: onOverContainer ?? this.onOverContainer,
    );
  }

  @override
  CountStatusColors lerp(CountStatusColors? other, double t) {
    if (other == null) return this;
    return CountStatusColors(
      matchedContainer: Color.lerp(
        matchedContainer,
        other.matchedContainer,
        t,
      )!,
      onMatchedContainer: Color.lerp(
        onMatchedContainer,
        other.onMatchedContainer,
        t,
      )!,
      overContainer: Color.lerp(overContainer, other.overContainer, t)!,
      onOverContainer: Color.lerp(onOverContainer, other.onOverContainer, t)!,
    );
  }
}

abstract final class AppTheme {
  static const Color seedColor = Color(0xFF9E0B0F);
  static const String fontFamily = 'Roboto';

  static ThemeData light({ColorScheme? colorScheme}) =>
      _build(Brightness.light, CountStatusColors.light, colorScheme);

  static ThemeData dark({ColorScheme? colorScheme}) =>
      _build(Brightness.dark, CountStatusColors.dark, colorScheme);

  static ThemeData _build(
    Brightness brightness,
    CountStatusColors status,
    ColorScheme? dynamicScheme,
  ) {
    final colorScheme =
        dynamicScheme ??
        ColorScheme.fromSeed(seedColor: seedColor, brightness: brightness);

    final pillBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(28),
      borderSide: BorderSide(color: colorScheme.outline),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: fontFamily,
      extensions: [status],
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 16,
        ),
        border: pillBorder,
        enabledBorder: pillBorder,
        focusedBorder: pillBorder.copyWith(
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
        errorBorder: pillBorder.copyWith(
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: pillBorder.copyWith(
          borderSide: BorderSide(color: colorScheme.error, width: 2),
        ),
        disabledBorder: pillBorder.copyWith(
          borderSide: BorderSide(
            color: colorScheme.onSurface.withValues(alpha: 0.12),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: TextStyle(color: colorScheme.onInverseSurface),
        actionTextColor: colorScheme.inversePrimary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    );
  }
}

extension CountStatusColorsX on BuildContext {
  CountStatusColors get countStatusColors =>
      Theme.of(this).extension<CountStatusColors>()!;
}
