enum DiceType {
  d4(4, 'D4'),
  d6(6, 'D6'),
  d8(8, 'D8'),
  d10(10, 'D10'),
  d12(12, 'D12'),
  d20(20, 'D20'),
  d100(100, 'D100');

  const DiceType(this.sides, this.displayName);

  final int sides;
  final String displayName;

  /// Get the minimum possible roll for this dice type
  int get minRoll => 1;

  /// Get the maximum possible roll for this dice type
  int get maxRoll => sides;

  /// Get the average roll for this dice type
  double get averageRoll => (minRoll + maxRoll) / 2;

  /// Check if a roll result is a critical success (max value)
  bool isCriticalSuccess(int roll) => roll == maxRoll;

  /// Check if a roll result is a critical failure (min value)
  bool isCriticalFailure(int roll) => roll == minRoll;

  /// Generate a display string for this dice type
  @override
  String toString() => displayName.toLowerCase();

  /// Get dice type from string representation
  static DiceType? fromString(String str) {
    return DiceType.values.firstWhere(
      (dice) => dice.toString().toLowerCase() == str.toLowerCase(),
      orElse: () => throw ArgumentError('Unknown dice type: $str'),
    );
  }

  /// Get all standard D&D dice types
  static List<DiceType> get standardDice => [d4, d6, d8, d10, d12, d20, d100];

  /// Get common dice types (most frequently used)
  static List<DiceType> get commonDice => [d6, d8, d10, d12, d20];
}
