import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/website/games/simon_says/model/simon_enums.dart';
import 'package:mivo/website/games/simon_says/utils/simon_theme.dart';

/// One color pad. Lights up during playback and on correct presses.
class SimonPad extends StatelessWidget {
  const SimonPad({
    super.key,
    required this.color,
    required this.isLit,
    required this.enabled,
    required this.onTap,
  });

  final SimonColor color;
  final bool isLit;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final padColor = SimonTheme.padColor(color);

    return Semantics(
      button: true,
      enabled: enabled,
      label: color.name,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: MivoRadius.smAll,
          color: isLit
              ? padColor
              : Color.alphaBlend(padColor.withValues(alpha: 0.28), c.surface),
          border: Border.all(
            color: isLit ? c.ink : padColor.withValues(alpha: 0.6),
            width: 2,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: enabled ? onTap : null,
            hoverColor: padColor.withValues(alpha: 0.2),
            focusColor: padColor.withValues(alpha: 0.3),
          ),
        ),
      ),
    );
  }
}
