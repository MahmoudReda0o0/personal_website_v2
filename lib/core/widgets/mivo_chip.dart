import 'package:flutter/material.dart';

import '../design/mivo_colors.dart';
import '../design/mivo_text.dart';
import '../design/mivo_tokens.dart';

/// A suggested question the visitor can send in one tap.
///
/// It behaves exactly like typing [label] and pressing Send. The prompt
/// glyph (`›`, or `‹` right-to-left) marks it as a question; turn it off
/// with [showPrompt] for action chips such as "Try again".
class MivoChip extends StatelessWidget {
  const MivoChip({
    super.key,
    required this.label,
    required this.onPressed,
    this.selected = false,
    this.showPrompt = true,
  });

  final String label;
  final VoidCallback? onPressed;

  /// The chip that was just sent.
  final bool selected;
  final bool showPrompt;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final rtl = Directionality.of(context) == TextDirection.rtl;

    bool active(Set<WidgetState> s) =>
        selected ||
        s.contains(WidgetState.hovered) ||
        s.contains(WidgetState.focused);

    final style = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(0, 40)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: MivoSpace.s3),
      ),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: MivoRadius.smAll),
      ),
      textStyle: const WidgetStatePropertyAll(MivoText.small),
      foregroundColor: WidgetStatePropertyAll(c.ink),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      backgroundColor: WidgetStateProperty.resolveWith((s) {
        if (selected) return c.accentWash;
        if (s.contains(WidgetState.hovered)) return c.surfaceRaised;
        return Colors.transparent;
      }),
      side: WidgetStateProperty.resolveWith(
        (s) => BorderSide(color: active(s) ? c.accentInk : c.lineControl),
      ),
    );

    return Semantics(
      selected: selected,
      child: OutlinedButton(
        onPressed: onPressed,
        style: style,
        child: Text.rich(
          TextSpan(
            children: [
              if (showPrompt)
                TextSpan(
                  text: rtl ? '‹ ' : '› ',
                  style: MivoText.code.copyWith(color: c.accentInk),
                ),
              TextSpan(text: label),
            ],
          ),
        ),
      ),
    );
  }
}

/// Chips laid out the way the design system wants: wrapping, never a
/// horizontal scroller, 8px apart.
class MivoChipWrap extends StatelessWidget {
  const MivoChipWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: MivoSpace.s2,
      runSpacing: MivoSpace.s2,
      children: children,
    );
  }
}
