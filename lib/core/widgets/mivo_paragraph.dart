import 'package:flutter/widgets.dart';

import '../design/mivo_colors.dart';
import '../design/mivo_text.dart';

/// Text that picks the right font, line height and direction for its own
/// script, so an English answer on the Arabic page (or the other way
/// round) still reads correctly.
class MivoParagraph extends StatelessWidget {
  const MivoParagraph(
    this.text, {
    super.key,
    required this.style,
    this.color,
    this.textAlign,
  });

  final String text;
  final TextStyle style;

  /// Defaults to `ink`.
  final Color? color;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: textAlign,
      textDirection: MivoText.directionOf(text),
      style: MivoText.forText(
        style,
        text,
      ).copyWith(color: color ?? context.mivoColors.ink),
    );
  }
}
