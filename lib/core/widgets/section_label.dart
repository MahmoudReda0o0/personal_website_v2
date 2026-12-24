import 'package:flutter/widgets.dart';

import '../design/mivo_colors.dart';
import '../design/mivo_text.dart';

/// A mono, uppercase eyebrow that names a section like a code comment:
/// `// ASK MIVO`. Put one above every section heading.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  /// Two or three words; shown in upper case.
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '// ',
            style: TextStyle(color: c.accentInk),
          ),
          TextSpan(text: text.toUpperCase()),
        ],
      ),
      // Reads as code, so it stays left-to-right on Arabic pages too.
      textDirection: TextDirection.ltr,
      style: MivoText.label.copyWith(color: c.inkMuted),
    );
  }
}
