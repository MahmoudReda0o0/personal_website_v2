import 'dart:math';

import 'package:flutter/material.dart';

/// The website's "Flutter dev tools", a nod to `flutter run`:
/// - Hot reload (the bolt or the `r` key): flips between the dark and light
///   themes while keeping all state (chat, games), like a real hot reload.
/// - Hot restart (`R`): back to the original look with a fresh chat.
/// - Inspect (`i`): outlines the widgets; tap one to see how it's built.
class DevModeProvider extends ChangeNotifier {
  /// Fixed so the numbers look like the same app reloading each time.
  static const int libraryCount = 1287;

  final Random _random = Random();

  /// Dark is the site's own look.
  Brightness brightness = Brightness.dark;

  bool inspecting = false;

  /// Flips the theme; returns the `flutter run` style report to show.
  List<String> hotReload() {
    brightness = brightness == Brightness.dark
        ? Brightness.light
        : Brightness.dark;
    notifyListeners();
    final compile = 14 + _random.nextInt(18);
    final reload = 22 + _random.nextInt(34);
    final reassemble = 16 + _random.nextInt(28);
    final total = compile + reload + reassemble;
    return [
      'Performing hot reload...',
      'Reloaded 1 of $libraryCount libraries in ${total}ms '
          '(compile: $compile ms, reload: $reload ms, '
          'reassemble: $reassemble ms).',
    ];
  }

  /// Original theme, inspector off; returns the report to show.
  List<String> hotRestart() {
    brightness = Brightness.dark;
    inspecting = false;
    notifyListeners();
    final ms = 640 + _random.nextInt(520);
    final formatted = ms >= 1000
        ? '${ms ~/ 1000},${(ms % 1000).toString().padLeft(3, '0')}'
        : '$ms';
    return [
      'Performing hot restart...',
      'Restarted application in ${formatted}ms.',
    ];
  }

  void toggleInspect() {
    inspecting = !inspecting;
    notifyListeners();
  }

  void stopInspecting() {
    if (!inspecting) return;
    inspecting = false;
    notifyListeners();
  }
}
