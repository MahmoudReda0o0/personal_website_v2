import 'package:flutter/material.dart';
import 'package:flutter_linkify/flutter_linkify.dart';

import '../design/mivo_colors.dart';
import '../design/mivo_text.dart';
import '../design/mivo_tokens.dart';
import 'mivo_button.dart';
import 'mivo_chip.dart';
import 'mivo_paragraph.dart';

/// The visitor's question: a speaker label, then the text on accent-wash.
/// Not a chat bubble with a tail, and no avatar for the visitor.
class QuestionTurn extends StatelessWidget {
  const QuestionTurn({super.key, required this.text, this.speaker = 'You'});

  final String text;
  final String speaker;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Speaker(speaker),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: MivoSpace.s4,
            vertical: MivoSpace.s3,
          ),
          decoration: BoxDecoration(
            color: c.accentWash,
            borderRadius: MivoRadius.smAll,
          ),
          child: MivoParagraph(text, style: MivoText.body),
        ),
      ],
    );
  }
}

enum AnswerKind { answer, thinking, error }

/// Mivo's turn: no box at all, his picture on the start side, then the
/// answer, a thinking indicator, or an error with a way forward.
///
/// [avatar] is the picture for his state (success, thinking, sad…); the
/// screen picks it, so this widget knows nothing about the AI provider.
class AnswerTurn extends StatelessWidget {
  /// An answer with optional follow-up questions as chips.
  const AnswerTurn.answer({
    super.key,
    required String this.text,
    this.followUps = const [],
    this.onFollowUp,
    this.onOpenLink,
    this.avatar,
    this.speaker = 'Mivo',
  }) : kind = AnswerKind.answer,
       onRetry = null,
       onContact = null,
       contactLabel = null,
       retryLabel = 'Try again',
       errorLabel = 'Error:',
       thinkingLabel = 'Mivo is thinking';

  /// Waiting for the answer: three dots (still under reduced motion).
  const AnswerTurn.thinking({
    super.key,
    this.avatar,
    this.speaker = 'Mivo',
    this.thinkingLabel = 'Mivo is thinking',
  }) : kind = AnswerKind.thinking,
       text = null,
       followUps = const [],
       onFollowUp = null,
       onOpenLink = null,
       onRetry = null,
       onContact = null,
       contactLabel = null,
       retryLabel = 'Try again',
       errorLabel = 'Error:';

  /// Mivo could not answer. Always offers a retry and, when given, a
  /// direct contact, so the visitor never hits a dead end.
  const AnswerTurn.error({
    super.key,
    required String this.text,
    required this.onRetry,
    this.onContact,
    this.contactLabel,
    this.avatar,
    this.speaker = 'Mivo',
    this.retryLabel = 'Try again',
    this.errorLabel = 'Error:',
  }) : kind = AnswerKind.error,
       followUps = const [],
       onFollowUp = null,
       onOpenLink = null,
       thinkingLabel = 'Mivo is thinking';

  final AnswerKind kind;
  final String? text;
  final List<String> followUps;
  final ValueChanged<String>? onFollowUp;

  /// Opens a web or mail link found in the answer.
  final ValueChanged<String>? onOpenLink;
  final VoidCallback? onRetry;
  final VoidCallback? onContact;
  final String? contactLabel;
  final ImageProvider? avatar;
  final String speaker;
  final String retryLabel;
  final String errorLabel;
  final String thinkingLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final bodyStyle = MivoText.forText(
      MivoText.body,
      text ?? '',
    ).copyWith(color: c.ink);
    final direction = MivoText.directionOf(text ?? '');

    final Widget content = switch (kind) {
      AnswerKind.thinking => _ThinkingDots(label: thinkingLabel),
      AnswerKind.answer => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectionArea(
            child: Linkify(
              text: text!,
              textDirection: direction,
              style: bodyStyle,
              linkStyle: bodyStyle.copyWith(
                color: c.accentInk,
                decoration: TextDecoration.underline,
                decorationColor: c.accentInk,
              ),
              onOpen: (link) => onOpenLink?.call(link.url),
            ),
          ),
          if (followUps.isNotEmpty) ...[
            const SizedBox(height: MivoSpace.s3),
            MivoChipWrap(
              children: [
                for (final q in followUps)
                  MivoChip(
                    label: q,
                    onPressed: onFollowUp == null ? null : () => onFollowUp!(q),
                  ),
              ],
            ),
          ],
        ],
      ),
      AnswerKind.error => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$errorLabel ',
                  style: TextStyle(
                    color: c.danger,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                TextSpan(text: text),
              ],
            ),
            textDirection: direction,
            style: bodyStyle,
          ),
          const SizedBox(height: MivoSpace.s3),
          MivoChipWrap(
            children: [
              MivoButton(
                label: retryLabel,
                onPressed: onRetry,
                variant: MivoButtonVariant.secondary,
              ),
              if (onContact != null && contactLabel != null)
                MivoButton(
                  label: contactLabel!,
                  onPressed: onContact,
                  variant: MivoButtonVariant.secondary,
                ),
            ],
          ),
        ],
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Speaker(speaker),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 40,
              height: 40,
              child: avatar == null
                  ? null
                  : Image(
                      image: avatar!,
                      fit: BoxFit.contain,
                      excludeFromSemantics: true,
                    ),
            ),
            const SizedBox(width: MivoSpace.s3),
            Expanded(child: content),
          ],
        ),
      ],
    );
  }
}

class _Speaker extends StatelessWidget {
  const _Speaker(this.name);

  final String name;

  @override
  Widget build(BuildContext context) {
    return Text(
      name.toUpperCase(),
      style: MivoText.label.copyWith(color: context.mivoColors.inkMuted),
    );
  }
}

/// Three dots that blink in turn; still when the platform asks for
/// reduced motion.
class _ThinkingDots extends StatefulWidget {
  const _ThinkingDots({required this.label});

  final String label;

  @override
  State<_ThinkingDots> createState() => _ThinkingDotsState();
}

class _ThinkingDotsState extends State<_ThinkingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _opacity(int i) {
    if (_reduceMotion) return 1;
    final t = (_controller.value - i * 0.17) % 1.0;
    return 0.25 + 0.75 * (1 - (t * 2 - 1).abs());
  }

  @override
  Widget build(BuildContext context) {
    final color = context.mivoColors.inkMuted;
    return Semantics(
      label: widget.label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: SizedBox(
          height: 26,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < 3; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Opacity(
                      opacity: _opacity(i),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
