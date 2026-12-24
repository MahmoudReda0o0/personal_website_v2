import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/website/dev_tools/inspect_catalog.dart';
import 'package:mivo/website/dev_tools/inspect_target.dart';
import 'package:mivo/website/games/simon_says/provider/simon_says_provider.dart';
import 'package:mivo/website/games/simon_says/simon_says_section.dart';
import 'package:mivo/website/games/tic_tac_toe/model/game_enums.dart';
import 'package:mivo/website/games/tic_tac_toe/provider/tic_tac_toe_provider.dart';
import 'package:mivo/website/games/tic_tac_toe/tic_tac_toe_section.dart';
import 'package:mivo/website/sections/site_section.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

enum _Game { ticTacToe, simonSays }

/// Both mini games in one panel, one at a time. The providers live here, so
/// switching games keeps the score and the level you reached.
class PlaySection extends StatefulWidget {
  const PlaySection({super.key});

  @override
  State<PlaySection> createState() => _PlaySectionState();
}

class _PlaySectionState extends State<PlaySection> {
  _Game _game = _Game.ticTacToe;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final compact = MivoLayout.isCompact(MediaQuery.sizeOf(context).width);
    final padding = compact ? MivoSpace.s4 : MivoSpace.s6;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TicTacToeProvider()),
        ChangeNotifierProvider(create: (_) => SimonSaysProvider()),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeading(label: 'break time', title: copy.playTitle),
          const SizedBox(height: MivoSpace.s6),
          Container(
            padding: EdgeInsets.all(padding),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: MivoRadius.mdAll,
              border: Border.all(color: c.line),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: MivoSpace.s4,
                  runSpacing: MivoSpace.s3,
                  children: [
                    MivoTabs<_Game>(
                      semanticLabel: copy.games,
                      items: {
                        _Game.ticTacToe: copy.ticTacToe,
                        _Game.simonSays: copy.simonSays,
                      },
                      selected: _game,
                      onChanged: (game) => setState(() => _game = game),
                    ),
                    if (_game == _Game.ticTacToe) const _DifficultyTabs(),
                  ],
                ),
                const SizedBox(height: MivoSpace.s6),
                switch (_game) {
                  _Game.ticTacToe => const InspectTarget(
                    key: ValueKey('ticTacToe'),
                    info: InspectCatalog.ticTacToe,
                    child: TicTacToeSection(),
                  ),
                  _Game.simonSays => const InspectTarget(
                    key: ValueKey('simonSays'),
                    info: InspectCatalog.simonSays,
                    child: SimonSaysSection(),
                  ),
                },
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DifficultyTabs extends StatelessWidget {
  const _DifficultyTabs();

  @override
  Widget build(BuildContext context) {
    final copy = SiteLanguage.of(context);
    final game = context.watch<TicTacToeProvider>();
    return MivoTabs<Difficulty>(
      semanticLabel: copy.difficulty,
      items: {
        Difficulty.easy: copy.easy,
        Difficulty.medium: copy.medium,
        Difficulty.hard: copy.hard,
      },
      selected: game.difficulty,
      onChanged: game.setDifficulty,
    );
  }
}
