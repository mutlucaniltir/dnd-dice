import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/dice_type.dart';
import '../../../models/dice_roll.dart';
import '../../../providers/dice_roller_provider.dart';
import '../widgets/dice_button.dart';
import '../widgets/roll_history_widget.dart';

class DiceRollerScreen extends ConsumerStatefulWidget {
  const DiceRollerScreen({super.key});

  @override
  ConsumerState<DiceRollerScreen> createState() => _DiceRollerScreenState();
}

class _DiceRollerScreenState extends ConsumerState<DiceRollerScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isRolling = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _performRoll() async {
    if (_isRolling) return;

    setState(() {
      _isRolling = true;
    });

    // Add haptic feedback
    HapticFeedback.mediumImpact();

    // Simulate roll animation delay
    await Future.delayed(const Duration(milliseconds: 800));

    // Perform the actual roll
    ref.read(diceRollerProvider.notifier).rollDice();

    setState(() {
      _isRolling = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(diceRollerProvider);
    final notifier = ref.read(diceRollerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'D&D Dice Roller',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.casino), text: 'Roller'),
            Tab(icon: Icon(Icons.history), text: 'History'),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(state.soundEnabled ? Icons.volume_up : Icons.volume_off),
            onPressed: notifier.toggleSound,
          ),
          IconButton(
            icon: Icon(state.vibrationEnabled ? Icons.vibration : Icons.phone_android),
            onPressed: notifier.toggleVibration,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'clear_history':
                  _showClearHistoryDialog();
                  break;
                case 'generate_abilities':
                  notifier.generateAbilityScores();
                  _showAbilityScoresDialog();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'clear_history',
                child: Row(
                  children: [
                    Icon(Icons.clear_all),
                    SizedBox(width: 8),
                    Text('Clear History'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'generate_abilities',
                child: Row(
                  children: [
                    Icon(Icons.casino),
                    SizedBox(width: 8),
                    Text('Generate Ability Scores'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildRollerTab(state, notifier),
          _buildHistoryTab(state, notifier),
        ],
      ),
    );
  }

  Widget _buildRollerTab(DiceRollerState state, DiceRollerNotifier notifier) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildResultDisplay(state),
          const SizedBox(height: 24),
          _buildDiceSelection(state, notifier),
          const SizedBox(height: 24),
          _buildRollControls(state, notifier),
          const SizedBox(height: 24),
          _buildQuickActions(notifier),
          const SizedBox(height: 24),
          _buildRecentRolls(state, notifier),
        ],
      ),
    );
  }

  Widget _buildHistoryTab(DiceRollerState state, DiceRollerNotifier notifier) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: RollHistoryWidget(
        rolls: state.rollHistory,
        onClear: () => _showClearHistoryDialog(),
        onRemoveRoll: notifier.removeRoll,
      ),
    );
  }

  Widget _buildResultDisplay(DiceRollerState state) {
    if (state.rollHistory.isEmpty) {
      return _buildEmptyResult();
    }

    final lastRoll = state.rollHistory.first;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _getResultGradient(lastRoll),
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                lastRoll.totalResult.toString(),
                style: const TextStyle(
                  fontSize: 64,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              if (lastRoll.isNatural20)
                const Icon(
                  Icons.star,
                  color: Colors.amber,
                  size: 32,
                ).animate().scale(duration: const Duration(milliseconds: 500))
                    .then().shake()
              else if (lastRoll.isNatural1)
                Icon(
                  Icons.warning,
                  color: Colors.red.shade300,
                  size: 32,
                ).animate().shake(duration: const Duration(milliseconds: 500)),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            lastRoll.formula,
            style: const TextStyle(
              fontSize: 24,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (lastRoll.label != null) ...[
            const SizedBox(height: 4),
            Text(
              lastRoll.label!,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.white60,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            'Individual: ${lastRoll.individualRolls.join(", ")}',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.white60,
            ),
          ),
        ],
      ),
    ).animate().scale(duration: const Duration(milliseconds: 300));
  }

  Widget _buildEmptyResult() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade300, width: 2, style: BorderStyle.solid),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.casino_outlined,
            size: 48,
            color: Colors.grey,
          ),
          SizedBox(height: 16),
          Text(
            'Roll your first die!',
            style: TextStyle(
              fontSize: 24,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiceSelection(DiceRollerState state, DiceRollerNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Dice',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: DiceType.standardDice.length,
            separatorBuilder: (context, index) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final diceType = DiceType.standardDice[index];
              return DiceButton(
                diceType: diceType,
                isSelected: state.selectedDiceType == diceType,
                isRolling: _isRolling && state.selectedDiceType == diceType,
                onTap: () => notifier.setDiceType(diceType),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRollControls(DiceRollerState state, DiceRollerNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Roll Settings',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            // Quantity
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Quantity'),
                  Row(
                    children: [
                      IconButton(
                        onPressed: state.selectedQuantity > 1
                            ? () => notifier.setQuantity(state.selectedQuantity - 1)
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Text(
                        state.selectedQuantity.toString(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: state.selectedQuantity < 20
                            ? () => notifier.setQuantity(state.selectedQuantity + 1)
                            : null,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Modifier
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Modifier'),
                  Row(
                    children: [
                      IconButton(
                        onPressed: state.selectedModifier > -50
                            ? () => notifier.setModifier(state.selectedModifier - 1)
                            : null,
                        icon: const Icon(Icons.remove),
                      ),
                      Text(
                        state.selectedModifier >= 0
                            ? '+${state.selectedModifier}'
                            : state.selectedModifier.toString(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        onPressed: state.selectedModifier < 50
                            ? () => notifier.setModifier(state.selectedModifier + 1)
                            : null,
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Roll Type
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Roll Type'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: RollType.values.map((rollType) {
                final isSelected = state.selectedRollType == rollType;
                return FilterChip(
                  label: Text(_getRollTypeLabel(rollType)),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      notifier.setRollType(rollType);
                    }
                  },
                );
              }).toList(),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Roll Button
        SizedBox(
          width: double.infinity,
          height: 64,
          child: ElevatedButton.icon(
            onPressed: _isRolling ? null : _performRoll,
            icon: _isRolling
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.casino, size: 24),
            label: Text(
              _isRolling ? 'Rolling...' : 'Roll Dice',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(DiceRollerNotifier notifier) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _quickActionButton(
                'Initiative',
                Icons.speed,
                Colors.blue,
                () => notifier.rollInitiative(),
              ),
              const SizedBox(width: 8),
              _quickActionButton(
                'Death Save',
                Icons.favorite,
                Colors.red,
                () => notifier.rollDeathSave(),
              ),
              const SizedBox(width: 8),
              _quickActionButton(
                'Hit Die (d8)',
                Icons.healing,
                Colors.green,
                () => notifier.rollHitDie(hitDie: DiceType.d8),
              ),
              const SizedBox(width: 8),
              _quickActionButton(
                'Ability Scores',
                Icons.casino,
                Colors.purple,
                () {
                  notifier.generateAbilityScores();
                  _showAbilityScoresDialog();
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _quickActionButton(
    String label,
    IconData icon,
    Color color,
    VoidCallback onPressed,
  ) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 16),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildRecentRolls(DiceRollerState state, DiceRollerNotifier notifier) {
    if (state.rollHistory.length <= 1) return const SizedBox.shrink();

    final recentRolls = state.rollHistory.skip(1).take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Rolls',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: recentRolls.length,
            separatorBuilder: (context, index) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final roll = recentRolls[index];
              return Container(
                width: 80,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.outline.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      roll.totalResult.toString(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      roll.formula,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  List<Color> _getResultGradient(DiceRoll roll) {
    if (roll.isNatural20) {
      return [Colors.green.shade400, Colors.green.shade600];
    } else if (roll.isNatural1) {
      return [Colors.red.shade400, Colors.red.shade600];
    } else if (roll.hasCriticalSuccess) {
      return [Colors.amber.shade400, Colors.amber.shade600];
    } else if (roll.hasCriticalFailure) {
      return [Colors.orange.shade400, Colors.orange.shade600];
    } else {
      return [Colors.blue.shade400, Colors.blue.shade600];
    }
  }

  String _getRollTypeLabel(RollType rollType) {
    switch (rollType) {
      case RollType.normal:
        return 'Normal';
      case RollType.advantage:
        return 'Advantage';
      case RollType.disadvantage:
        return 'Disadvantage';
      case RollType.exploding:
        return 'Exploding';
      case RollType.reroll:
        return 'Reroll 1-2';
      case RollType.dropLowest:
        return 'Drop Lowest';
      case RollType.dropHighest:
        return 'Drop Highest';
    }
  }

  void _showClearHistoryDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear History'),
        content: const Text('Are you sure you want to clear all roll history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              ref.read(diceRollerProvider.notifier).clearHistory();
              Navigator.of(context).pop();
            },
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  void _showAbilityScoresDialog() {
    final abilityRolls = ref.read(diceRollerProvider.notifier).getRecentRolls(6)
        .where((roll) => roll.context == RollContext.abilityCheck)
        .take(6)
        .toList();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ability Scores Generated'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Your rolled ability scores:'),
            const SizedBox(height: 16),
            ...abilityRolls.map((roll) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${roll.formula}:'),
                      Text(
                        roll.totalResult.toString(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                )),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}
