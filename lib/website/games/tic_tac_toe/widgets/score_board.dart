import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/website/games/tic_tac_toe/provider/tic_tac_toe_provider.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// The score as one mono line: `you 2 · draws 1 · mivo 3`.
class ScoreBoard extends StatelessWidget {
  const ScoreBoard({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final score = context.watch<TicTacToeProvider>().score;
    final strong = TextStyle(color: c.ink);

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '${copy.scoreYou} '),
          TextSpan(text: '${score.playerWins}', style: strong),
          TextSpan(text: ' · ${copy.scoreDraws} '),
          TextSpan(text: '${score.draws}', style: strong),
          TextSpan(text: ' · ${copy.scoreMivo} '),
          TextSpan(text: '${score.aiWins}', style: strong),
        ],
      ),
      style: MivoText.code.copyWith(color: c.inkMuted),
    );
  }
}
