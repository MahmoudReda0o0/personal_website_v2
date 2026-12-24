import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/website/games/tic_tac_toe/model/game_enums.dart';
import 'package:mivo/website/games/tic_tac_toe/provider/tic_tac_toe_provider.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// One line: whose turn it is, or how the round ended.
class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final game = context.watch<TicTacToeProvider>();

    final (text, color) = switch (game.status) {
      GameStatus.playing when game.isAiThinking => (copy.mivoThinks, c.inkMuted),
      GameStatus.playing => (copy.yourTurnX, c.ink),
      GameStatus.playerWin => (copy.youWin, c.success),
      GameStatus.aiWin => (copy.mivoWins, c.code),
      GameStatus.draw => (copy.draw, c.ink),
    };

    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: MivoText.lead.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
