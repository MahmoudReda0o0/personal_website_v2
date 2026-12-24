import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/model/custom_link.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/website/site_copy.dart';

/// Shown first when the visitor came from a personal link (?c=code): their
/// name, and the message Mahmoud wrote for them.
class GreetingCard extends StatelessWidget {
  const GreetingCard({super.key, required this.greeting});

  final LinkGreeting greeting;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);

    return Container(
      constraints: const BoxConstraints(maxWidth: 560),
      padding: const EdgeInsets.symmetric(
        horizontal: MivoSpace.s4,
        vertical: MivoSpace.s3,
      ),
      decoration: BoxDecoration(
        color: c.accentWash,
        borderRadius: MivoRadius.smAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            copy.greeting(greeting.name),
            style: MivoText.forText(
              MivoText.title,
              copy.greeting(''),
            ).copyWith(color: c.ink),
          ),
          if (greeting.description != null) ...[
            const SizedBox(height: MivoSpace.s1),
            MivoParagraph(greeting.description!, style: MivoText.body),
          ],
        ],
      ),
    );
  }
}
