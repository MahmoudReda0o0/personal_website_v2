import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/website/games/tic_tac_toe/provider/tic_tac_toe_provider.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// Restart round + reset score buttons.
class GameControls extends StatelessWidget {
  const GameControls({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = SiteLanguage.of(context);
    final game = context.read<TicTacToeProvider>();

    return Wrap(
      spacing: MivoSpace.s2,
      runSpacing: MivoSpace.s2,
      children: [
        MivoButton(
          label: copy.restart,
          icon: Icons.replay_rounded,
          variant: MivoButtonVariant.secondary,
          onPressed: game.restart,
        ),
        MivoButton(
          label: copy.resetScore,
          variant: MivoButtonVariant.ghost,
          onPressed: game.resetScore,
        ),
      ],
    );
  }
}
