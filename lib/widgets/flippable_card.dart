import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A card that flips 180° on the Y axis when its [isFlipped] state changes.
///
/// Uses a perspective Matrix4 for a proper 3D look (not a flat scale).
/// Back face is mirror-flipped so text reads correctly after the rotation.
class FlippableCard extends StatefulWidget {
  final Widget front;
  final Widget back;
  final bool isFlipped;
  final Duration duration;

  const FlippableCard({
    super.key,
    required this.front,
    required this.back,
    required this.isFlipped,
    this.duration = const Duration(milliseconds: 600),
  });

  @override
  State<FlippableCard> createState() => _FlippableCardState();
}

class _FlippableCardState extends State<FlippableCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic);
    if (widget.isFlipped) _controller.value = 1;
  }

  @override
  void didUpdateWidget(FlippableCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFlipped != oldWidget.isFlipped) {
      if (widget.isFlipped) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, _) {
        final angle = _animation.value * math.pi;
        // Show front when less than halfway through the rotation, back otherwise.
        final showFront = _animation.value < 0.5;

        // Add perspective so the flip looks 3D, not squashed.
        final transform = Matrix4.identity()
          ..setEntry(3, 2, 0.0015) // perspective depth
          ..rotateY(angle);

        return Transform(
          alignment: Alignment.center,
          transform: transform,
          child: showFront
              ? widget.front
              // Mirror the back face horizontally so its content isn't reversed
              // once the card is flipped past 90°.
              : Transform(
                  alignment: Alignment.center,
                  transform: Matrix4.identity()..rotateY(math.pi),
                  child: widget.back,
                ),
        );
      },
    );
  }
}