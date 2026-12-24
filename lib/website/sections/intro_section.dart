import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/model/personal_info.dart';
import 'package:mivo/core/model/social_media.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/feature/provider/ai_provider.dart';
import 'package:mivo/feature/provider/app_provider.dart';
import 'package:mivo/website/open_link.dart';
import 'package:mivo/website/sections/github_activity_line.dart';
import 'package:mivo/website/sections/greeting_card.dart';
import 'package:mivo/website/site_content.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// Who Mahmoud is, in under five seconds, and how to reach him.
/// Always in this order: greeting (personal links), role, name, one
/// sentence, links, actions.
class IntroSection extends StatelessWidget {
  const IntroSection({super.key, required this.onAsk});

  final VoidCallback onAsk;

  @override
  Widget build(BuildContext context) {
    final compact = MivoLayout.isCompact(MediaQuery.sizeOf(context).width);
    final text = _IntroText(onAsk: onAsk, compact: compact);
    if (compact) return text;

    return Row(
      children: [
        Expanded(flex: 7, child: text),
        const SizedBox(width: MivoSpace.s12),
        const Expanded(flex: 5, child: _MivoFigure()),
      ],
    );
  }
}

class _IntroText extends StatelessWidget {
  const _IntroText({required this.onAsk, required this.compact});

  final VoidCallback onAsk;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final info = context.select<AppProvider, MyInfoModel>(
      (app) => app.personalInfo,
    );
    final greeting = context.select((MivoAiProvider ai) => ai.greeting);
    final name = copy.isArabic ? SiteContent.nameAr : info.name;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (greeting != null) ...[
          GreetingCard(greeting: greeting),
          const SizedBox(height: MivoSpace.s8),
        ],
        SectionLabel('${info.job} · ${copy.city}'),
        const SizedBox(height: MivoSpace.s4),
        Row(
          children: [
            if (SiteContent.photoAsset.isNotEmpty) ...[
              ClipOval(
                child: Image.asset(
                  SiteContent.photoAsset,
                  width: compact ? 56 : 64,
                  height: compact ? 56 : 64,
                  fit: BoxFit.cover,
                  semanticLabel: name,
                ),
              ),
              const SizedBox(width: MivoSpace.s4),
            ],
            Flexible(
              child: Semantics(
                header: true,
                child: MivoParagraph(
                  name,
                  style: compact ? MivoText.displayCompact : MivoText.display,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: MivoSpace.s4),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: MivoParagraph(
            copy.intro,
            style: MivoText.lead,
            color: c.inkMuted,
          ),
        ),
        const SizedBox(height: MivoSpace.s3),
        const _LinksRow(),
        const SizedBox(height: MivoSpace.s3),
        Wrap(
          spacing: MivoSpace.s3,
          runSpacing: MivoSpace.s3,
          children: [
            MivoButton(label: copy.askCta, onPressed: onAsk),
            if (SiteContent.cvUrl.isNotEmpty)
              MivoButton(
                label: copy.downloadCv,
                icon: Icons.download_rounded,
                variant: MivoButtonVariant.secondary,
                onPressed: () => openLink(SiteContent.cvUrl),
              ),
          ],
        ),
        const GitHubActivityLine(),
      ],
    );
  }
}

/// GitHub, LinkedIn, WhatsApp, Email: only the ones that have a link.
class _LinksRow extends StatelessWidget {
  const _LinksRow();

  @override
  Widget build(BuildContext context) {
    final social = context.select<AppProvider, SocialMedia>(
      (app) => app.social,
    );
    final links = {
      'GitHub': social.githubUrl,
      'LinkedIn': ?social.linkedinUrl,
      'WhatsApp': ?social.whatsappUrl,
      'Email': ?social.emailUrl,
    };

    return Wrap(
      spacing: MivoSpace.s6,
      children: [
        for (final MapEntry(key: label, value: url) in links.entries)
          _ExternalLink(label: label, url: url),
      ],
    );
  }
}

class _ExternalLink extends StatelessWidget {
  const _ExternalLink({required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    return Semantics(
      link: true,
      child: TextButton(
        onPressed: () => openLink(url),
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          minimumSize: const WidgetStatePropertyAll(
            Size(0, MivoLayout.tapTarget),
          ),
          textStyle: const WidgetStatePropertyAll(MivoText.code),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.hovered) ? c.accentInk : c.ink,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [
            Text(label),
            const SizedBox(width: 6),
            Icon(Icons.north_east_rounded, size: 14, color: c.inkMuted),
          ],
        ),
      ),
    );
  }
}

/// Mivo, large, on wide screens. His picture and the line of "code" under
/// it follow the AI's state.
class _MivoFigure extends StatelessWidget {
  const _MivoFigure();

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final state = context.select((MivoAiProvider ai) => ai.mivoState);
    final image = context.select((MivoAiProvider ai) => ai.mivoImage);
    final style = MivoText.code.copyWith(fontSize: 13, color: c.inkMuted);

    return Column(
      children: [
        Image.asset(
          image,
          height: 290,
          width: 300,
          fit: BoxFit.contain,
          alignment: Alignment.bottomCenter,
          gaplessPlayback: true,
          semanticLabel: copy.mivoAlt,
        ),
        const SizedBox(height: MivoSpace.s3),
        Text.rich(
          TextSpan(
            text: 'mivo',
            children: [
              TextSpan(
                text: '.state',
                style: TextStyle(color: c.code),
              ),
              TextSpan(text: ' = ${state.name}'),
            ],
          ),
          textDirection: TextDirection.ltr,
          style: style,
        ),
        Text(copy.mivoCaption, textAlign: TextAlign.center, style: style),
      ],
    );
  }
}
