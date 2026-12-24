import 'package:flutter/material.dart';

import '../design/mivo_colors.dart';
import '../design/mivo_tokens.dart';

enum MivoButtonVariant {
  /// Accent fill. One per screen region: Send, Download CV.
  primary,

  /// Outlined. Contact actions, Reset score.
  secondary,

  /// No border. Low-stakes actions inside panels (Restart).
  ghost,
}

/// The design system's button: 44px tall, radius-sm, three variants.
///
/// Pass `onPressed: null` to disable it. For an icon-only button use
/// [MivoButton.icon] and always give a [semanticLabel].
class MivoButton extends StatelessWidget {
  const MivoButton({
    super.key,
    required String this.label,
    required this.onPressed,
    this.variant = MivoButtonVariant.primary,
    this.icon,
  }) : semanticLabel = null;

  const MivoButton.icon({
    super.key,
    required IconData this.icon,
    required String this.semanticLabel,
    required this.onPressed,
    this.variant = MivoButtonVariant.primary,
  }) : label = null;

  final String? label;
  final String? semanticLabel;
  final IconData? icon;
  final VoidCallback? onPressed;
  final MivoButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    if (label == null) return _iconOnly(context);

    final text = Text(label!);
    final leading = icon == null ? null : Icon(icon, size: 18);

    switch (variant) {
      case MivoButtonVariant.primary:
        return leading == null
            ? FilledButton(onPressed: onPressed, child: text)
            : FilledButton.icon(
                onPressed: onPressed,
                icon: leading,
                label: text,
              );
      case MivoButtonVariant.secondary:
        return leading == null
            ? OutlinedButton(onPressed: onPressed, child: text)
            : OutlinedButton.icon(
                onPressed: onPressed,
                icon: leading,
                label: text,
              );
      case MivoButtonVariant.ghost:
        return leading == null
            ? TextButton(onPressed: onPressed, child: text)
            : TextButton.icon(
                onPressed: onPressed,
                icon: leading,
                label: text,
              );
    }
  }

  Widget _iconOnly(BuildContext context) {
    final c = context.mivoColors;
    const size = Size(MivoLayout.tapTarget, MivoLayout.tapTarget);
    const shape = RoundedRectangleBorder(borderRadius: MivoRadius.smAll);

    final style = switch (variant) {
      MivoButtonVariant.primary => IconButton.styleFrom(
        backgroundColor: c.accent,
        foregroundColor: c.onAccent,
        disabledBackgroundColor: c.accent.withValues(alpha: 0.45),
        disabledForegroundColor: c.onAccent.withValues(alpha: 0.6),
        minimumSize: size,
        shape: shape,
      ),
      MivoButtonVariant.secondary => IconButton.styleFrom(
        foregroundColor: c.ink,
        side: BorderSide(color: c.lineControl),
        minimumSize: size,
        shape: shape,
      ),
      MivoButtonVariant.ghost => IconButton.styleFrom(
        foregroundColor: c.ink,
        minimumSize: size,
        shape: shape,
      ),
    };

    return IconButton(
      onPressed: onPressed,
      tooltip: semanticLabel,
      icon: Icon(icon, size: 18),
      style: style,
    );
  }
}
