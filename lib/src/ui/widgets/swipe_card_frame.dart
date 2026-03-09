import 'package:flutter/material.dart';

class SwipeCardFrame extends StatefulWidget {
  const SwipeCardFrame({
    super.key,
    required this.child,
    required this.onSwipeLeft,
    required this.onSwipeRight,
  });

  final Widget child;
  final VoidCallback onSwipeLeft;
  final VoidCallback onSwipeRight;

  @override
  State<SwipeCardFrame> createState() => _SwipeCardFrameState();
}

class _SwipeCardFrameState extends State<SwipeCardFrame> {
  double _dx = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragUpdate: (details) {
        setState(() {
          _dx += details.delta.dx;
        });
      },
      onHorizontalDragEnd: (_) {
        if (_dx > 120) {
          widget.onSwipeRight();
        } else if (_dx < -120) {
          widget.onSwipeLeft();
        }
        setState(() {
          _dx = 0;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOut,
        transform: Matrix4.identity()
          ..translate(_dx)
          ..rotateZ(_dx * 0.0007),
        child: widget.child,
      ),
    );
  }
}
