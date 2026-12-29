import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Ilustración de cabecera usada en el menú principal.
///
/// Sustituye a la lámina clásica de Lehi predicando en el desierto que se ve
/// en el screenshot. Está pensada para reemplazarse por un asset local:
///
/// ```yaml
/// flutter:
///   assets:
///     - assets/images/lehi.png
/// ```
///
/// Mientras no se agregue el asset se muestra un placeholder con icono.
class TriviaIllustration extends StatelessWidget {
  const TriviaIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.2,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFD7C28A), Color(0xFFE8DDB4)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          alignment: Alignment.center,
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.menu_book_rounded, size: 72, color: Colors.white),
              SizedBox(height: 8),
              Text(
                'Ilustración del Libro de Mormón',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              SizedBox(height: 4),
              Text(
                '(Coloca lehi.png en assets/images/)',
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Banda amarilla de estado (pregunta actual | puntaje | vidas) que se ve
/// en la pantalla de juego normal.
class StatsBar extends StatelessWidget {
  const StatsBar({
    super.key,
    required this.questionNumber,
    required this.score,
    required this.lives,
    this.total,
  });

  final int questionNumber; // 1-based, contando todos los lotes
  final int score;
  final int lives;

  /// Total de preguntas en todos los lotes. Si se omite, se muestra solo
  /// el número actual; si se indica, se muestra "X / Y".
  final int? total;

  @override
  Widget build(BuildContext context) {
    final questionLabel = total == null
        ? '$questionNumber'
        : '$questionNumber / $total';
    return Container(
      height: 56,
      color: AppTheme.gameYellow,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _stat(questionLabel, Colors.black87),
          _stat('$score', Colors.black87),
          _stat('$lives', AppTheme.lifeRed),
        ],
      ),
    );
  }

  Widget _stat(String value, Color color) => Text(
        value,
        style: TextStyle(
          color: color,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      );
}

/// Banda de cronómetro para el modo "Trivia con tiempo".
class TimerBar extends StatelessWidget {
  const TimerBar({super.key, required this.seconds});

  final int seconds;

  @override
  Widget build(BuildContext context) {
    final mm = (seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (seconds % 60).toString().padLeft(2, '0');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6),
      color: AppTheme.gameYellow,
      alignment: Alignment.center,
      child: Text(
        '⏱ $mm:$ss',
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }
}

/// Botón de respuesta del juego.
class AnswerButton extends StatelessWidget {
  const AnswerButton({
    super.key,
    required this.label,
    required this.onPressed,
    required this.state,
  });

  final String label;
  final VoidCallback? onPressed;

  /// - [AnswerState.idle] = sin seleccionar, color azul normal.
  /// - [AnswerState.selected] = seleccionado por el usuario (acertó o no).
  /// - [AnswerState.correct] = marcada como correcta (verde).
  /// - [AnswerState.wrong] = marcada como incorrecta (rojo).
  final AnswerState state;

  Color _bg() => switch (state) {
        AnswerState.idle => AppTheme.answerBlue,
        AnswerState.selected => AppTheme.answerBlueDisabled,
        AnswerState.correct => AppTheme.correctGreen,
        AnswerState.wrong => AppTheme.wrongRed,
      };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: _bg(),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
          ),
          textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        child: Text(label, textAlign: TextAlign.center),
      ),
    );
  }
}

enum AnswerState { idle, selected, correct, wrong }
