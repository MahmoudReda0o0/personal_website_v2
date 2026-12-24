import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';

/// Centres a section on the page grid: 1120px at most, with the side gutter
/// for the current width.
class SiteSection extends StatelessWidget {
  const SiteSection({
    super.key,
    required this.child,
    this.top = 0,
    this.bottom,
  });

  final Widget child;
  final double top;

  /// Defaults to the gap between sections.
  final double? bottom;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final gutter = MivoLayout.gutter(width);
    final gap = MivoLayout.isCompact(width) ? MivoSpace.s12 : MivoSpace.s16;

    return Padding(
      padding: EdgeInsets.fromLTRB(gutter, top, gutter, bottom ?? gap),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: MivoLayout.contentMax),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}

/// The `// label` eyebrow and the heading every section starts with.
class SectionHeading extends StatelessWidget {
  const SectionHeading({super.key, required this.label, required this.title});

  /// English on both pages; reads as a code comment.
  final String label;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(label),
        const SizedBox(height: MivoSpace.s3),
        Semantics(
          header: true,
          child: MivoParagraph(title, style: MivoText.title),
        ),
      ],
    );
  }
}
