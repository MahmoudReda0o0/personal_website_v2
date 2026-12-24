import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/website/games/simon_says/model/simon_enums.dart';
import 'package:mivo/website/games/simon_says/provider/simon_says_provider.dart';
import 'package:mivo/website/games/simon_says/widgets/level_selector.dart';
import 'package:mivo/website/games/simon_says/widgets/progress_header.dart';
import 'package:mivo/website/games/simon_says/widgets/result_views.dart';
import 'package:mivo/website/games/simon_says/widgets/simon_board.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// Simon Says with four levels. Needs a [SimonSaysProvider] above it.
class SimonSaysSection extends StatelessWidget {
  const SimonSaysSection({super.key});

  @override
  Widget build(BuildContext context) {
    final phase = context.select((SimonSaysProvider game) => game.phase);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 120),
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.topStart,
        children: [...previous, ?current],
      ),
      child: KeyedSubtree(
        key: ValueKey(_viewKey(phase)),
        child: switch (phase) {
          SimonPhase.levelSelect => const _Start(),
          SimonPhase.showing || SimonPhase.input => const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProgressHeader(),
              SizedBox(height: MivoSpace.s4),
              Center(child: SimonBoard()),
            ],
          ),
          SimonPhase.levelComplete => const LevelCompleteView(),
          SimonPhase.gameOver => const GameOverView(),
          SimonPhase.mastered => const MasteredView(),
        },
      ),
    );
  }

  /// Showing and input share one view so the board doesn't cross-fade
  /// between playback and player turns.
  static String _viewKey(SimonPhase phase) => switch (phase) {
    SimonPhase.showing || SimonPhase.input => 'playing',
    _ => phase.name,
  };
}

class _Start extends StatelessWidget {
  const _Start();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MivoParagraph(
          SiteLanguage.of(context).simonHelp,
          style: MivoText.small,
          color: context.mivoColors.inkMuted,
        ),
        const SizedBox(height: MivoSpace.s4),
        const LevelSelector(),
      ],
    );
  }
}
