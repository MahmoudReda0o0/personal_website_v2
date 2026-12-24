import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/website/games/simon_says/provider/simon_says_provider.dart';
import 'package:mivo/website/games/simon_says/widgets/level_selector.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// Shown after finishing a non-secret level.
class LevelCompleteView extends StatelessWidget {
  const LevelCompleteView({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = SiteLanguage.of(context);
    final game = context.watch<SimonSaysProvider>();
    final next = game.nextLevel;

    return _Result(
      title: copy.levelComplete,
      titleColor: context.mivoColors.success,
      detail: game.secretJustUnlocked ? copy.secretUnlocked : null,
      actions: [
        if (next != null)
          MivoButton(
            label: '${copy.nextLevel} ${simonLevelName(next, copy)}',
            onPressed: () => context.read<SimonSaysProvider>().startLevel(next),
          ),
        const _LevelsButton(),
      ],
    );
  }
}

/// Shown when the player repeats the sequence wrong.
class GameOverView extends StatelessWidget {
  const GameOverView({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = SiteLanguage.of(context);
    final game = context.watch<SimonSaysProvider>();
    final level = game.currentLevel;

    return _Result(
      title: copy.gameOver,
      titleColor: context.mivoColors.danger,
      detail: level == null
          ? null
          : '${simonLevelName(level, copy)} · ${copy.round} '
                '${game.round}/${game.maxRounds}',
      actions: [
        MivoButton(
          label: copy.retryLevel,
          icon: Icons.replay_rounded,
          onPressed: () => context.read<SimonSaysProvider>().retryLevel(),
        ),
        const _LevelsButton(),
      ],
    );
  }
}

/// Shown after beating the secret level.
class MasteredView extends StatelessWidget {
  const MasteredView({super.key});

  @override
  Widget build(BuildContext context) {
    final copy = SiteLanguage.of(context);
    return _Result(
      title: copy.mastered,
      titleColor: context.mivoColors.success,
      detail: copy.masteredText,
      actions: const [_LevelsButton()],
    );
  }
}

class _LevelsButton extends StatelessWidget {
  const _LevelsButton();

  @override
  Widget build(BuildContext context) {
    return MivoButton(
      label: SiteLanguage.of(context).levels,
      variant: MivoButtonVariant.secondary,
      onPressed: () => context.read<SimonSaysProvider>().goToLevelSelect(),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.title,
    required this.titleColor,
    required this.detail,
    required this.actions,
  });

  final String title;
  final Color titleColor;
  final String? detail;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          liveRegion: true,
          child: MivoParagraph(title, style: MivoText.title, color: titleColor),
        ),
        if (detail != null) ...[
          const SizedBox(height: MivoSpace.s1),
          MivoParagraph(
            detail!,
            style: MivoText.small,
            color: context.mivoColors.inkMuted,
          ),
        ],
        const SizedBox(height: MivoSpace.s4),
        Wrap(
          spacing: MivoSpace.s2,
          runSpacing: MivoSpace.s2,
          children: actions,
        ),
      ],
    );
  }
}
