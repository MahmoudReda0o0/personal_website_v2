import 'package:flutter/widgets.dart';

/// Spacing, radius and layout tokens of the Mivo design system.
/// Plain logical pixels: the website never scales them with ScreenUtil.
class MivoSpace {
  MivoSpace._();

  static const double s1 = 4; // icon to label
  static const double s2 = 8; // between chips
  static const double s3 = 12; // chip / small button padding
  static const double s4 = 16; // field padding, phone gutter
  static const double s6 = 24; // between conversation turns
  static const double s8 = 32; // desktop gutter, heading to content
  static const double s12 = 48; // between sections on phones
  static const double s16 = 64; // between sections on desktop
}

class MivoRadius {
  MivoRadius._();

  static const double xs = 4; // kbd hints, board cells
  static const double sm = 6; // inputs, chips, buttons
  static const double md = 10; // panels: games, dev bar
  static const double full = 999; // the avatar only

  static const BorderRadius xsAll = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
}

class MivoLayout {
  MivoLayout._();

  /// Max width of the page grid.
  static const double contentMax = 1120;

  /// Max width of the ask box, the conversation and any paragraph.
  static const double readingMax = 680;

  /// Below this width the page is one column.
  static const double compactBreakpoint = 760;

  /// Minimum height of anything tappable.
  static const double tapTarget = 44;

  static bool isCompact(double width) => width < compactBreakpoint;

  /// Side gutter for a given viewport width.
  static double gutter(double width) =>
      isCompact(width) ? MivoSpace.s4 : MivoSpace.s8;
}

class MivoShadow {
  MivoShadow._();

  /// Only the floating dev bar has a shadow.
  static List<BoxShadow> float(Brightness brightness) => [
    BoxShadow(
      color: brightness == Brightness.dark
          ? const Color(0x73000000) // black at 45%
          : const Color(0x1F1B1A17), // ink at 12%
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];
}
