import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/dice_type.dart';
import '../models/dice_roll.dart';
import '../services/dice_roller_service.dart';

/// State class for dice roller
class DiceRollerState {
  final List<DiceRoll> rollHistory;
  final DiceType selectedDiceType;
  final int selectedQuantity;
  final int selectedModifier;
  final RollType selectedRollType;
  final RollContext selectedContext;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final bool animationEnabled;

  const DiceRollerState({
    this.rollHistory = const [],
    this.selectedDiceType = DiceType.d20,
    this.selectedQuantity = 1,
    this.selectedModifier = 0,
    this.selectedRollType = RollType.normal,
    this.selectedContext = RollContext.generic,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.animationEnabled = true,
  });

  DiceRollerState copyWith({
    List<DiceRoll>? rollHistory,
    DiceType? selectedDiceType,
    int? selectedQuantity,
    int? selectedModifier,
    RollType? selectedRollType,
    RollContext? selectedContext,
    bool? soundEnabled,
    bool? vibrationEnabled,
    bool? animationEnabled,
  }) {
    return DiceRollerState(
      rollHistory: rollHistory ?? this.rollHistory,
      selectedDiceType: selectedDiceType ?? this.selectedDiceType,
      selectedQuantity: selectedQuantity ?? this.selectedQuantity,
      selectedModifier: selectedModifier ?? this.selectedModifier,
      selectedRollType: selectedRollType ?? this.selectedRollType,
      selectedContext: selectedContext ?? this.selectedContext,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      animationEnabled: animationEnabled ?? this.animationEnabled,
    );
  }
}

/// Dice roller notifier
class DiceRollerNotifier extends StateNotifier<DiceRollerState> {
  DiceRollerNotifier() : super(const DiceRollerState());

  final DiceRollerService _diceService = DiceRollerService();

  /// Update selected dice type
  void setDiceType(DiceType diceType) {
    state = state.copyWith(selectedDiceType: diceType);
  }

  /// Update selected quantity
  void setQuantity(int quantity) {
    if (quantity > 0 && quantity <= 20) {
      state = state.copyWith(selectedQuantity: quantity);
    }
  }

  /// Update modifier
  void setModifier(int modifier) {
    if (modifier >= -50 && modifier <= 50) {
      state = state.copyWith(selectedModifier: modifier);
    }
  }

  /// Update roll type
  void setRollType(RollType rollType) {
    state = state.copyWith(selectedRollType: rollType);
  }

  /// Update roll context
  void setContext(RollContext context) {
    state = state.copyWith(selectedContext: context);
  }

  /// Toggle sound
  void toggleSound() {
    state = state.copyWith(soundEnabled: !state.soundEnabled);
  }

  /// Toggle vibration
  void toggleVibration() {
    state = state.copyWith(vibrationEnabled: !state.vibrationEnabled);
  }

  /// Toggle animations
  void toggleAnimation() {
    state = state.copyWith(animationEnabled: !state.animationEnabled);
  }

  /// Perform a roll based on current settings
  void rollDice({String? customLabel}) {
    DiceRoll roll;
    
    switch (state.selectedRollType) {
      case RollType.advantage:
        roll = _diceService.rollWithAdvantage(
          diceType: state.selectedDiceType,
          modifier: state.selectedModifier,
          context: state.selectedContext,
          label: customLabel,
        );
        break;
      case RollType.disadvantage:
        roll = _diceService.rollWithDisadvantage(
          diceType: state.selectedDiceType,
          modifier: state.selectedModifier,
          context: state.selectedContext,
          label: customLabel,
        );
        break;
      case RollType.exploding:
        roll = _diceService.rollExploding(
          diceType: state.selectedDiceType,
          quantity: state.selectedQuantity,
          modifier: state.selectedModifier,
          context: state.selectedContext,
          label: customLabel,
        );
        break;
      case RollType.dropLowest:
        roll = _diceService.rollDropLowest(
          diceType: state.selectedDiceType,
          quantity: state.selectedQuantity + 1, // Roll one extra to drop
          modifier: state.selectedModifier,
          context: state.selectedContext,
          label: customLabel,
        );
        break;
      case RollType.dropHighest:
        roll = _diceService.rollDropHighest(
          diceType: state.selectedDiceType,
          quantity: state.selectedQuantity + 1, // Roll one extra to drop
          modifier: state.selectedModifier,
          context: state.selectedContext,
          label: customLabel,
        );
        break;
      case RollType.reroll:
        roll = _diceService.rollWithReroll(
          diceType: state.selectedDiceType,
          quantity: state.selectedQuantity,
          modifier: state.selectedModifier,
          context: state.selectedContext,
          label: customLabel,
        );
        break;
      default:
        roll = _diceService.roll(
          diceType: state.selectedDiceType,
          quantity: state.selectedQuantity,
          modifier: state.selectedModifier,
          context: state.selectedContext,
          label: customLabel,
        );
    }

    _addToHistory(roll);
  }

  /// Roll with custom parameters
  void rollCustom({
    required DiceType diceType,
    required int quantity,
    int modifier = 0,
    RollType rollType = RollType.normal,
    RollContext context = RollContext.generic,
    String? label,
  }) {
    DiceRoll roll;
    
    switch (rollType) {
      case RollType.advantage:
        roll = _diceService.rollWithAdvantage(
          diceType: diceType,
          modifier: modifier,
          context: context,
          label: label,
        );
        break;
      case RollType.disadvantage:
        roll = _diceService.rollWithDisadvantage(
          diceType: diceType,
          modifier: modifier,
          context: context,
          label: label,
        );
        break;
      case RollType.exploding:
        roll = _diceService.rollExploding(
          diceType: diceType,
          quantity: quantity,
          modifier: modifier,
          context: context,
          label: label,
        );
        break;
      case RollType.dropLowest:
        roll = _diceService.rollDropLowest(
          diceType: diceType,
          quantity: quantity,
          modifier: modifier,
          context: context,
          label: label,
        );
        break;
      case RollType.dropHighest:
        roll = _diceService.rollDropHighest(
          diceType: diceType,
          quantity: quantity,
          modifier: modifier,
          context: context,
          label: label,
        );
        break;
      default:
        roll = _diceService.roll(
          diceType: diceType,
          quantity: quantity,
          modifier: modifier,
          context: context,
          label: label,
        );
    }

    _addToHistory(roll);
  }

  /// Quick roll methods
  void rollInitiative({int dexterityModifier = 0}) {
    final roll = _diceService.rollInitiative(dexterityModifier: dexterityModifier);
    _addToHistory(roll);
  }

  void rollDeathSave() {
    final roll = _diceService.rollDeathSave();
    _addToHistory(roll);
  }

  void rollHitDie({required DiceType hitDie, int constitutionModifier = 0}) {
    final roll = _diceService.rollHitDie(
      hitDie: hitDie,
      constitutionModifier: constitutionModifier,
    );
    _addToHistory(roll);
  }

  /// Generate ability scores
  void generateAbilityScores() {
    final rolls = _diceService.generateAbilityScores();
    final updatedHistory = [...state.rollHistory, ...rolls];
    state = state.copyWith(rollHistory: updatedHistory);
  }

  /// Add roll to history
  void _addToHistory(DiceRoll roll) {
    final updatedHistory = [roll, ...state.rollHistory];
    // Keep only last 100 rolls to prevent memory issues
    final trimmedHistory = updatedHistory.take(100).toList();
    state = state.copyWith(rollHistory: trimmedHistory);
  }

  /// Clear roll history
  void clearHistory() {
    state = state.copyWith(rollHistory: []);
  }

  /// Remove specific roll from history
  void removeRoll(String rollId) {
    final updatedHistory = state.rollHistory.where((roll) => roll.id != rollId).toList();
    state = state.copyWith(rollHistory: updatedHistory);
  }

  /// Get rolls by context
  List<DiceRoll> getRollsByContext(RollContext context) {
    return state.rollHistory.where((roll) => roll.context == context).toList();
  }

  /// Get recent rolls (last n rolls)
  List<DiceRoll> getRecentRolls(int count) {
    return state.rollHistory.take(count).toList();
  }

  /// Get statistics for a specific dice type
  Map<String, dynamic> getDiceStatistics(DiceType diceType) {
    final relevantRolls = state.rollHistory
        .where((roll) => roll.diceType == diceType)
        .toList();

    if (relevantRolls.isEmpty) return {};

    final results = relevantRolls.map((roll) => roll.totalResult).toList();
    final average = results.reduce((a, b) => a + b) / results.length;
    final highest = results.reduce((a, b) => a > b ? a : b);
    final lowest = results.reduce((a, b) => a < b ? a : b);
    final criticalSuccesses = relevantRolls.where((roll) => roll.hasCriticalSuccess).length;
    final criticalFailures = relevantRolls.where((roll) => roll.hasCriticalFailure).length;

    return {
      'totalRolls': relevantRolls.length,
      'average': average,
      'highest': highest,
      'lowest': lowest,
      'criticalSuccesses': criticalSuccesses,
      'criticalFailures': criticalFailures,
    };
  }
}

/// Provider for dice roller
final diceRollerProvider = StateNotifierProvider<DiceRollerNotifier, DiceRollerState>((ref) {
  return DiceRollerNotifier();
});

/// Convenience providers for specific parts of the state
final rollHistoryProvider = Provider<List<DiceRoll>>((ref) {
  return ref.watch(diceRollerProvider).rollHistory;
});

final selectedDiceTypeProvider = Provider<DiceType>((ref) {
  return ref.watch(diceRollerProvider).selectedDiceType;
});

final diceStatisticsProvider = Provider.family<Map<String, dynamic>, DiceType>((ref, diceType) {
  final notifier = ref.watch(diceRollerProvider.notifier);
  return notifier.getDiceStatistics(diceType);
});
