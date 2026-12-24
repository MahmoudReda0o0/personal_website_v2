import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/website/open_link.dart';
import 'package:mivo/website/site_content.dart';
import 'package:mivo/website/site_copy.dart';

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: MivoSpace.s6,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: MivoSpace.s2,
          children: [
            MivoParagraph(
              copy.builtWith,
              style: MivoText.small,
              color: c.inkMuted,
            ),
            Semantics(
              link: true,
              child: TextButton(
                onPressed: () => openLink(SiteContent.repoUrl),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  foregroundColor: c.accentInk,
                  textStyle: MivoText.small.copyWith(
                    decoration: TextDecoration.underline,
                    decorationColor: c.accentInk,
                  ),
                ),
                child: Text(copy.sourceOnGitHub),
              ),
            ),
          ],
        ),
        Text(
          '© ${DateTime.now().year} Mahmoud Reda',
          textDirection: TextDirection.ltr,
          style: MivoText.code.copyWith(fontSize: 13, color: c.inkMuted),
        ),
      ],
    );
  }
}
