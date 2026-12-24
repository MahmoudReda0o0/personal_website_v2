import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/feature/provider/ai_provider.dart';
import 'package:mivo/website/sections/site_section.dart';
import 'package:mivo/website/site_content.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// Projects as rows between hairlines, not cards. "Ask about it" sends the
/// question to Mivo.
class WorkSection extends StatelessWidget {
  const WorkSection({super.key, required this.onAsk});

  final ValueChanged<String> onAsk;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final busy = context.select((MivoAiProvider ai) => ai.isLoading);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(label: 'selected work', title: copy.workTitle),
        const SizedBox(height: MivoSpace.s6),
        Divider(color: c.line),
        for (final project in SiteContent.projects) ...[
          _WorkRow(
            project: project,
            onAsk: busy
                ? null
                : () => onAsk(
                    copy.askAbout(project.name(arabic: copy.isArabic)),
                  ),
          ),
          Divider(color: c.line),
        ],
      ],
    );
  }
}

class _WorkRow extends StatelessWidget {
  const _WorkRow({required this.project, required this.onAsk});

  final Project project;
  final VoidCallback? onAsk;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final projectName = project.name(arabic: copy.isArabic);

    final name = Semantics(
      header: true,
      child: Text(
        projectName,
        style: MivoText.body.copyWith(
          color: c.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    final about = MivoParagraph(
      project.about(arabic: copy.isArabic),
      style: MivoText.body.copyWith(fontSize: 15, height: 24 / 15),
      color: c.inkMuted,
    );
    final stack = Text(
      project.stack,
      textDirection: TextDirection.ltr,
      style: MivoText.code.copyWith(
        fontSize: 13,
        height: 20 / 13,
        color: c.code,
      ),
    );
    final ask = Semantics(
      // Tells the three identical buttons apart for screen readers.
      hint: projectName,
      child: MivoChip(
        label: copy.askAboutIt,
        onPressed: onAsk,
        showPrompt: false,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < MivoLayout.compactBreakpoint) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: MivoSpace.s4),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: MivoSpace.s1,
                    children: [name, about, stack],
                  ),
                ),
                const SizedBox(width: MivoSpace.s4),
                ask,
              ],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 20),
          child: Row(
            children: [
              SizedBox(width: 168, child: name),
              Expanded(child: about),
              const SizedBox(width: MivoSpace.s8),
              SizedBox(
                width: 208,
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: stack,
                ),
              ),
              const SizedBox(width: MivoSpace.s8),
              ask,
            ],
          ),
        );
      },
    );
  }
}
