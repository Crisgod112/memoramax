import 'dart:math';
import 'package:flutter/material.dart';
import '../models/card_model.dart';

class CardWidget extends StatefulWidget {
  final CardModel card;
  final VoidCallback onTap;

  const CardWidget({
    Key? key,
    required this.card,
    required this.onTap,
  }) : super(key: key);

  @override
  State<CardWidget> createState() => _CardWidgetState();
}

class _CardWidgetState extends State<CardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      lowerBound: 0.95,
      upperBound: 1.0,
      value: 1.0,
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _scaleController.reverse(),
      onTapUp: (_) {
        _scaleController.forward();
        widget.onTap();
      },
      onTapCancel: () => _scaleController.forward(),
      child: ScaleTransition(
        scale: _scaleController,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          transitionBuilder: (Widget child, Animation<double> animation) {
            final rotate = Tween(begin: pi, end: 0.0).animate(animation);
            return AnimatedBuilder(
              animation: rotate,
              child: child,
              builder: (context, childWidget) {
                // childWidget puede ser front o back (tienen keys diferentes)
                final isUnder =
                    (ValueKey(widget.card.isFlipped) != childWidget?.key);
                final tilt = ((animation.value - 0.5).abs() - 0.5) * 0.003;
                final value = isUnder ? min(rotate.value, pi / 2) : rotate.value;

                return Transform(
                  transform: Matrix4.rotationY(value)..setEntry(3, 0, tilt),
                  alignment: Alignment.center,
                  child: childWidget,
                );
              },
            );
          },
          child: widget.card.isFlipped || widget.card.isMatched
              ? _buildFrontCard()
              : _buildBackCard(),
        ),
      ),
    );
  }

  Widget _buildFrontCard() {
    return Container(
      key: const ValueKey(true),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(3, 3))
        ],
      ),
      alignment: Alignment.center,
      child: Text(
        widget.card.content,
        style: const TextStyle(fontSize: 32),
      ),
    );
  }

  Widget _buildBackCard() {
    return Container(
      key: const ValueKey(false),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(color: Colors.black38, blurRadius: 6, offset: Offset(3, 3))
        ],
      ),
      alignment: Alignment.center,
      child: const Text(
        "❓",
        style: TextStyle(fontSize: 32, color: Colors.white),
      ),
    );
  }
}
