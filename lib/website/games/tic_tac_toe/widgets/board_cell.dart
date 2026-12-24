import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/website/games/tic_tac_toe/model/game_enums.dart';

/// A single board cell: the visitor's X in the accent, Mivo's O in blue.
/// The winning line gets an outline; the rest of the board dims.
class BoardCell extends StatelessWidget {
  const BoardCell({
    super.key,
    required this.value,
    required this.isWinning,
    required this.dimmed,
    required this.position,
    required this.onTap,
  });

  final Player? value;
  final bool isWinning;

  /// True when the round ended and this cell is NOT part of the winning line.
  final bool dimmed;

  /// "Row 1, column 2", for screen readers.
  final String position;

  /// Null when the cell can't be played.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final markColor = value == Player.x ? c.accentInk : c.code;
    final mark = switch (value) {
      Player.x => 'X',
      Player.o => 'O',
      null => '',
    };

    return Semantics(
      button: onTap != null,
      label: mark.isEmpty ? '$position, empty' : '$position, $mark',
      child: ExcludeSemantics(
        excluding: true,
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 120),
          opacity: dimmed ? 0.4 : 1,
          child: Material(
            color: c.surfaceRaised,
            shape: RoundedRectangleBorder(
              borderRadius: MivoRadius.xsAll,
              side: isWinning
                  ? BorderSide(color: markColor, width: 2)
                  : BorderSide.none,
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              hoverColor: c.line,
              focusColor: c.accentWash,
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 120),
                  child: Text(
                    mark,
                    key: ValueKey(mark),
                    textDirection: TextDirection.ltr,
                    style: MivoText.code.copyWith(
                      fontSize: 36,
                      height: 1,
                      color: markColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
