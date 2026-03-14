import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_theme.dart';
import '../widgets/animated_background.dart';
import '../models/mood_result.dart';
import 'result_screen.dart';

class QuestionsScreen extends StatefulWidget {
  const QuestionsScreen({super.key});

  @override
  State<QuestionsScreen> createState() => _QuestionsScreenState();
}

class _QuestionsScreenState extends State<QuestionsScreen>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  final List<int> _answers = List.filled(8, 3); // Default al centro (3)
  bool _isCalculating = false;

  late AnimationController _questionController;
  late AnimationController _loadingController;
  late AnimationController _dotController;

  late Animation<double> _questionFade;
  late Animation<Offset> _questionSlide;
  late Animation<double> _loadingFade;
  late Animation<double> _rotateAnim;

  // Para animación de los 3 puntos
  late List<Animation<double>> _dotAnims;

  @override
  void initState() {
    super.initState();

    _questionController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _loadingController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _dotController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    )..repeat();

    _questionFade = CurvedAnimation(
      parent: _questionController,
      curve: Curves.easeOut,
    );

    _questionSlide = Tween<Offset>(
      begin: const Offset(0.15, 0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _questionController,
      curve: Curves.easeOutCubic,
    ));

    _loadingFade = CurvedAnimation(
      parent: _loadingController,
      curve: Curves.easeInOut,
    );

    _rotateAnim = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _dotController, curve: Curves.linear),
    );

    _dotAnims = List.generate(
      3,
      (i) => Tween<double>(begin: 0.3, end: 1.0).animate(
        CurvedAnimation(
          parent: _dotController,
          curve: Interval(i * 0.2, (i * 0.2 + 0.6).clamp(0, 1),
              curve: Curves.easeInOut),
        ),
      ),
    );

    _questionController.forward();
  }

  @override
  void dispose() {
    _questionController.dispose();
    _loadingController.dispose();
    _dotController.dispose();
    super.dispose();
  }

  void _nextQuestion() {
    HapticFeedback.lightImpact();

    if (_currentIndex < questions.length - 1) {
      _questionController.reverse().then((_) {
        setState(() {
          _currentIndex++;
        });
        _questionController.forward();
      });
    } else {
      _startCalculation();
    }
  }

  void _previousQuestion() {
    if (_currentIndex > 0) {
      HapticFeedback.lightImpact();
      _questionController.reverse().then((_) {
        setState(() {
          _currentIndex--;
        });
        _questionController.forward();
      });
    }
  }

  Future<void> _startCalculation() async {
    setState(() => _isCalculating = true);
    _loadingController.forward();

    // Simulamos el cálculo con un delay dramático
    await Future.delayed(const Duration(milliseconds: 2800));

    if (!mounted) return;

    final result = calculateMood(_answers);

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, animation, __) => ResultScreen(result: result),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final question = questions[_currentIndex];
    final progress = (_currentIndex + 1) / questions.length;

    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Stack(
            children: [
              // Contenido principal de preguntas
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    const SizedBox(height: 16),

                    // Header
                    Row(
                      children: [
                        GestureDetector(
                          onTap: _currentIndex > 0 ? _previousQuestion : null,
                          child: AnimatedOpacity(
                            opacity: _currentIndex > 0 ? 1.0 : 0.3,
                            duration: const Duration(milliseconds: 200),
                            child: Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.8),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.06),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                color: AppTheme.textDark,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Pregunta ${_currentIndex + 1} de ${questions.length}',
                                    style: GoogleFonts.nunito(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.textMedium,
                                    ),
                                  ),
                                  Text(
                                    '${(progress * 100).toInt()}%',
                                    style: GoogleFonts.nunito(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: AppTheme.primary,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: progress,
                                  backgroundColor:
                                      AppTheme.primaryLight.withOpacity(0.25),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                          AppTheme.primary),
                                  minHeight: 6,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 160),

                    // Tarjeta de pregunta animada
                    Expanded(
                      child: FadeTransition(
                        opacity: _questionFade,
                        child: SlideTransition(
                          position: _questionSlide,
                          child: Column(
                            children: [
                              // Emoji de la pregunta
                              Container(
                                width: 100,
                                height: 100,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppTheme.primaryLight.withOpacity(0.5),
                                      AppTheme.accent.withOpacity(0.3),
                                    ],
                                  ),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    question.emoji,
                                    style: const TextStyle(fontSize: 60),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 24),

                              // Texto de la pregunta
                              Container(
                                padding: const EdgeInsets.all(24),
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
                                child: Text(
                                  question.text,
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.nunito(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textDark,
                                    height: 1.4,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 36),

                              // Slider con etiquetas
                              _SliderSection(
                                value: _answers[_currentIndex].toDouble(),
                                minLabel: question.labels[0],
                                maxLabel: question.labels[1],
                                onChanged: (val) {
                                  HapticFeedback.selectionClick();
                                  setState(() {
                                    _answers[_currentIndex] = val.toInt();
                                  });
                                },
                              ),

                              const SizedBox(height: 32),

                              // Indicadores de valor
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: List.generate(5, (i) {
                                  final val = i + 1;
                                  final isSelected =
                                      val == _answers[_currentIndex];
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: isSelected ? 44 : 36,
                                    height: isSelected ? 44 : 36,
                                    decoration: BoxDecoration(
                                      gradient: isSelected
                                          ? AppTheme.primaryGradient
                                          : null,
                                      color: isSelected
                                          ? null
                                          : Colors.white.withOpacity(0.7),
                                      shape: BoxShape.circle,
                                      boxShadow: isSelected
                                          ? [
                                              BoxShadow(
                                                color: AppTheme.primary
                                                    .withOpacity(0.4),
                                                blurRadius: 12,
                                                offset: const Offset(0, 4),
                                              )
                                            ]
                                          : null,
                                      border: Border.all(
                                        color: isSelected
                                            ? Colors.transparent
                                            : AppTheme.primaryLight
                                                .withOpacity(0.4),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        '$val',
                                        style: GoogleFonts.nunito(
                                          fontSize: isSelected ? 16 : 14,
                                          fontWeight: isSelected
                                              ? FontWeight.w800
                                              : FontWeight.w500,
                                          color: isSelected
                                              ? Colors.white
                                              : AppTheme.textMedium,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Botón siguiente / finalizar
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: GestureDetector(
                        onTap: _nextQuestion,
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
                          child: Center(
                            child: Text(
                              _currentIndex < questions.length - 1
                                  ? 'Siguiente pregunta →'
                                  : 'Ver mi resultado',
                              style: GoogleFonts.nunito(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Overlay de cálculo
              if (_isCalculating)
                FadeTransition(
                  opacity: _loadingFade,
                  child: Container(
                    color: AppTheme.backgroundTop.withOpacity(0.92),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Spinner giratorio con gradiente
                          AnimatedBuilder(
                            animation: _rotateAnim,
                            builder: (_, __) => Transform.rotate(
                              angle: _rotateAnim.value * 2 * 3.14159,
                              child: Container(
                                width: 90,
                                height: 90,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: SweepGradient(
                                    colors: [
                                      AppTheme.primary.withOpacity(0.1),
                                      AppTheme.primary,
                                    ],
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Container(
                                    decoration: const BoxDecoration(
                                      color: AppTheme.backgroundTop,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Center(
                                      child: Text('🌿',
                                          style: TextStyle(fontSize: 34)),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 32),

                          Text(
                            'Analizando tu estado\nde ánimo...',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.nunito(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textDark,
                              height: 1.35,
                            ),
                          ),

                          const SizedBox(height: 12),

                          Text(
                            'Procesando tus respuestas',
                            style: GoogleFonts.nunito(
                              fontSize: 14,
                              color: AppTheme.textMedium,
                            ),
                          ),

                          const SizedBox(height: 20),

                          // Puntos animados
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(3, (i) {
                              return AnimatedBuilder(
                                animation: _dotAnims[i],
                                builder: (_, __) => Container(
                                  margin: const EdgeInsets.symmetric(
                                      horizontal: 4),
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primary
                                        .withOpacity(_dotAnims[i].value),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SliderSection extends StatelessWidget {
  final double value;
  final String minLabel;
  final String maxLabel;
  final ValueChanged<double> onChanged;

  const _SliderSection({
    required this.value,
    required this.minLabel,
    required this.maxLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: AppTheme.primary,
            inactiveTrackColor: AppTheme.primaryLight.withOpacity(0.3),
            thumbColor: AppTheme.primary,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 14),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
            overlayColor: AppTheme.primary.withOpacity(0.15),
            trackHeight: 6,
          ),
          child: Slider(
            value: value,
            min: 1,
            max: 5,
            divisions: 4,
            onChanged: onChanged,
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SliderLabel(label: minLabel, align: TextAlign.left),
              _SliderLabel(label: maxLabel, align: TextAlign.right),
            ],
          ),
        ),
      ],
    );
  }
}

class _SliderLabel extends StatelessWidget {
  final String label;
  final TextAlign align;

  const _SliderLabel({required this.label, required this.align});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      child: Text(
        label,
        textAlign: align,
        style: GoogleFonts.nunito(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppTheme.textLight,
        ),
      ),
    );
  }
}
