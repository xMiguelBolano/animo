import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  const AnimatedBackground({super.key, required this.child});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller1;
  late AnimationController _controller2;
  late AnimationController _controller3;

  @override
  void initState() {
    super.initState();
    _controller1 = AnimationController(
      duration: const Duration(seconds: 8),
      vsync: this,
    )..repeat(reverse: true);

    _controller2 = AnimationController(
      duration: const Duration(seconds: 12),
      vsync: this,
    )..repeat(reverse: true);

    _controller3 = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller1.dispose();
    _controller2.dispose();
    _controller3.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: AppTheme.backgroundGradient,
      ),
      child: Stack(
        children: [
          // Blob 1 - terracota
          AnimatedBuilder(
            animation: _controller1,
            builder: (_, __) => Positioned(
              top: -60 + (_controller1.value * 40),
              right: -80 + (_controller1.value * 30),
              child: _Blob(
                size: 280,
                color: AppTheme.primary.withOpacity(0.12),
                borderRadius: _buildBorderRadius(_controller1.value, 0),
              ),
            ),
          ),
          // Blob 2 - lavanda
          AnimatedBuilder(
            animation: _controller2,
            builder: (_, __) => Positioned(
              bottom: 80 - (_controller2.value * 50),
              left: -100 + (_controller2.value * 40),
              child: _Blob(
                size: 320,
                color: AppTheme.accent.withOpacity(0.14),
                borderRadius: _buildBorderRadius(_controller2.value, 1),
              ),
            ),
          ),
          // Blob 3 - azul grisáceo
          AnimatedBuilder(
            animation: _controller3,
            builder: (_, __) => Positioned(
              top: 200 + (_controller3.value * 60),
              right: -60 + (_controller3.value * 20),
              child: _Blob(
                size: 200,
                color: AppTheme.secondary.withOpacity(0.10),
                borderRadius: _buildBorderRadius(_controller3.value, 2),
              ),
            ),
          ),
          // Contenido
          widget.child,
        ],
      ),
    );
  }

  BorderRadius _buildBorderRadius(double value, int seed) {
    final offsets = [0.0, 0.33, 0.66];
    final offset = offsets[seed % offsets.length];
    final v = (value + offset) % 1.0;
    return BorderRadius.only(
      topLeft: Radius.circular(30 + sin(v * pi * 2) * 20),
      topRight: Radius.circular(60 + cos(v * pi * 2) * 20),
      bottomLeft: Radius.circular(50 + sin(v * pi * 2 + 1) * 20),
      bottomRight: Radius.circular(40 + cos(v * pi * 2 + 1) * 20),
    );
  }
}

class _Blob extends StatelessWidget {
  final double size;
  final Color color;
  final BorderRadius borderRadius;

  const _Blob({
    required this.size,
    required this.color,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: borderRadius,
      ),
    );
  }
}
