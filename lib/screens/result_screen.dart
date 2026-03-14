import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_background.dart';
import '../models/mood_result.dart';
import 'welcome_screen.dart';

class ResultScreen extends StatefulWidget {
  final MoodResult result;
  const ResultScreen({super.key, required this.result});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _entranceController;
  late AnimationController _scoreController;
  late AnimationController _barController;

  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;
  late Animation<double> _scoreAnim;
  late Animation<double> _barAnim;

  @override
  void initState() {
    super.initState();

    _entranceController = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );

    _scoreController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _barController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );

    _fadeAnim = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _slideAnim = Tween<Offset>(
      begin: const Offset(0, 0.15),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    ));

    _scoreAnim = CurvedAnimation(
      parent: _scoreController,
      curve: Curves.easeOutCubic,
    );

    _barAnim = CurvedAnimation(
      parent: _barController,
      curve: Curves.easeOutCubic,
    );

    // Secuencia de animaciones
    _entranceController.forward().then((_) {
      _scoreController.forward().then((_) {
        _barController.forward();
      });
    });
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _scoreController.dispose();
    _barController.dispose();
    super.dispose();
  }

  void _restart() {
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => const WelcomeScreen(),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = widget.result;

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnim,
            child: SlideTransition(
              position: _slideAnim,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 24),

                    // Header de resultado
                    _ResultHeader(result: result, scoreAnim: _scoreAnim),

                    const SizedBox(height: 24),

                    // Card de puntuación circular
                    _ScoreCard(result: result, animation: _scoreAnim),

                    const SizedBox(height: 20),

                    // Dimensiones
                    _DimensionsCard(result: result, animation: _barAnim),

                    const SizedBox(height: 20),

                    // Consejos
                    _TipsCard(result: result),

                    const SizedBox(height: 24),

                    // Botón de reiniciar
                    GestureDetector(
                      onTap: _restart,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          gradient: AppTheme.primaryGradient,
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.primary.withOpacity(0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.refresh_rounded,
                                color: Colors.white, size: 20),
                            const SizedBox(width: 10),
                            Text(
                              'Empezar de nuevo',
                              style: GoogleFonts.nunito(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Tus respuestas son completamente privadas',
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: AppTheme.textLight,
                      ),
                    ),

                    const SizedBox(height: 28),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────
// Widget: Header
// ──────────────────────────────────────────────
class _ResultHeader extends StatelessWidget {
  final MoodResult result;
  final Animation<double> scoreAnim;

  const _ResultHeader({required this.result, required this.scoreAnim});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Emoji grande con fondo de color del resultado
        AnimatedBuilder(
          animation: scoreAnim,
          builder: (_, __) => Transform.scale(
            scale: 0.7 + (scoreAnim.value * 0.3),
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: result.lightColor,
                shape: BoxShape.circle,
                border: Border.all(color: result.color.withOpacity(0.3), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: result.color.withOpacity(0.25),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Center(
                child: Text(result.emoji, style: const TextStyle(fontSize: 48)),
              ),
            ),
          ),
        ),

        const SizedBox(height: 14),

        Text(
          'Tu estado de ánimo es',
          style: GoogleFonts.nunito(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTheme.textLight,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          result.label,
          style: GoogleFonts.nunito(
            fontSize: 34,
            fontWeight: FontWeight.w800,
            color: result.color,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

// ──────────────────────────────────────────────
// Widget: Score Card (circular)
// ──────────────────────────────────────────────
class _ScoreCard extends StatelessWidget {
  final MoodResult result;
  final Animation<double> animation;

  const _ScoreCard({required this.result, required this.animation});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          // Medidor circular
          AnimatedBuilder(
            animation: animation,
            builder: (_, __) => SizedBox(
              width: 100,
              height: 100,
              child: CustomPaint(
                painter: _CirclePainter(
                  progress: animation.value * result.percentage,
                  color: result.color,
                  backgroundColor: result.lightColor,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${result.totalScore}',
                        style: GoogleFonts.nunito(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: result.color,
                        ),
                      ),
                      Text(
                        '/40',
                        style: GoogleFonts.nunito(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.textLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 20),

          // Descripción
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tu puntuación',
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textLight,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  result.description,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppTheme.textMedium,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CirclePainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;

  _CirclePainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) / 2 - 8;
    const startAngle = -pi / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      2 * pi * progress,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(_CirclePainter old) => old.progress != progress;
}

// ──────────────────────────────────────────────
// Widget: Dimensions
// ──────────────────────────────────────────────
class _DimensionsCard extends StatelessWidget {
  final MoodResult result;
  final Animation<double> animation;

  const _DimensionsCard({required this.result, required this.animation});

  @override
  Widget build(BuildContext context) {
    final dimensions = [
      _Dim('⚡ Energía', result.energyScore, const Color(0xFF6BBF7E)),
      _Dim('😊 Positividad', result.positivityScore, const Color(0xFFE8845A)),
      _Dim('🌿 Calma', result.calmScore, const Color(0xFF7B9EA8)),
      _Dim('🤝 Conexión', result.connectionScore, const Color(0xFFD4A5C9)),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.cardGradient,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Análisis por dimensión',
            style: GoogleFonts.nunito(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 16),
          ...dimensions.map((d) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _DimensionBar(dim: d, animation: animation),
              )),
        ],
      ),
    );
  }
}

class _DimensionBar extends StatelessWidget {
  final _Dim dim;
  final Animation<double> animation;

  const _DimensionBar({required this.dim, required this.animation});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              dim.label,
              style: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.textMedium,
              ),
            ),
            AnimatedBuilder(
              animation: animation,
              builder: (_, __) => Text(
                '${(dim.value * animation.value * 100).toInt()}%',
                style: GoogleFonts.nunito(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: dim.color,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AnimatedBuilder(
            animation: animation,
            builder: (_, __) => LinearProgressIndicator(
              value: dim.value * animation.value,
              backgroundColor: dim.color.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation<Color>(dim.color),
              minHeight: 8,
            ),
          ),
        ),
      ],
    );
  }
}

class _Dim {
  final String label;
  final double value;
  final Color color;
  const _Dim(this.label, this.value, this.color);
}

// ──────────────────────────────────────────────
// Widget: Tips Card
// ──────────────────────────────────────────────
class _TipsCard extends StatelessWidget {
  final MoodResult result;
  const _TipsCard({required this.result});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: result.lightColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: result.color.withOpacity(0.2),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: result.color.withOpacity(0.1),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: result.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.lightbulb_rounded,
                  color: result.color,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Consejos para ti',
                style: GoogleFonts.nunito(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: result.color,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          ...result.tips.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _TipItem(
                tip: entry.value,
                index: entry.key,
                color: result.color,
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _TipItem extends StatelessWidget {
  final String tip;
  final int index;
  final Color color;

  const _TipItem({
    required this.tip,
    required this.index,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // Separar el emoji del texto
    final parts = tip.split(' ');
    final emoji = parts.first;
    final text = parts.sublist(1).join(' ');

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.nunito(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: AppTheme.textMedium,
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
