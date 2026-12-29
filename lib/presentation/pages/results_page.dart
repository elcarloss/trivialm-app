import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/game_mode.dart';

/// Pantalla de resultados al terminar una trivia (todos los lotes
/// completados, vidas agotadas o tiempo finalizado).
class ResultsPage extends StatelessWidget {
  const ResultsPage({
    super.key,
    required this.mode,
    required this.score,
    required this.correct,
    required this.total,
    required this.newRecord,
  });

  final GameMode mode;
  final int score;
  final int correct;
  final int total;
  final bool newRecord;

  /// Gana la trivia si las correctas son al menos el 50% del total.
  bool get won => correct >= (total / 2).ceil();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Resultado'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context)
            ..popUntil((route) => route.isFirst),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 24),
            Icon(
              won ? Icons.emoji_events : Icons.sentiment_dissatisfied,
              size: 96,
              color: won ? AppTheme.gameYellow : AppTheme.wrongRed,
            ),
            const SizedBox(height: 12),
            Text(
              won ? '¡Ganaste!' : 'Perdiste',
              style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              mode.label,
              style: const TextStyle(fontSize: 16, color: Colors.black54),
            ),
            const SizedBox(height: 24),
            _statRow('Puntaje', '$score pts'),
            _statRow('Correctas', '$correct / $total'),
            if (newRecord)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.gameYellow,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '🏆 ¡Nuevo récord!',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                MenuButton(
                  label: 'Reintentar',
                  onPressed: () => Navigator.of(context).pop(),
                ),
                MenuButton(
                  label: 'Menú',
                  onPressed: () => Navigator.of(context)
                    ..popUntil((route) => route.isFirst),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Cada ${AppConstants.pointsPerExtraLife} pts obtienes una vida extra.',
              style: const TextStyle(fontSize: 12, color: Colors.black54),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 18)),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}