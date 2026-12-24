import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/website/games/tic_tac_toe/model/game_enums.dart';
import 'package:mivo/website/games/tic_tac_toe/provider/tic_tac_toe_provider.dart';
import 'package:mivo/website/games/tic_tac_toe/widgets/game_board.dart';
import 'package:mivo/website/games/tic_tac_toe/widgets/game_controls.dart';
import 'package:mivo/website/games/tic_tac_toe/widgets/score_board.dart';
import 'package:mivo/website/games/tic_tac_toe/widgets/status_banner.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// Tic Tac Toe against Mivo: the board, and next to it (or under it on
/// phones) whose turn it is, the score and the controls.
/// Needs a [TicTacToeProvider] above it.
class TicTacToeSection extends StatelessWidget {
  const TicTacToeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 560) {
          return const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GameBoard(maxSize: 340),
              SizedBox(height: MivoSpace.s6),
              _Info(),
            ],
          );
        }
        return const Row(
          children: [
            GameBoard(maxSize: 276),
            SizedBox(width: MivoSpace.s12),
            Expanded(child: _Info()),
          ],
        );
      },
    );
  }
}

class _Info extends StatelessWidget {
  const _Info();

  @override
  Widget build(BuildContext context) {
    final copy = SiteLanguage.of(context);
    final difficulty = context.select(
      (TicTacToeProvider game) => game.difficulty,
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const StatusBanner(),
          const SizedBox(height: MivoSpace.s2),
          MivoParagraph(
            switch (difficulty) {
              Difficulty.easy => copy.easyHint,
              Difficulty.medium => copy.mediumHint,
              Difficulty.hard => copy.hardHint,
            },
            style: MivoText.small,
            color: context.mivoColors.inkMuted,
          ),
          const SizedBox(height: MivoSpace.s4),
          const ScoreBoard(),
          const SizedBox(height: MivoSpace.s4),
          const GameControls(),
        ],
      ),
    );
  }
}
