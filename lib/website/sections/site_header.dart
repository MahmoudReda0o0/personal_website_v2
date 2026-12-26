import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/website/site_copy.dart';

/// Top bar: the site's name as a path, links to the sections (wide screens
/// only) and the language switch.
class SiteHeader extends StatelessWidget {
  const SiteHeader({
    super.key,
    required this.onAsk,
    required this.onWork,
    required this.onPlay,
    required this.onSwitchLanguage,
  });

  final VoidCallback onAsk, onPlay, onSwitchLanguage;

  /// Null hides the link, when there are no projects to show.
  final VoidCallback? onWork;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final compact = MivoLayout.isCompact(width);

    return Container(
      height: compact ? 56 : 64,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: c.line)),
      ),
      padding: EdgeInsets.symmetric(horizontal: MivoLayout.gutter(width)),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: MivoLayout.contentMax),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text.rich(
                    TextSpan(
                      text: 'mivo',
                      children: [
                        TextSpan(
                          text: ' / mahmoud-reda',
                          style: TextStyle(color: c.inkMuted),
                        ),
                      ],
                    ),
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MivoText.code.copyWith(color: c.ink),
                  ),
                ),
              ),
              if (!compact) ...[
                _NavLink(label: copy.navAsk, onPressed: onAsk),
                if (onWork case final onWork?)
                  _NavLink(label: copy.navWork, onPressed: onWork),
                _NavLink(label: copy.navPlay, onPressed: onPlay),
                const SizedBox(width: MivoSpace.s2),
              ],
              Tooltip(
                message: copy.languageButtonHint,
                child: OutlinedButton(
                  onPressed: onSwitchLanguage,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(44, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    textStyle: copy.isArabic
                        ? MivoText.code.copyWith(fontSize: 13)
                        : MivoText.body.copyWith(fontSize: 15),
                  ),
                  child: Text(copy.languageButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: MivoSpace.s3),
        textStyle: MivoText.small,
      ),
      child: Text(label),
    );
  }
}
