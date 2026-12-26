import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/model/project.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/feature/provider/ai_provider.dart';
import 'package:mivo/feature/provider/app_provider.dart';
import 'package:mivo/website/sections/external_link.dart';
import 'package:mivo/website/sections/site_section.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// Projects as rows between hairlines, not cards, in the order set in the
/// admin app. "Ask about it" sends the question to Mivo.
class WorkSection extends StatelessWidget {
  const WorkSection({super.key, required this.onAsk});

  final ValueChanged<String> onAsk;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final busy = context.select((MivoAiProvider ai) => ai.isLoading);
    final projects = context.select((AppProvider app) => app.projects);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeading(label: 'selected work', title: copy.workTitle),
        const SizedBox(height: MivoSpace.s6),
        Divider(color: c.line),
        if (projects == null)
          const _LoadingRows()
        else
          for (final project in projects) ...[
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
    final aboutText = project.about(arabic: copy.isArabic);

    final name = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: MivoParagraph(
            projectName,
            style: MivoText.body.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        if (project.inProgress)
          Text(
            copy.inProgress,
            style: MivoText.small.copyWith(color: c.inkMuted),
          ),
      ],
    );
    final links = {
      'GitHub': ?project.githubUrl,
      'App Store': ?project.appStoreUrl,
      'Google Play': ?project.playStoreUrl,
      'Website': ?project.websiteUrl,
    };
    final about = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (aboutText.isNotEmpty)
          MivoParagraph(
            aboutText,
            style: MivoText.body.copyWith(fontSize: 15, height: 24 / 15),
            color: c.inkMuted,
          ),
        if (links.isNotEmpty)
          Wrap(
            spacing: MivoSpace.s4,
            children: [
              for (final MapEntry(key: label, value: url) in links.entries)
                Semantics(
                  hint: projectName,
                  child: ExternalLink(label: label, url: url),
                ),
            ],
          ),
      ],
    );
    final stack = Text(
      project.stackLine,
      textDirection: TextDirection.ltr,
      style: MivoText.code.copyWith(
        fontSize: 13,
        height: 20 / 13,
        color: c.code,
      ),
    );
    final ask = Semantics(
      // Tells the identical buttons apart for screen readers.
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
                    children: [name, stack, about],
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
              const SizedBox(width: MivoSpace.s6),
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

/// Holds the place of the rows on a first visit, so the page doesn't jump
/// much when they arrive.
class _LoadingRows extends StatelessWidget {
  const _LoadingRows();

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;

    Widget bar(double width) => Container(
      width: width,
      height: 12,
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        borderRadius: MivoRadius.xsAll,
      ),
    );

    return Semantics(
      label: SiteLanguage.of(context).loadingWork,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < 3; i++) ...[
            SizedBox(
              height: 84,
              child: Row(
                children: [
                  SizedBox(
                    width: 168,
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: bar(72),
                    ),
                  ),
                  const SizedBox(width: MivoSpace.s6),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: bar(220),
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: c.line),
          ],
        ],
      ),
    );
  }
}
