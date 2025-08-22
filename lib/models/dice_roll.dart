import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';
import 'dice_type.dart';

enum RollType {
  normal,
  advantage,
  disadvantage,
  exploding,
  reroll,
  dropLowest,
  dropHighest,
}

enum RollContext {
  generic,
  attack,
  damage,
  savingThrow,
  skillCheck,
  abilityCheck,
  initiative,
  hitDie,
  deathSave,
}

class DiceRoll extends Equatable {
  final String id;
  final DiceType diceType;
  final int quantity;
  final int modifier;
  final List<int> individualRolls;
  final int totalResult;
  final RollType rollType;
  final RollContext context;
  final DateTime timestamp;
  final String? label;
  final Map<String, dynamic>? metadata;

  const DiceRoll({
    required this.id,
    required this.diceType,
    required this.quantity,
    required this.modifier,
    required this.individualRolls,
    required this.totalResult,
    this.rollType = RollType.normal,
    this.context = RollContext.generic,
    required this.timestamp,
    this.label,
    this.metadata,
  });

  /// Create a new dice roll with generated ID and current timestamp
  factory DiceRoll.create({
    required DiceType diceType,
    required int quantity,
    required List<int> individualRolls,
    int modifier = 0,
    RollType rollType = RollType.normal,
    RollContext context = RollContext.generic,
    String? label,
    Map<String, dynamic>? metadata,
  }) {
    final total = individualRolls.fold<int>(0, (sum, roll) => sum + roll) + modifier;
    
    return DiceRoll(
      id: const Uuid().v4(),
      diceType: diceType,
      quantity: quantity,
      modifier: modifier,
      individualRolls: List.unmodifiable(individualRolls),
      totalResult: total,
      rollType: rollType,
      context: context,
      timestamp: DateTime.now(),
      label: label,
      metadata: metadata,
    );
  }

  /// Sum of all individual dice rolls (before modifier)
  int get diceSum => individualRolls.fold<int>(0, (sum, roll) => sum + roll);

  /// Check if any dice rolled maximum value
  bool get hasCriticalSuccess => individualRolls.any(diceType.isCriticalSuccess);

  /// Check if any dice rolled minimum value
  bool get hasCriticalFailure => individualRolls.any(diceType.isCriticalFailure);

  /// Check if this is a natural 20 (d20 rolled 20)
  bool get isNatural20 => diceType == DiceType.d20 && hasCriticalSuccess;

  /// Check if this is a natural 1 (d20 rolled 1)
  bool get isNatural1 => diceType == DiceType.d20 && hasCriticalFailure;

  /// Get the highest individual roll
  int get highestRoll => individualRolls.reduce((a, b) => a > b ? a : b);

  /// Get the lowest individual roll
  int get lowestRoll => individualRolls.reduce((a, b) => a < b ? a : b);

  /// Generate a string representation of the roll formula
  String get formula {
    final diceNotation = '$quantity$diceType';
    if (modifier == 0) return diceNotation;
    final sign = modifier > 0 ? '+' : '';
    return '$diceNotation$sign$modifier';
  }

  /// Generate a detailed description of the roll
  String get description {
    final rolls = individualRolls.join(', ');
    final diceInfo = '($rolls)';
    
    if (modifier == 0) {
      return '$formula: $diceInfo = $totalResult';
    } else {
      final sign = modifier > 0 ? '+' : '';
      return '$formula: $diceInfo $sign$modifier = $totalResult';
    }
  }

  /// Create a copy with updated values
  DiceRoll copyWith({
    String? id,
    DiceType? diceType,
    int? quantity,
    int? modifier,
    List<int>? individualRolls,
    int? totalResult,
    RollType? rollType,
    RollContext? context,
    DateTime? timestamp,
    String? label,
    Map<String, dynamic>? metadata,
  }) {
    return DiceRoll(
      id: id ?? this.id,
      diceType: diceType ?? this.diceType,
      quantity: quantity ?? this.quantity,
      modifier: modifier ?? this.modifier,
      individualRolls: individualRolls ?? this.individualRolls,
      totalResult: totalResult ?? this.totalResult,
      rollType: rollType ?? this.rollType,
      context: context ?? this.context,
      timestamp: timestamp ?? this.timestamp,
      label: label ?? this.label,
      metadata: metadata ?? this.metadata,
    );
  }

  /// Convert to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'diceType': diceType.name,
      'quantity': quantity,
      'modifier': modifier,
      'individualRolls': individualRolls,
      'totalResult': totalResult,
      'rollType': rollType.name,
      'context': context.name,
      'timestamp': timestamp.toIso8601String(),
      'label': label,
      'metadata': metadata,
    };
  }

  /// Create from JSON map
  factory DiceRoll.fromJson(Map<String, dynamic> json) {
    return DiceRoll(
      id: json['id'],
      diceType: DiceType.values.firstWhere((d) => d.name == json['diceType']),
      quantity: json['quantity'],
      modifier: json['modifier'],
      individualRolls: List<int>.from(json['individualRolls']),
      totalResult: json['totalResult'],
      rollType: RollType.values.firstWhere((r) => r.name == json['rollType']),
      context: RollContext.values.firstWhere((c) => c.name == json['context']),
      timestamp: DateTime.parse(json['timestamp']),
      label: json['label'],
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  @override
  List<Object?> get props => [
        id,
        diceType,
        quantity,
        modifier,
        individualRolls,
        totalResult,
        rollType,
        context,
        timestamp,
        label,
        metadata,
      ];
}
