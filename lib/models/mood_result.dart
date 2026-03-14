import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class Question {
  final String text;
  final String emoji;
  final List<String> labels; // [min, max]
  final bool isInverted;

  const Question({
    required this.text,
    required this.emoji,
    required this.labels,
    this.isInverted = false,
  });
}

class MoodResult {
  final int totalScore;
  final String label;
  final String emoji;
  final Color color;
  final Color lightColor;
  final String description;
  final List<String> tips;
  final double energyScore;
  final double positivityScore;
  final double calmScore;
  final double connectionScore;

  const MoodResult({
    required this.totalScore,
    required this.label,
    required this.emoji,
    required this.color,
    required this.lightColor,
    required this.description,
    required this.tips,
    required this.energyScore,
    required this.positivityScore,
    required this.calmScore,
    required this.connectionScore,
  });

  // Porcentaje general 0.0 - 1.0
  double get percentage => (totalScore - 8) / 32;
}

// Las 8 preguntas
const List<Question> questions = [
  Question(
    text: '¿Cómo describirías tu nivel de energía hoy?',
    emoji: '⚡',
    labels: ['Agotado/a', 'Lleno/a de energía'],
    isInverted: false,
  ),
  Question(
    text: '¿Cómo has dormido últimamente?',
    emoji: '🌙',
    labels: ['Muy mal', 'Muy bien'],
    isInverted: false,
  ),
  Question(
    text: '¿Con qué frecuencia te has sentido alegre o contento/a hoy?',
    emoji: '😊',
    labels: ['Para nada', 'Todo el tiempo'],
    isInverted: false,
  ),
  Question(
    text: '¿Qué tan motivado/a te sientes para hacer tus actividades?',
    emoji: '🚀',
    labels: ['Sin motivación', 'Muy motivado/a'],
    isInverted: false,
  ),
  Question(
    text: '¿Qué tanto estrés o tensión has sentido hoy?',
    emoji: '🌀',
    labels: ['Muchísimo estrés', 'Ningún estrés', ],
    isInverted: true,
  ),
  Question(
    text: '¿Con qué facilidad te has irritado o frustrado hoy?',
    emoji: '😠',
    labels: ['Me irrité mucho', 'Nada en absoluto'],
    isInverted: true,
  ),
  Question(
    text: '¿Cómo te has sentido con las personas a tu alrededor?',
    emoji: '🤝',
    labels: ['Muy solo/a', 'Muy conectado/a'],
    isInverted: false,
  ),
  Question(
    text: '¿Qué tan satisfecho/a te sientes con tu día hasta ahora?',
    emoji: '✨',
    labels: ['Muy insatisfecho/a', 'Muy satisfecho/a'],
    isInverted: false,
  ),
];

MoodResult calculateMood(List<int> answers) {
  int getScore(int index) {
    return answers[index];
  }

  final scores = List.generate(8, (i) => getScore(i));
  final total = scores.fold(0, (a, b) => a + b);

  // Puntajes por dimensión (0.0 - 1.0)
  final energy = ((scores[0] + scores[1]) / 10.0);
  final positivity = ((scores[2] + scores[3]) / 10.0);
  final calm = ((scores[4] + scores[5]) / 10.0);
  final connection = ((scores[6] + scores[7]) / 10.0);

  if (total >= 34) {
    return MoodResult(
      totalScore: total,
      label: 'Excelente',
      emoji: '🌟',
      color: const Color(0xFF4CAF82),
      lightColor: const Color(0xFFE8F7EF),
      description:
          'Tu estado de ánimo es excepcional. Estás irradiando una energía positiva y tienes un equilibrio emocional muy saludable.',
      tips: [
        '🧘 Aprovecha esta energía para establecer nuevos hábitos positivos.',
        '📝 Anota en un diario qué hiciste hoy para replicarlo mañana.',
        '🌿 Comparte tu energía positiva con alguien que lo necesite.',
        '🎯 Es un buen momento para enfrentar metas que has postergado.',
      ],
      energyScore: energy,
      positivityScore: positivity,
      calmScore: calm,
      connectionScore: connection,
    );
  } else if (total >= 27) {
    return MoodResult(
      totalScore: total,
      label: 'Bueno',
      emoji: '😊',
      color: const Color(0xFF6BBF7E),
      lightColor: const Color(0xFFEDF7EF),
      description:
          'Te encuentras en un buen estado emocional con un equilibrio saludable entre tus emociones y energía.',
      tips: [
        '🚶 Una caminata de 20 minutos puede elevar aún más tu ánimo.',
        '🎵 Pon tu playlist favorita y deja que la música te llene de energía.',
        '💬 Conecta con alguien especial, una buena conversación suma mucho.',
        '🍎 Cuida tu alimentación hoy, el cuerpo sano potencia la mente.',
      ],
      energyScore: energy,
      positivityScore: positivity,
      calmScore: calm,
      connectionScore: connection,
    );
  } else if (total >= 20) {
    return MoodResult(
      totalScore: total,
      label: 'Neutral',
      emoji: '😐',
      color: AppTheme.warning,
      lightColor: const Color(0xFFFFF8E7),
      description:
          'Tu estado de ánimo es estable pero hay espacio para mejorar. Es normal tener días donde todo se siente en pausa.',
      tips: [
        '🌅 Sal afuera 10 minutos y respira aire fresco, ayuda más de lo que crees.',
        '📱 Reduce el tiempo en redes sociales por unas horas.',
        '🛁 Date un momento de autocuidado: un baño relajante, una taza de té.',
        '🤸 Haz 5 minutos de estiramiento o movimiento ligero para activar tu cuerpo.',
      ],
      energyScore: energy,
      positivityScore: positivity,
      calmScore: calm,
      connectionScore: connection,
    );
  } else if (total >= 13) {
    return MoodResult(
      totalScore: total,
      label: 'Bajo',
      emoji: '😔',
      color: const Color(0xFFE8845A),
      lightColor: const Color(0xFFFFF0EA),
      description:
          'Estás pasando por un momento difícil. Tu cuerpo y mente están enviando señales de que necesitan atención y cuidado.',
      tips: [
        '🧘‍♂️ Practica respiración profunda: inhala 4s, sostén 4s, exhala 6s. Repite 5 veces.',
        '🌿 Evita el exceso de cafeína o azúcar, pueden amplificar la ansiedad.',
        '📞 Habla con alguien de confianza, no tienes que cargar esto solo/a.',
        '🛌 Prioriza el descanso esta noche, el cuerpo necesita recuperarse.',
        '✍️ Escribe 3 cosas pequeñas por las que estás agradecido/a hoy.',
      ],
      energyScore: energy,
      positivityScore: positivity,
      calmScore: calm,
      connectionScore: connection,
    );
  } else {
    return MoodResult(
      totalScore: total,
      label: 'Muy bajo',
      emoji: '😞',
      color: const Color(0xFFE87070),
      lightColor: const Color(0xFFFFF0F0),
      description:
          'Estás atravesando un momento muy difícil. Es importante que te cuides mucho y busques apoyo. No estás solo/a.',
      tips: [
        '💙 Primero lo primero: respira. Estás aquí y eso ya es un logro.',
        '🤗 Busca a alguien de confianza hoy, ya sea en persona o por teléfono.',
        '🏥 Si estos sentimientos persisten, considera hablar con un profesional de salud mental.',
        '🕯️ Haz una sola cosa pequeña y amable por ti mismo/a ahora mismo.',
        '🌱 Los momentos difíciles pasan. Cada día es una nueva oportunidad.',
      ],
      energyScore: energy,
      positivityScore: positivity,
      calmScore: calm,
      connectionScore: connection,
    );
  }
}
