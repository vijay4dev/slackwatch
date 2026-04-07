import 'package:flutter/material.dart';
import 'package:slackwatch/app_states.dart';


class PulseIndicator extends StatefulWidget {
  final IdleStatus status;

  const PulseIndicator({super.key, required this.status});

  @override
  State<PulseIndicator> createState() => _PulseIndicatorState();
}

class _PulseIndicatorState extends State<PulseIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color get _color => switch (widget.status) {
        IdleStatus.watching => const Color(0xFF30D158),
        IdleStatus.idleDetected => const Color(0xFFFF9F0A),
        IdleStatus.triggered => const Color(0xFFFF453A),
      };

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (_, __) {
        return Stack(
          alignment: Alignment.center,
          children: [
            // Outer glow ring
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _color.withOpacity(0.15 * _pulseAnimation.value),
              ),
            ),
            // Inner circle
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _color.withOpacity(0.8 + 0.2 * _pulseAnimation.value),
                boxShadow: [
                  BoxShadow(
                    color: _color.withOpacity(0.5 * _pulseAnimation.value),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}