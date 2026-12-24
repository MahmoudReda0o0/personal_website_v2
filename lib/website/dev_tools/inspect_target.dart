import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/website/dev_tools/dev_mode_provider.dart';
import 'package:mivo/website/dev_tools/inspect_catalog.dart';
import 'package:mivo/website/open_link.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// Wraps a part of the page so Inspect mode can outline it with its widget
/// name; tapping it then explains how it's built instead of using it.
///
/// The child always stays in the same place in the tree, so turning the
/// inspector on or off never resets its state (chat, games).
class InspectTarget extends StatefulWidget {
  const InspectTarget({super.key, required this.info, required this.child});

  final InspectInfo info;
  final Widget child;

  @override
  State<InspectTarget> createState() => _InspectTargetState();
}

class _InspectTargetState extends State<InspectTarget> {
  bool _hover = false;

  bool _inspecting(BuildContext context) {
    try {
      return context.select<DevModeProvider, bool>((d) => d.inspecting);
    } on ProviderNotFoundException {
      return false; // Used outside the website screen: plain child.
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final inspecting = _inspecting(context);
    if (!inspecting && _hover) _hover = false;

    return MouseRegion(
      cursor: inspecting ? SystemMouseCursors.click : MouseCursor.defer,
      onEnter: (_) {
        if (inspecting) setState(() => _hover = true);
      },
      onExit: (_) {
        if (_hover) setState(() => _hover = false);
      },
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          widget.child,
          if (inspecting) ...[
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => showInspectSheet(context, widget.info),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 120),
                  decoration: BoxDecoration(
                    color: c.code.withValues(alpha: _hover ? 0.16 : 0.05),
                    border: Border.all(
                      color: c.code,
                      width: _hover ? 2 : 1,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  color: c.code,
                  child: Text(
                    widget.info.widget,
                    textDirection: TextDirection.ltr,
                    style: MivoText.code.copyWith(
                      fontSize: 11,
                      height: 16 / 11,
                      color: c.ground,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bottom sheet: widget name, file, what it does, and a link to the code.
Future<void> showInspectSheet(BuildContext context, InspectInfo info) {
  final lang = SiteLanguage.of(context).lang;
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 560),
    // The sheet opens above the page, so it needs the page's language.
    builder: (context) => SiteLanguage(
      lang: lang,
      child: _InspectSheet(info: info, lang: lang),
    ),
  );
}

class _InspectSheet extends StatelessWidget {
  const _InspectSheet({required this.info, required this.lang});

  final InspectInfo info;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          MivoSpace.s6,
          0,
          MivoSpace.s6,
          MivoSpace.s6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              info.widget,
              textDirection: TextDirection.ltr,
              style: MivoText.code.copyWith(
                fontSize: 18,
                height: 26 / 18,
                color: c.code,
              ),
            ),
            Text(
              info.file,
              textDirection: TextDirection.ltr,
              style: MivoText.code.copyWith(fontSize: 12, color: c.inkMuted),
            ),
            const SizedBox(height: MivoSpace.s4),
            MivoParagraph(info.describe(lang), style: MivoText.body),
            if (info.tags.isNotEmpty) ...[
              const SizedBox(height: MivoSpace.s4),
              Wrap(
                spacing: MivoSpace.s2,
                runSpacing: MivoSpace.s2,
                children: [
                  for (final tag in info.tags)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: MivoSpace.s2,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: MivoRadius.xsAll,
                        border: Border.all(color: c.line),
                      ),
                      child: Text(
                        tag,
                        textDirection: TextDirection.ltr,
                        style: MivoText.code.copyWith(
                          fontSize: 12,
                          color: c.inkMuted,
                        ),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: MivoSpace.s6),
            SizedBox(
              width: double.infinity,
              child: MivoButton(
                label: lang == 'ar' ? 'شوف الكود على GitHub' : 'View source on GitHub',
                icon: Icons.code_rounded,
                variant: MivoButtonVariant.secondary,
                onPressed: () => openLink(info.sourceUrl),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
