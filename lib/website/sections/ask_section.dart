import 'package:flutter/material.dart';
import 'package:mivo/core/app/app_image.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/feature/provider/ai_provider.dart';
import 'package:mivo/feature/provider/app_provider.dart';
import 'package:mivo/website/dev_tools/inspect_catalog.dart';
import 'package:mivo/website/dev_tools/inspect_target.dart';
import 'package:mivo/website/open_link.dart';
import 'package:mivo/website/sections/site_section.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// The product: the question field, ready-made questions, and the
/// conversation under them. Never wider than the reading width.
class AskSection extends StatelessWidget {
  const AskSection({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.onAsk,
    required this.conversationKey,
  });

  final TextEditingController controller;
  final FocusNode focusNode;

  /// Sends a question, typed or picked.
  final ValueChanged<String> onAsk;

  /// Put on the conversation so the screen can scroll to it.
  final Key conversationKey;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final ai = context.watch<MivoAiProvider>();
    final compact = MivoLayout.isCompact(MediaQuery.sizeOf(context).width);
    final heading = SectionHeading(label: 'ask mivo', title: copy.askTitle);

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: MivoLayout.readingMax),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Phones have no large picture above, so Mivo sits here.
            if (compact)
              Row(
                children: [
                  Image.asset(
                    ai.mivoImage,
                    width: 64,
                    height: 64,
                    fit: BoxFit.contain,
                    gaplessPlayback: true,
                    semanticLabel: copy.mivoAlt,
                  ),
                  const SizedBox(width: MivoSpace.s3),
                  Expanded(child: heading),
                ],
              )
            else
              heading,
            const SizedBox(height: MivoSpace.s2),
            MivoParagraph(
              copy.askHelp,
              style: MivoText.small,
              color: c.inkMuted,
            ),
            const SizedBox(height: MivoSpace.s4),
            InspectTarget(
              info: InspectCatalog.input,
              child: AskField(
                controller: controller,
                focusNode: focusNode,
                onSubmit: onAsk,
                busy: ai.isLoading,
                hintText: copy.askHint,
                fieldLabel: copy.askFieldLabel,
                sendLabel: copy.askSend,
              ),
            ),
            if (ai.starterQuestions.isNotEmpty) ...[
              const SizedBox(height: MivoSpace.s4),
              InspectTarget(
                info: InspectCatalog.chips,
                child: MivoChipWrap(
                  children: [
                    for (final question in ai.starterQuestions)
                      MivoChip(
                        label: question,
                        selected: question == ai.question,
                        onPressed: ai.isLoading ? null : () => onAsk(question),
                      ),
                  ],
                ),
              ),
            ],
            if (ai.question.isNotEmpty)
              InspectTarget(
                key: conversationKey,
                info: InspectCatalog.chat,
                child: _Conversation(ai: ai, onAsk: onAsk),
              ),
          ],
        ),
      ),
    );
  }
}

class _Conversation extends StatelessWidget {
  const _Conversation({required this.ai, required this.onAsk});

  final MivoAiProvider ai;
  final ValueChanged<String> onAsk;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final social = context.watch<AppProvider>().social;

    // The most direct way to reach Mahmoud, for when Mivo can't answer.
    final (contactName, contactUrl) = social.whatsappUrl != null
        ? ('WhatsApp', social.whatsappUrl)
        : social.linkedinUrl != null
        ? ('LinkedIn', social.linkedinUrl)
        : ('Email', social.emailUrl);

    final Widget reply;
    if (ai.isLoading) {
      reply = AnswerTurn.thinking(
        avatar: const AssetImage(AppImage.mivoThinking),
        thinkingLabel: copy.thinking,
      );
    } else if (ai.failed) {
      reply = AnswerTurn.error(
        text: contactUrl == null ? copy.errorText : copy.errorTextContact,
        errorLabel: copy.errorLabel,
        retryLabel: copy.retry,
        onRetry: () => onAsk(ai.question),
        contactLabel: contactName,
        onContact: contactUrl == null ? null : () => openLink(contactUrl),
        avatar: const AssetImage(AppImage.mivoSad),
      );
    } else {
      reply = AnswerTurn.answer(
        text: ai.answer,
        followUps: ai.suggestions,
        onFollowUp: onAsk,
        onOpenLink: openLink,
        avatar: const AssetImage(AppImage.mivoSuccess),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: MivoSpace.s8),
        Divider(color: c.line),
        const SizedBox(height: MivoSpace.s6),
        QuestionTurn(text: ai.question),
        const SizedBox(height: MivoSpace.s6),
        reply,
      ],
    );
  }
}
