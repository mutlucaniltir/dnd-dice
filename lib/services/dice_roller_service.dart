import 'dart:math';
import '../models/dice_type.dart';
import '../models/dice_roll.dart';

/// Comprehensive dice rolling service with advanced D&D mechanics
class DiceRollerService {
  static final DiceRollerService _instance = DiceRollerService._internal();
  factory DiceRollerService() => _instance;
  DiceRollerService._internal();

  final Random _random = Random();

  /// Roll a single die of the specified type
  int rollSingle(DiceType diceType) {
    return _random.nextInt(diceType.sides) + 1;
  }

  /// Roll multiple dice of the same type
  List<int> rollMultiple(DiceType diceType, int quantity) {
    return List.generate(quantity, (_) => rollSingle(diceType));
  }

  /// Basic dice roll with modifier
  DiceRoll roll({
    required DiceType diceType,
    int quantity = 1,
    int modifier = 0,
    RollContext context = RollContext.generic,
    String? label,
  }) {
    final rolls = rollMultiple(diceType, quantity);
    
    return DiceRoll.create(
      diceType: diceType,
      quantity: quantity,
      individualRolls: rolls,
      modifier: modifier,
      rollType: RollType.normal,
      context: context,
      label: label,
    );
  }

  /// Roll with advantage (roll twice, take higher)
  DiceRoll rollWithAdvantage({
    required DiceType diceType,
    int modifier = 0,
    RollContext context = RollContext.generic,
    String? label,
  }) {
    final roll1 = rollSingle(diceType);
    final roll2 = rollSingle(diceType);
    final higherRoll = roll1 > roll2 ? roll1 : roll2;
    
    return DiceRoll.create(
      diceType: diceType,
      quantity: 1,
      individualRolls: [higherRoll],
      modifier: modifier,
      rollType: RollType.advantage,
      context: context,
      label: label,
      metadata: {
        'advantageRolls': [roll1, roll2],
        'selectedRoll': higherRoll,
      },
    );
  }

  /// Roll with disadvantage (roll twice, take lower)
  DiceRoll rollWithDisadvantage({
    required DiceType diceType,
    int modifier = 0,
    RollContext context = RollContext.generic,
    String? label,
  }) {
    final roll1 = rollSingle(diceType);
    final roll2 = rollSingle(diceType);
    final lowerRoll = roll1 < roll2 ? roll1 : roll2;
    
    return DiceRoll.create(
      diceType: diceType,
      quantity: 1,
      individualRolls: [lowerRoll],
      modifier: modifier,
      rollType: RollType.disadvantage,
      context: context,
      label: label,
      metadata: {
        'disadvantageRolls': [roll1, roll2],
        'selectedRoll': lowerRoll,
      },
    );
  }

  /// Exploding dice (reroll on max value)
  DiceRoll rollExploding({
    required DiceType diceType,
    int quantity = 1,
    int modifier = 0,
    int maxExplosions = 10, // Prevent infinite loops
    RollContext context = RollContext.generic,
    String? label,
  }) {
    List<int> allRolls = [];
    List<int> explosionChain = [];
    
    for (int i = 0; i < quantity; i++) {
      int roll = rollSingle(diceType);
      allRolls.add(roll);
      int explosions = 0;
      
      // Keep rolling while we get max value and haven't hit explosion limit
      while (roll == diceType.maxRoll && explosions < maxExplosions) {
        explosions++;
        roll = rollSingle(diceType);
        allRolls.add(roll);
        explosionChain.add(roll);
      }
    }
    
    return DiceRoll.create(
      diceType: diceType,
      quantity: quantity,
      individualRolls: allRolls,
      modifier: modifier,
      rollType: RollType.exploding,
      context: context,
      label: label,
      metadata: {
        'explosions': explosionChain,
        'totalExplosions': explosionChain.length,
      },
    );
  }

  /// Roll with reroll on specific values (e.g., reroll 1s and 2s)
  DiceRoll rollWithReroll({
    required DiceType diceType,
    int quantity = 1,
    int modifier = 0,
    List<int> rerollValues = const [1, 2],
    bool rerollOnce = true, // If true, only reroll once per die
    RollContext context = RollContext.generic,
    String? label,
  }) {
    List<int> finalRolls = [];
    List<int> rerolledValues = [];
    
    for (int i = 0; i < quantity; i++) {
      int roll = rollSingle(diceType);
      bool hasRerolled = false;
      
      // Reroll if the value is in the reroll list
      while (rerollValues.contains(roll) && (!rerollOnce || !hasRerolled)) {
        rerolledValues.add(roll);
        roll = rollSingle(diceType);
        hasRerolled = true;
      }
      
      finalRolls.add(roll);
    }
    
    return DiceRoll.create(
      diceType: diceType,
      quantity: quantity,
      individualRolls: finalRolls,
      modifier: modifier,
      rollType: RollType.reroll,
      context: context,
      label: label,
      metadata: {
        'rerollValues': rerollValues,
        'rerolledDice': rerolledValues,
        'rerollOnce': rerollOnce,
      },
    );
  }

  /// Roll and drop lowest dice (e.g., roll 4d6 drop lowest for ability scores)
  DiceRoll rollDropLowest({
    required DiceType diceType,
    required int quantity,
    int dropCount = 1,
    int modifier = 0,
    RollContext context = RollContext.generic,
    String? label,
  }) {
    if (dropCount >= quantity) {
      throw ArgumentError('Cannot drop $dropCount dice from $quantity dice');
    }
    
    final allRolls = rollMultiple(diceType, quantity);
    final sortedRolls = List<int>.from(allRolls)..sort();
    final keptRolls = sortedRolls.skip(dropCount).toList();
    final droppedRolls = sortedRolls.take(dropCount).toList();
    
    return DiceRoll.create(
      diceType: diceType,
      quantity: keptRolls.length,
      individualRolls: keptRolls,
      modifier: modifier,
      rollType: RollType.dropLowest,
      context: context,
      label: label,
      metadata: {
        'allRolls': allRolls,
        'droppedRolls': droppedRolls,
        'dropCount': dropCount,
      },
    );
  }

  /// Roll and drop highest dice
  DiceRoll rollDropHighest({
    required DiceType diceType,
    required int quantity,
    int dropCount = 1,
    int modifier = 0,
    RollContext context = RollContext.generic,
    String? label,
  }) {
    if (dropCount >= quantity) {
      throw ArgumentError('Cannot drop $dropCount dice from $quantity dice');
    }
    
    final allRolls = rollMultiple(diceType, quantity);
    final sortedRolls = List<int>.from(allRolls)..sort();
    final keptRolls = sortedRolls.take(quantity - dropCount).toList();
    final droppedRolls = sortedRolls.skip(quantity - dropCount).toList();
    
    return DiceRoll.create(
      diceType: diceType,
      quantity: keptRolls.length,
      individualRolls: keptRolls,
      modifier: modifier,
      rollType: RollType.dropHighest,
      context: context,
      label: label,
      metadata: {
        'allRolls': allRolls,
        'droppedRolls': droppedRolls,
        'dropCount': dropCount,
      },
    );
  }

  /// Parse and roll complex dice expressions (e.g., "2d8+1d6+3")
  List<DiceRoll> parseAndRoll(String expression, {
    RollContext context = RollContext.generic,
    String? label,
  }) {
    // Simple parser for basic expressions
    // This is a basic implementation - a full parser would be more complex
    final rolls = <DiceRoll>[];
    final parts = expression.toLowerCase().replaceAll(' ', '').split(RegExp(r'[+\-]'));
    
    for (int i = 0; i < parts.length; i++) {
      final part = parts[i];
      
      if (part.contains('d')) {
        final diceParts = part.split('d');
        if (diceParts.length == 2) {
          final quantity = int.tryParse(diceParts[0]) ?? 1;
          final sides = int.tryParse(diceParts[1]);
          
          if (sides != null) {
            final diceType = DiceType.values.firstWhere(
              (d) => d.sides == sides,
              orElse: () => throw ArgumentError('Unsupported dice type: d$sides'),
            );
            
            rolls.add(roll(
              diceType: diceType,
              quantity: quantity,
              context: context,
              label: label,
            ));
          }
        }
      } else {
        // Handle pure modifiers
        final modifier = int.tryParse(part);
        if (modifier != null && rolls.isNotEmpty) {
          final lastRoll = rolls.removeLast();
          rolls.add(lastRoll.copyWith(
            modifier: lastRoll.modifier + modifier,
            totalResult: lastRoll.diceSum + lastRoll.modifier + modifier,
          ));
        }
      }
    }
    
    return rolls;
  }

  /// Generate ability scores using 4d6 drop lowest
  List<DiceRoll> generateAbilityScores() {
    return List.generate(6, (_) => rollDropLowest(
      diceType: DiceType.d6,
      quantity: 4,
      dropCount: 1,
      context: RollContext.abilityCheck,
      label: 'Ability Score',
    ));
  }

  /// Roll initiative
  DiceRoll rollInitiative({int dexterityModifier = 0}) {
    return roll(
      diceType: DiceType.d20,
      modifier: dexterityModifier,
      context: RollContext.initiative,
      label: 'Initiative',
    );
  }

  /// Roll a death saving throw
  DiceRoll rollDeathSave() {
    return roll(
      diceType: DiceType.d20,
      context: RollContext.deathSave,
      label: 'Death Saving Throw',
    );
  }

  /// Roll hit die for healing
  DiceRoll rollHitDie({
    required DiceType hitDie,
    int constitutionModifier = 0,
  }) {
    return roll(
      diceType: hitDie,
      modifier: constitutionModifier,
      context: RollContext.hitDie,
      label: 'Hit Die',
    );
  }
}
