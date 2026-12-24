import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_theme.dart';

/// WCAG 2 contrast ratio between two colours.
double contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  final hi = la > lb ? la : lb;
  final lo = la > lb ? lb : la;
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  for (final entry in {
    'dark': MivoColors.dark,
    'light': MivoColors.light,
  }.entries) {
    final c = entry.value;
    group('${entry.key} theme contrast', () {
      final grounds = {
        'ground': c.ground,
        'surface': c.surface,
        'surfaceRaised': c.surfaceRaised,
        'accentWash': c.accentWash,
      };
      final texts = {
        'ink': c.ink,
        'inkMuted': c.inkMuted,
        'accentInk': c.accentInk,
      };
      for (final t in texts.entries) {
        for (final g in grounds.entries) {
          test('${t.key} on ${g.key} is at least 4.5:1', () {
            expect(contrast(t.value, g.value), greaterThanOrEqualTo(4.5));
          });
        }
      }

      for (final name in ['code', 'success', 'danger']) {
        final color = {'code': c.code, 'success': c.success, 'danger': c.danger}[name]!;
        test('$name on ground and surface is at least 4.5:1', () {
          expect(contrast(color, c.ground), greaterThanOrEqualTo(4.5));
          expect(contrast(color, c.surface), greaterThanOrEqualTo(4.5));
        });
      }

      test('onAccent on accent is at least 4.5:1', () {
        expect(contrast(c.onAccent, c.accent), greaterThanOrEqualTo(4.5));
      });

      test('lineControl on ground and surface is at least 3:1', () {
        expect(contrast(c.lineControl, c.ground), greaterThanOrEqualTo(3));
        expect(contrast(c.lineControl, c.surface), greaterThanOrEqualTo(3));
      });
    });
  }

  test('lerp reaches each theme at its ends', () {
    expect(MivoColors.dark.lerp(MivoColors.light, 0).ground, MivoColors.dark.ground);
    expect(MivoColors.dark.lerp(MivoColors.light, 1).ground, MivoColors.light.ground);
  });

  test('both themes carry their MivoColors', () {
    expect(MivoTheme.dark.extension<MivoColors>()!.ground, MivoColors.dark.ground);
    expect(MivoTheme.light.extension<MivoColors>()!.ground, MivoColors.light.ground);
    expect(MivoTheme.of(Brightness.light).brightness, Brightness.light);
  });
}
