import 'package:flutter/material.dart';

/// Colour tokens of the Mivo design system.
///
/// Names and values match `tokens.json` in the design system artifact
/// (`ink-muted` there is [inkMuted] here). Read them in widgets with
/// `context.mivoColors`, never with a hard-coded `Color(0x…)`.
@immutable
class MivoColors extends ThemeExtension<MivoColors> {
  const MivoColors({
    required this.ground,
    required this.surface,
    required this.surfaceRaised,
    required this.line,
    required this.lineControl,
    required this.ink,
    required this.inkMuted,
    required this.accent,
    required this.onAccent,
    required this.accentInk,
    required this.accentWash,
    required this.code,
    required this.success,
    required this.danger,
  });

  /// Page background.
  final Color ground;

  /// Fields, the ask box, the games panel, the dev bar.
  final Color surface;

  /// Hover and pressed fill; board cells.
  final Color surfaceRaised;

  /// Decorative hairlines and dividers.
  final Color line;

  /// Borders of inputs, chips and secondary buttons (3:1 on surfaces).
  final Color lineControl;

  /// Primary text.
  final Color ink;

  /// Secondary text, labels, captions.
  final Color inkMuted;

  /// The one accent, as a fill (primary button, send, the visitor's X).
  final Color accent;

  /// Text and icons on [accent].
  final Color onAccent;

  /// The accent as text: links, prompt glyph, focus ring.
  final Color accentInk;

  /// Background of the visitor's question; selected chip.
  final Color accentWash;

  /// Identifiers in mono text (widget names, tech stacks).
  final Color code;

  /// Win / sent state. Always paired with a word.
  final Color success;

  /// Error text. Always paired with a word.
  final Color danger;

  static const MivoColors dark = MivoColors(
    ground: Color(0xFF111214),
    surface: Color(0xFF17191C),
    surfaceRaised: Color(0xFF1F2226),
    line: Color(0xFF2E3238),
    lineControl: Color(0xFF6E747D),
    ink: Color(0xFFECEAE6),
    inkMuted: Color(0xFFA39F98),
    accent: Color(0xFFF2B84B),
    onAccent: Color(0xFF1C1405),
    accentInk: Color(0xFFF2B84B),
    accentWash: Color(0xFF2A2417),
    code: Color(0xFF8CC8F2),
    success: Color(0xFF5CC98F),
    danger: Color(0xFFFF8A80),
  );

  static const MivoColors light = MivoColors(
    ground: Color(0xFFF7F5F1),
    surface: Color(0xFFFFFFFF),
    surfaceRaised: Color(0xFFEFECE6),
    line: Color(0xFFDDD8CF),
    lineControl: Color(0xFF8C867C),
    ink: Color(0xFF1B1A17),
    inkMuted: Color(0xFF5E5A53),
    accent: Color(0xFFF2B84B),
    onAccent: Color(0xFF1C1405),
    accentInk: Color(0xFF8A5600),
    accentWash: Color(0xFFFBEFD6),
    code: Color(0xFF0B5A92),
    success: Color(0xFF1B7A45),
    danger: Color(0xFFB83222),
  );

  @override
  MivoColors copyWith({
    Color? ground,
    Color? surface,
    Color? surfaceRaised,
    Color? line,
    Color? lineControl,
    Color? ink,
    Color? inkMuted,
    Color? accent,
    Color? onAccent,
    Color? accentInk,
    Color? accentWash,
    Color? code,
    Color? success,
    Color? danger,
  }) {
    return MivoColors(
      ground: ground ?? this.ground,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      line: line ?? this.line,
      lineControl: lineControl ?? this.lineControl,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentInk: accentInk ?? this.accentInk,
      accentWash: accentWash ?? this.accentWash,
      code: code ?? this.code,
      success: success ?? this.success,
      danger: danger ?? this.danger,
    );
  }

  /// Lets [AnimatedTheme] blend dark and light smoothly (the hot reload).
  @override
  MivoColors lerp(ThemeExtension<MivoColors>? other, double t) {
    if (other is! MivoColors) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return MivoColors(
      ground: mix(ground, other.ground),
      surface: mix(surface, other.surface),
      surfaceRaised: mix(surfaceRaised, other.surfaceRaised),
      line: mix(line, other.line),
      lineControl: mix(lineControl, other.lineControl),
      ink: mix(ink, other.ink),
      inkMuted: mix(inkMuted, other.inkMuted),
      accent: mix(accent, other.accent),
      onAccent: mix(onAccent, other.onAccent),
      accentInk: mix(accentInk, other.accentInk),
      accentWash: mix(accentWash, other.accentWash),
      code: mix(code, other.code),
      success: mix(success, other.success),
      danger: mix(danger, other.danger),
    );
  }
}

extension MivoColorsContext on BuildContext {
  /// The Mivo colours of the current theme.
  MivoColors get mivoColors =>
      Theme.of(this).extension<MivoColors>() ?? MivoColors.dark;
}
