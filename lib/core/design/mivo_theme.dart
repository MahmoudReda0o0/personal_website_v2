import 'package:flutter/material.dart';

import 'mivo_colors.dart';
import 'mivo_text.dart';
import 'mivo_tokens.dart';

/// ThemeData for the website, built only from the Mivo tokens.
///
/// Material widgets (TextField, FilledButton, OutlinedButton…) pick the
/// system up from here; custom widgets read `context.mivoColors` and
/// [MivoText] directly.
class MivoTheme {
  MivoTheme._();

  static final ThemeData dark = _build(MivoColors.dark, Brightness.dark);
  static final ThemeData light = _build(MivoColors.light, Brightness.light);

  /// The theme for a brightness, e.g. when hot reload flips it.
  static ThemeData of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  static ThemeData _build(MivoColors c, Brightness brightness) {
    final scheme = ColorScheme(
      brightness: brightness,
      primary: c.accent,
      onPrimary: c.onAccent,
      secondary: c.code,
      onSecondary: c.ground,
      error: c.danger,
      onError: c.ground,
      surface: c.surface,
      onSurface: c.ink,
      onSurfaceVariant: c.inkMuted,
      surfaceContainerHighest: c.surfaceRaised,
      outline: c.lineControl,
      outlineVariant: c.line,
    );

    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: MivoRadius.smAll,
          borderSide: BorderSide(color: color, width: width),
        );

    const buttonShape = RoundedRectangleBorder(borderRadius: MivoRadius.smAll);
    const buttonSize = Size(MivoLayout.tapTarget, MivoLayout.tapTarget);
    const buttonPadding = EdgeInsets.symmetric(horizontal: MivoSpace.s4);
    final buttonText = MivoText.body.copyWith(
      fontSize: 15,
      fontWeight: FontWeight.w500,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: c.ground,
      fontFamily: MivoText.sans,
      textTheme: TextTheme(
        displayLarge: MivoText.display,
        displaySmall: MivoText.displayCompact,
        titleLarge: MivoText.title,
        bodyLarge: MivoText.lead,
        bodyMedium: MivoText.body,
        bodySmall: MivoText.small,
        labelSmall: MivoText.label,
      ).apply(bodyColor: c.ink, displayColor: c.ink),
      dividerTheme: DividerThemeData(color: c.line, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.surface,
        hintStyle: MivoText.body.copyWith(color: c.inkMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: MivoSpace.s4,
          vertical: MivoSpace.s3,
        ),
        border: border(c.lineControl),
        enabledBorder: border(c.lineControl),
        focusedBorder: border(c.accentInk),
        errorBorder: border(c.danger),
        focusedErrorBorder: border(c.danger, 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: c.onAccent,
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
          elevation: 0,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.ink,
          side: BorderSide(color: c.lineControl),
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.ink,
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: buttonText,
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: c.accentInk,
        selectionColor: c.accent.withValues(alpha: 0.35),
        selectionHandleColor: c.accentInk,
      ),
      focusColor: c.accentWash,
      hoverColor: c.surfaceRaised,
      splashFactory: NoSplash.splashFactory,
      extensions: <ThemeExtension<dynamic>>[c],
    );
  }
}
