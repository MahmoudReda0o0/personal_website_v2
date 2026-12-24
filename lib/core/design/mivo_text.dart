import 'package:flutter/painting.dart';

/// Type styles of the Mivo design system (sizes, weights, line heights).
///
/// They carry no colour: the theme's text colour applies, or pass one with
/// `copyWith(color: …)`. Latin text is IBM Plex Sans; Arabic glyphs fall back
/// to IBM Plex Sans Arabic automatically. Use [bodyAr] for whole Arabic
/// paragraphs, because Arabic needs a larger size and looser lines.
class MivoText {
  MivoText._();

  static const String sans = 'IBMPlexSans';
  static const String arabic = 'IBMPlexSansArabic';
  static const String mono = 'JetBrainsMono';

  static const List<String> _sansFallback = [arabic];
  static const List<String> _arabicFallback = [sans];

  /// The name in the hero, once per page.
  static const TextStyle display = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: _sansFallback,
    fontSize: 56,
    height: 60 / 56,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.02 * 56,
  );

  /// [display] under the compact breakpoint.
  static const TextStyle displayCompact = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: _sansFallback,
    fontSize: 36,
    height: 40 / 36,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.02 * 36,
  );

  /// Section headings.
  static const TextStyle title = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: _sansFallback,
    fontSize: 22,
    height: 30 / 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.01 * 22,
  );

  /// The one-line intro under the name.
  static const TextStyle lead = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: _sansFallback,
    fontSize: 18,
    height: 28 / 18,
    fontWeight: FontWeight.w400,
  );

  /// Mivo's answers and everything else.
  static const TextStyle body = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: _sansFallback,
    fontSize: 16,
    height: 26 / 16,
    fontWeight: FontWeight.w400,
  );

  /// Body copy in Arabic.
  static const TextStyle bodyAr = TextStyle(
    fontFamily: arabic,
    fontFamilyFallback: _arabicFallback,
    fontSize: 17,
    height: 30 / 17,
    fontWeight: FontWeight.w400,
  );

  /// Chips, captions, meta lines.
  static const TextStyle small = TextStyle(
    fontFamily: sans,
    fontFamilyFallback: _sansFallback,
    fontSize: 14,
    height: 22 / 14,
    fontWeight: FontWeight.w400,
  );

  /// Identifiers, the dev bar, links row, score line.
  static const TextStyle code = TextStyle(
    fontFamily: mono,
    fontSize: 14,
    height: 22 / 14,
    fontWeight: FontWeight.w400,
  );

  /// Section eyebrows and speaker labels. Write the text in upper case.
  static const TextStyle label = TextStyle(
    fontFamily: mono,
    fontSize: 12,
    height: 16 / 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.06 * 12,
  );
}
