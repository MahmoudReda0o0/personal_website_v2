import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/website/games/simon_says/model/simon_enums.dart';
import 'package:mivo/website/games/simon_says/provider/simon_says_provider.dart';
import 'package:mivo/website/games/simon_says/widgets/level_selector.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// Shown during play: back to the levels, watch / your turn, and the round.
class ProgressHeader extends StatelessWidget {
  const ProgressHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final game = context.watch<SimonSaysProvider>();
    final level = game.currentLevel;
    if (level == null) return const SizedBox.shrink();

    final isWatching = game.phase == SimonPhase.showing;

    return Row(
      children: [
        MivoButton.icon(
          icon: Icons.arrow_back_rounded, // Mirrors itself right-to-left.
          semanticLabel: copy.levels,
          variant: MivoButtonVariant.ghost,
          onPressed: () => context.read<SimonSaysProvider>().goToLevelSelect(),
        ),
        const SizedBox(width: MivoSpace.s2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  isWatching ? copy.watch : copy.yourTurn,
                  style: MivoText.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isWatching ? c.inkMuted : c.ink,
                  ),
                ),
              ),
              Text(
                '${simonLevelName(level, copy)} · ${copy.round} '
                '${game.round}/${game.maxRounds}',
                style: MivoText.code.copyWith(fontSize: 13, color: c.inkMuted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
