import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/website/games/simon_says/model/simon_enums.dart';
import 'package:mivo/website/games/simon_says/provider/simon_says_provider.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// The level's name in the page's language.
String simonLevelName(SimonLevel level, SiteCopy copy) => switch (level) {
  SimonLevel.easy => copy.easy,
  SimonLevel.medium => copy.medium,
  SimonLevel.hard => copy.hard,
  SimonLevel.secret => copy.secret,
};

/// The four levels: one row, or two by two on phones. Locked ones show a
/// lock; the secret level stays "???" until it's unlocked.
class LevelSelector extends StatelessWidget {
  const LevelSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final game = context.watch<SimonSaysProvider>();
    const gap = MivoSpace.s2;

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 560 ? 4 : 2;
        final width =
            (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final level in SimonLevel.values)
              SizedBox(
                width: width.floorToDouble(),
                child: _LevelTile(
                  level: level,
                  isUnlocked: game.isUnlocked(level),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({required this.level, required this.isUnlocked});

  final SimonLevel level;
  final bool isUnlocked;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    final copy = SiteLanguage.of(context);
    final hidden = level == SimonLevel.secret && !isUnlocked;

    return Semantics(
      button: true,
      enabled: isUnlocked,
      child: Material(
        color: isUnlocked ? c.surfaceRaised : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: MivoRadius.smAll,
          side: BorderSide(color: isUnlocked ? c.lineControl : c.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isUnlocked
              ? () => context.read<SimonSaysProvider>().startLevel(level)
              : null,
          hoverColor: c.line,
          focusColor: c.accentWash,
          child: Padding(
            padding: const EdgeInsets.all(MivoSpace.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isUnlocked
                      ? Icons.play_arrow_rounded
                      : Icons.lock_outline_rounded,
                  size: 20,
                  color: isUnlocked ? c.accentInk : c.inkMuted,
                ),
                const SizedBox(height: MivoSpace.s2),
                Text(
                  hidden ? '???' : simonLevelName(level, copy),
                  style: MivoText.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isUnlocked ? c.ink : c.inkMuted,
                  ),
                ),
                Text(
                  hidden ? copy.locked : '${level.maxRounds} ${copy.rounds}',
                  style: MivoText.small.copyWith(color: c.inkMuted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
