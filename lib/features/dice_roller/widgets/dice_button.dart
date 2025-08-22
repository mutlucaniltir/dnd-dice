import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../models/dice_type.dart';

class DiceButton extends StatefulWidget {
  final DiceType diceType;
  final bool isSelected;
  final bool isRolling;
  final VoidCallback onTap;
  final double size;
  final Color? color;

  const DiceButton({
    super.key,
    required this.diceType,
    required this.isSelected,
    required this.isRolling,
    required this.onTap,
    this.size = 80,
    this.color,
  });

  @override
  State<DiceButton> createState() => _DiceButtonState();
}

class _DiceButtonState extends State<DiceButton> with TickerProviderStateMixin {
  late AnimationController _rollController;
  late AnimationController _pulseController;
  
  @override
  void initState() {
    super.initState();
    _rollController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(DiceButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isRolling && !oldWidget.isRolling) {
      _startRollAnimation();
    }
    if (widget.isSelected && !oldWidget.isSelected) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isSelected && oldWidget.isSelected) {
      _pulseController.stop();
      _pulseController.reset();
    }
  }

  void _startRollAnimation() {
    _rollController.reset();
    _rollController.forward();
  }

  @override
  void dispose() {
    _rollController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Color get _diceColor {
    if (widget.color != null) return widget.color!;
    
    switch (widget.diceType) {
      case DiceType.d4:
        return Colors.red.shade600;
      case DiceType.d6:
        return Colors.blue.shade600;
      case DiceType.d8:
        return Colors.green.shade600;
      case DiceType.d10:
        return Colors.orange.shade600;
      case DiceType.d12:
        return Colors.purple.shade600;
      case DiceType.d20:
        return Colors.amber.shade700;
      case DiceType.d100:
        return Colors.indigo.shade600;
    }
  }

  IconData get _diceIcon {
    switch (widget.diceType) {
      case DiceType.d4:
        return Icons.change_history; // Triangle shape
      case DiceType.d6:
        return Icons.crop_square; // Square shape
      case DiceType.d8:
        return Icons.diamond; // Diamond shape
      case DiceType.d10:
        return Icons.pentagon; // Pentagon-like
      case DiceType.d12:
        return Icons.hexagon; // Hexagon
      case DiceType.d20:
        return Icons.scatter_plot; // Complex shape
      case DiceType.d100:
        return Icons.percent; // Percentage symbol
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_rollController, _pulseController]),
      builder: (context, child) {
        final rollRotation = _rollController.value * 2 * 3.14159 * 3; // 3 full rotations
        final pulseScale = 1.0 + (_pulseController.value * 0.1);
        
        return GestureDetector(
          onTap: widget.onTap,
          child: Transform.scale(
            scale: pulseScale,
            child: Transform.rotate(
              angle: rollRotation,
              child: Container(
                width: widget.size,
                height: widget.size,
                decoration: BoxDecoration(
                  color: _diceColor,
                  borderRadius: BorderRadius.circular(widget.size * 0.15),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _diceColor.withOpacity(0.8),
                      _diceColor,
                      _diceColor.withOpacity(0.6),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _diceColor.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                    if (widget.isSelected)
                      BoxShadow(
                        color: _diceColor.withOpacity(0.5),
                        blurRadius: 15,
                        spreadRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                  ],
                  border: widget.isSelected
                      ? Border.all(
                          color: Colors.white,
                          width: 2,
                        )
                      : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _diceIcon,
                      color: Colors.white,
                      size: widget.size * 0.3,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      widget.diceType.displayName,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: widget.size * 0.12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 3D-style dice widget with more realistic appearance
class Dice3D extends StatelessWidget {
  final DiceType diceType;
  final int? currentValue;
  final double size;
  final bool isRolling;

  const Dice3D({
    super.key,
    required this.diceType,
    this.currentValue,
    this.size = 100,
    this.isRolling = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(size * 0.1),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF5F5F5),
            Colors.white,
            Color(0xFFE0E0E0),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(3, 3),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.8),
            blurRadius: 5,
            offset: const Offset(-2, -2),
          ),
        ],
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1,
        ),
      ),
      child: Stack(
        children: [
          // Dice dots or value
          if (currentValue != null)
            Center(
              child: _buildDiceValue(),
            ),
          // Shine effect
          Positioned(
            top: size * 0.1,
            left: size * 0.1,
            child: Container(
              width: size * 0.3,
              height: size * 0.15,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.4),
                borderRadius: BorderRadius.circular(size * 0.05),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiceValue() {
    if (diceType == DiceType.d6 && currentValue != null && currentValue! <= 6) {
      return _buildDots(currentValue!);
    } else {
      return Text(
        currentValue?.toString() ?? '?',
        style: TextStyle(
          fontSize: size * 0.3,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      );
    }
  }

  Widget _buildDots(int value) {
    final dotSize = size * 0.08;
    final spacing = size * 0.12;
    
    switch (value) {
      case 1:
        return Container(
          width: dotSize,
          height: dotSize,
          decoration: const BoxDecoration(
            color: Colors.black87,
            shape: BoxShape.circle,
          ),
        );
      case 2:
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
            Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
          ],
        );
      case 3:
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
            Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
            Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
          ],
        );
      case 4:
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
              ],
            ),
          ],
        );
      case 5:
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
              ],
            ),
            Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
              ],
            ),
          ],
        );
      case 6:
        return Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
                Container(width: dotSize, height: dotSize, decoration: const BoxDecoration(color: Colors.black87, shape: BoxShape.circle)),
              ],
            ),
          ],
        );
      default:
        return Text(
          value.toString(),
          style: TextStyle(
            fontSize: size * 0.3,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        );
    }
  }
}
