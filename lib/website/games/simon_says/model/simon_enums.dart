/// The four color pads.
enum SimonColor { green, red, yellow, blue }

/// Progression levels. Each level ends once the sequence reaches [maxRounds].
enum SimonLevel {
  easy(4),
  medium(6),
  hard(8),
  secret(10);

  const SimonLevel(this.maxRounds);

  final int maxRounds;

  SimonLevel? get next => index + 1 < SimonLevel.values.length
      ? SimonLevel.values[index + 1]
      : null;
}

/// What the game is currently doing.
enum SimonPhase {
  levelSelect,
  showing,
  input,
  levelComplete,
  gameOver,
  mastered,
}
