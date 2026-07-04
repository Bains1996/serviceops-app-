import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class ParticleBackground extends StatefulWidget {
  final Widget child;
  final int particleCount;
  final bool showOrbs;

  const ParticleBackground({
    super.key,
    required this.child,
    this.particleCount = 20,
    this.showOrbs = true,
  });

  @override
  State<ParticleBackground> createState() => _ParticleBackgroundState();
}

class _ParticleBackgroundState extends State<ParticleBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late List<Particle> _particles;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _particles = List.generate(widget.particleCount, (_) => Particle(_random));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Stack(
      children: [
        // Deep space gradient background
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color(0xFF050816),
                AppTheme.primaryDark,
                Color(0xFF0A0E27),
                Color(0xFF0D1230),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              stops: [0.0, 0.3, 0.7, 1.0],
            ),
          ),
        ),

        // Animated orbs
        if (widget.showOrbs) ...[
          Positioned(
            top: size.height * 0.15,
            left: -size.width * 0.15,
            child: _buildGlowOrb(
              size: 350,
              color: AppTheme.accentCyan,
              opacity: 0.08,
            ),
          ),
          Positioned(
            bottom: size.height * 0.2,
            right: -size.width * 0.1,
            child: _buildGlowOrb(
              size: 300,
              color: AppTheme.accentPurple,
              opacity: 0.06,
            ),
          ),
          Positioned(
            top: size.height * 0.5,
            left: size.width * 0.3,
            child: _buildGlowOrb(
              size: 200,
              color: AppTheme.accentAmber,
              opacity: 0.04,
            ),
          ),
        ],

        // Particle field
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              size: size,
              painter: ParticlePainter(
                particles: _particles,
                animationValue: _controller.value,
                size: size,
              ),
            );
          },
        ),

        // Content
        widget.child,
      ],
    );
  }

  Widget _buildGlowOrb({
    required double size,
    required Color color,
    required double opacity,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withValues(alpha: opacity),
            color.withValues(alpha: opacity * 0.3),
            Colors.transparent,
          ],
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
    );
  }
}

class Particle {
  double x, y, size, speed, opacity, angle;
  Color color;

  Particle(Random random)
      : x = random.nextDouble(),
        y = random.nextDouble(),
        size = 1.0 + random.nextDouble() * 2.5,
        speed = 0.2 + random.nextDouble() * 0.8,
        opacity = 0.1 + random.nextDouble() * 0.4,
        angle = random.nextDouble() * pi * 2,
        color = [
          AppTheme.accentCyan,
          AppTheme.accentPurple,
          AppTheme.accentAmber,
          AppTheme.success,
        ][random.nextInt(4)];
}

class ParticlePainter extends CustomPainter {
  final List<Particle> particles;
  final double animationValue;
  final Size size;

  ParticlePainter({
    required this.particles,
    required this.animationValue,
    required this.size,
  });

  @override
  void paint(Canvas canvas, Size canvasSize) {
    for (final particle in particles) {
      final paint = Paint()
        ..color = particle.color.withValues(alpha: particle.opacity)
        ..style = PaintingStyle.fill;

      final dx = (particle.x * canvasSize.width +
          sin(animationValue * pi * 2 + particle.angle) * 20 * particle.speed) %
          canvasSize.width;
      final dy = (particle.y * canvasSize.height +
          cos(animationValue * pi * 2 + particle.angle) * 15 * particle.speed) %
          canvasSize.height;

      canvas.drawCircle(
        Offset(dx, dy),
        particle.size,
        paint,
      );
    }

    // Draw connecting lines between nearby particles
    final linePaint = Paint()
      ..strokeWidth = 0.5
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < particles.length; i++) {
      final p1 = particles[i];
      final dx1 = (p1.x * canvasSize.width +
          sin(animationValue * pi * 2 + p1.angle) * 20 * p1.speed) %
          canvasSize.width;
      final dy1 = (p1.y * canvasSize.height +
          cos(animationValue * pi * 2 + p1.angle) * 15 * p1.speed) %
          canvasSize.height;

      for (int j = i + 1; j < particles.length; j++) {
        final p2 = particles[j];
        final dx2 = (p2.x * canvasSize.width +
            sin(animationValue * pi * 2 + p2.angle) * 20 * p2.speed) %
            canvasSize.width;
        final dy2 = (p2.y * canvasSize.height +
            cos(animationValue * pi * 2 + p2.angle) * 15 * p2.speed) %
            canvasSize.height;

        final distance = sqrt(pow(dx2 - dx1, 2) + pow(dy2 - dy1, 2));
        if (distance < 120) {
          final opacity = (1 - distance / 120) * 0.15;
          linePaint.color = AppTheme.accentCyan.withValues(alpha: opacity);
          canvas.drawLine(Offset(dx1, dy1), Offset(dx2, dy2), linePaint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class GlowOrb extends StatefulWidget {
  final double size;
  final Color color;
  final Duration duration;

  const GlowOrb({
    super.key,
    required this.size,
    required this.color,
    this.duration = const Duration(seconds: 4),
  });

  @override
  State<GlowOrb> createState() => _GlowOrbState();
}

class _GlowOrbState extends State<GlowOrb>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final scale = 0.8 + _controller.value * 0.4;
        final opacity = 0.05 + _controller.value * 0.05;
        return Transform.scale(
          scale: scale,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  widget.color.withValues(alpha: opacity),
                  widget.color.withValues(alpha: opacity * 0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
