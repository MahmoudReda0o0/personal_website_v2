import 'package:flutter/material.dart';

import '../design/mivo_colors.dart';
import '../design/mivo_text.dart';
import '../design/mivo_tokens.dart';

/// A segmented control: one of [items] is always selected.
/// Used to switch between the games and to pick a difficulty.
class MivoTabs<T> extends StatelessWidget {
  const MivoTabs({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    required this.semanticLabel,
  });

  /// Value to label, in display order.
  final Map<T, String> items;
  final T selected;
  final ValueChanged<T> onChanged;

  /// What the group chooses, for screen readers ("Games", "Difficulty").
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;

    return Semantics(
      container: true,
      label: semanticLabel,
      child: Container(
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: c.ground,
          borderRadius: MivoRadius.smAll,
          border: Border.all(color: c.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 2,
          children: [
            for (final MapEntry(key: value, value: label) in items.entries)
              Semantics(
                selected: value == selected,
                inMutuallyExclusiveGroup: true,
                child: TextButton(
                  onPressed: () => onChanged(value),
                  style: ButtonStyle(
                    minimumSize: const WidgetStatePropertyAll(Size(44, 40)),
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: MivoSpace.s4),
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: const WidgetStatePropertyAll(
                      RoundedRectangleBorder(borderRadius: MivoRadius.xsAll),
                    ),
                    textStyle: WidgetStatePropertyAll(
                      MivoText.small.copyWith(fontWeight: FontWeight.w500),
                    ),
                    overlayColor: const WidgetStatePropertyAll(
                      Colors.transparent,
                    ),
                    backgroundColor: WidgetStatePropertyAll(
                      value == selected ? c.surfaceRaised : Colors.transparent,
                    ),
                    foregroundColor: WidgetStateProperty.resolveWith(
                      (states) =>
                          value == selected ||
                              states.contains(WidgetState.hovered)
                          ? c.ink
                          : c.inkMuted,
                    ),
                  ),
                  child: Text(label),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
