import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:intl/intl.dart';
import '../../../models/dice_roll.dart';

class RollHistoryWidget extends StatelessWidget {
  final List<DiceRoll> rolls;
  final VoidCallback? onClear;
  final Function(String)? onRemoveRoll;
  final bool showDetails;

  const RollHistoryWidget({
    super.key,
    required this.rolls,
    this.onClear,
    this.onRemoveRoll,
    this.showDetails = true,
  });

  @override
  Widget build(BuildContext context) {
    if (rolls.isEmpty) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            itemCount: rolls.length,
            itemBuilder: (context, index) {
              final roll = rolls[index];
              return RollHistoryItem(
                roll: roll,
                onRemove: onRemoveRoll != null ? () => onRemoveRoll!(roll.id) : null,
                showDetails: showDetails,
              ).animate().slideX(
                begin: index % 2 == 0 ? -1 : 1,
                delay: Duration(milliseconds: index * 50),
                duration: const Duration(milliseconds: 300),
              ).fadeIn();
            },
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Roll History (${rolls.length})',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (onClear != null && rolls.isNotEmpty)
          TextButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.clear_all, size: 18),
            label: const Text('Clear'),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red.shade600,
            ),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.casino_outlined,
            size: 64,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 16),
          Text(
            'No rolls yet',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start rolling dice to see your history',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }
}

class RollHistoryItem extends StatelessWidget {
  final DiceRoll roll;
  final VoidCallback? onRemove;
  final bool showDetails;

  const RollHistoryItem({
    super.key,
    required this.roll,
    this.onRemove,
    this.showDetails = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Dismissible(
        key: Key(roll.id),
        direction: onRemove != null ? DismissDirection.endToStart : DismissDirection.none,
        onDismissed: onRemove != null ? (_) => onRemove!() : null,
        background: Container(
          color: Colors.red.shade400,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: const Icon(
            Icons.delete,
            color: Colors.white,
          ),
        ),
        child: ListTile(
          leading: _buildResultBadge(),
          title: _buildTitle(),
          subtitle: showDetails ? _buildSubtitle() : null,
          trailing: _buildTrailing(context),
        ),
      ),
    );
  }

  Widget _buildResultBadge() {
    Color badgeColor;
    Color textColor = Colors.white;

    if (roll.isNatural20) {
      badgeColor = Colors.green.shade600;
    } else if (roll.isNatural1) {
      badgeColor = Colors.red.shade600;
    } else if (roll.hasCriticalSuccess) {
      badgeColor = Colors.amber.shade600;
    } else if (roll.hasCriticalFailure) {
      badgeColor = Colors.orange.shade600;
    } else {
      badgeColor = Colors.blue.shade600;
    }

    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: badgeColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: badgeColor.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center(
        child: Text(
          roll.totalResult.toString(),
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Row(
      children: [
        Text(
          roll.formula,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        const SizedBox(width: 8),
        _buildRollTypeChip(),
        if (roll.label != null) ...[
          const SizedBox(width: 8),
          Text(
            '• ${roll.label}',
            style: const TextStyle(
              fontStyle: FontStyle.italic,
              color: Colors.grey,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildRollTypeChip() {
    if (roll.rollType == RollType.normal) return const SizedBox.shrink();

    String label;
    Color color;

    switch (roll.rollType) {
      case RollType.advantage:
        label = 'ADV';
        color = Colors.green.shade700;
        break;
      case RollType.disadvantage:
        label = 'DIS';
        color = Colors.red.shade700;
        break;
      case RollType.exploding:
        label = 'EXP';
        color = Colors.orange.shade700;
        break;
      case RollType.dropLowest:
        label = 'DL';
        color = Colors.blue.shade700;
        break;
      case RollType.dropHighest:
        label = 'DH';
        color = Colors.purple.shade700;
        break;
      case RollType.reroll:
        label = 'RR';
        color = Colors.teal.shade700;
        break;
      default:
        return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildSubtitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Individual: ${roll.individualRolls.join(", ")}',
          style: const TextStyle(fontSize: 12),
        ),
        if (roll.context != RollContext.generic)
          Text(
            'Context: ${_getContextDisplayName(roll.context)}',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        _buildSpecialInfo(),
      ],
    );
  }

  Widget _buildSpecialInfo() {
    if (roll.metadata == null || roll.metadata!.isEmpty) {
      return const SizedBox.shrink();
    }

    final List<Widget> infoWidgets = [];

    // Advantage/Disadvantage info
    if (roll.rollType == RollType.advantage && roll.metadata!.containsKey('advantageRolls')) {
      final rolls = roll.metadata!['advantageRolls'] as List<int>;
      infoWidgets.add(
        Text(
          'Advantage rolls: ${rolls.join(", ")}',
          style: TextStyle(
            fontSize: 11,
            color: Colors.green.shade600,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    } else if (roll.rollType == RollType.disadvantage && roll.metadata!.containsKey('disadvantageRolls')) {
      final rolls = roll.metadata!['disadvantageRolls'] as List<int>;
      infoWidgets.add(
        Text(
          'Disadvantage rolls: ${rolls.join(", ")}',
          style: TextStyle(
            fontSize: 11,
            color: Colors.red.shade600,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    // Dropped dice info
    if (roll.metadata!.containsKey('droppedRolls')) {
      final dropped = roll.metadata!['droppedRolls'] as List<int>;
      infoWidgets.add(
        Text(
          'Dropped: ${dropped.join(", ")}',
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
            fontStyle: FontStyle.italic,
          ),
        ),
      );
    }

    // Explosion info
    if (roll.metadata!.containsKey('totalExplosions') && roll.metadata!['totalExplosions'] > 0) {
      final explosions = roll.metadata!['totalExplosions'] as int;
      infoWidgets.add(
        Text(
          'Explosions: $explosions',
          style: TextStyle(
            fontSize: 11,
            color: Colors.orange.shade600,
            fontWeight: FontWeight.bold,
          ),
        ),
      );
    }

    if (infoWidgets.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: infoWidgets,
    );
  }

  Widget _buildTrailing(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          DateFormat.Hm().format(roll.timestamp),
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
        if (roll.isNatural20)
          const Icon(
            Icons.star,
            color: Colors.amber,
            size: 16,
          )
        else if (roll.isNatural1)
          Icon(
            Icons.warning,
            color: Colors.red.shade600,
            size: 16,
          ),
      ],
    );
  }

  String _getContextDisplayName(RollContext context) {
    switch (context) {
      case RollContext.generic:
        return 'Generic';
      case RollContext.attack:
        return 'Attack';
      case RollContext.damage:
        return 'Damage';
      case RollContext.savingThrow:
        return 'Saving Throw';
      case RollContext.skillCheck:
        return 'Skill Check';
      case RollContext.abilityCheck:
        return 'Ability Check';
      case RollContext.initiative:
        return 'Initiative';
      case RollContext.hitDie:
        return 'Hit Die';
      case RollContext.deathSave:
        return 'Death Save';
    }
  }
}
