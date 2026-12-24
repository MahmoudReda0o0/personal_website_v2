import 'package:flutter/material.dart';

import '../design/mivo_colors.dart';
import '../design/mivo_text.dart';
import '../design/mivo_tokens.dart';
import 'mivo_button.dart';

/// The question box: one text field with the send button inside the same
/// outline. Never wider than [MivoLayout.readingMax].
///
/// [onSubmit] gets the trimmed question. Send is disabled while the field
/// is empty and while [busy] (Mivo is answering); the text stays in the
/// field so the screen can clear it once the answer arrives.
class AskField extends StatefulWidget {
  const AskField({
    super.key,
    required this.controller,
    required this.onSubmit,
    this.busy = false,
    this.hintText = 'e.g. Has he shipped an app to the stores?',
    this.fieldLabel = 'Ask Mivo about Mahmoud',
    this.sendLabel = 'Send question',
  });

  final TextEditingController controller;
  final ValueChanged<String> onSubmit;
  final bool busy;
  final String hintText;

  /// Read by screen readers; the field has no visible label.
  final String fieldLabel;

  /// Tooltip and screen-reader name of the send button.
  final String sendLabel;

  @override
  State<AskField> createState() => _AskFieldState();
}

class _AskFieldState extends State<AskField> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocusChange);
  }

  void _onFocusChange() => setState(() {});

  @override
  void dispose() {
    _focus
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  void _send() {
    final text = widget.controller.text.trim();
    if (text.isEmpty || widget.busy) return;
    widget.onSubmit(text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;

    // Align so a stretching parent can't push the box past readingMax.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: MivoLayout.readingMax),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: const EdgeInsetsDirectional.only(
            start: MivoSpace.s4,
            top: MivoSpace.s1,
            bottom: MivoSpace.s1,
            end: MivoSpace.s1,
          ),
          decoration: BoxDecoration(
            color: c.surface,
            borderRadius: MivoRadius.smAll,
            border: Border.all(
              color: _focus.hasFocus ? c.accentInk : c.lineControl,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  label: widget.fieldLabel,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    style: MivoText.body.copyWith(color: c.ink),
                    cursorColor: c.accentInk,
                    decoration: InputDecoration(
                      hintText: widget.hintText,
                      hintStyle: MivoText.body.copyWith(color: c.inkMuted),
                      filled: false,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: MivoSpace.s3,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: MivoSpace.s2),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: widget.controller,
                builder: (context, value, _) => MivoButton.icon(
                  icon: Icons.arrow_upward_rounded,
                  semanticLabel: widget.sendLabel,
                  onPressed: widget.busy || value.text.trim().isEmpty
                      ? null
                      : _send,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
