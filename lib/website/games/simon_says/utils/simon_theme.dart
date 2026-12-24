import 'package:flutter/material.dart';
import 'package:mivo/website/games/simon_says/model/simon_enums.dart';

/// The four pad colours: the game's own pieces, not part of the design
/// system. They differ in lightness as well as hue, and each pad keeps its
/// place, so the game doesn't rely on telling red from green.
class SimonTheme {
  SimonTheme._();

  static Color padColor(SimonColor color) => switch (color) {
    SimonColor.green => const Color(0xFF3FA872),
    SimonColor.red => const Color(0xFFD9564A),
    SimonColor.yellow => const Color(0xFFF2B84B),
    SimonColor.blue => const Color(0xFF4F97D1),
  };
}
