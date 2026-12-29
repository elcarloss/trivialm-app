import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/game_mode.dart';
import '../../data/models/question.dart';
import '../../data/repositories/records_repository.dart';
import '../controllers/game_controller.dart';
import '../widgets/illustration_placeholder.dart';
import 'results_page.dart';

/// Pantalla de juego. Maneja los dos modos (normal / con tiempo)
/// delegando la lógica reactiva al [GameController] (un ChangeNotifier).
///
/// Las preguntas vienen en una sucesión de lotes; cuando termina un lote
/// y existe un siguiente, la app hace una pausa y le pregunta al usuario
/// si quiere continuar.
class QuizPage extends StatefulWidget {
  const QuizPage({
    super.key,
    required this.mode,
    required this.batches,
    required this.recordsRepository,
    required this.displayName,
  });

  final GameMode mode;
  final List<List<Question>> batches;
  final RecordsRepository recordsRepository;
  final String displayName;

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  late final GameController _controller;

  /// Conteo de respuestas correctas acumuladas, usado para la pantalla final.
  int _correctAnswers = 0;

  @override
  void initState() {
    super.initState();
    _controller = GameController(
      batches: widget.batches,
      timedMode: widget.mode == GameMode.timed,
    )..addListener(_handleChange);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_handleChange)
      ..dispose();
    super.dispose();
  }

  void _handleChange() {
    if (!mounted) return;
    final state = _controller.state;
    if (state.lastAnswerCorrect == true) {
      _correctAnswers += 1;
    }
    if (state.isFinished) {
      _finishAndNavigate();
      return;
    }
    if (state.awaitingBatchDecision) {
      _showBatchInterstitial();
      return;
    }
    setState(() {});
  }

  Future<void> _finishAndNavigate() async {
    final state = _controller.state;
    final updated = await widget.recordsRepository.register(
      mode: widget.mode == GameMode.timed
          ? AppConstants.modeTimed
          : AppConstants.modeNormal,
      score: state.score,
    );

    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultsPage(
          mode: widget.mode,
          score: state.score,
          correct: _correctAnswers,
          total: state.totalQuestions,
          newRecord: updated,
        ),
      ),
    );
  }

  Future<void> _showBatchInterstitial() async {
    final state = _controller.state;
    final shouldContinue = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return _BatchInterstitialDialog(
          completedBatchIndex: state.currentBatchIndex,
          totalBatches: state.totalBatches,
          score: state.score,
          lives: state.lives,
        );
      },
    );

    if (!mounted) return;
    if (shouldContinue == true) {
      _controller.proceedToNextBatch();
    } else {
      _controller.finishCurrentBatchSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = _controller.state;
    final question = state.currentQuestion;

    return PopScope(
      canPop: true,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(state),
              if (widget.mode == GameMode.timed)
                TimerBar(seconds: state.secondsRemaining)
              else
                StatsBar(
                  questionNumber: state.globalQuestionNumber,
                  total: state.totalQuestions,
                  score: state.score,
                  lives: state.lives,
                ),
              if (question != null)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.gameYellow,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            question.text,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Container(
                          width: 100,
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(color: Colors.black26),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.help_outline,
                            size: 56,
                            color: AppTheme.answerBlue,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(state.lives, (_) {
                            return const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 1),
                              child: Icon(
                                Icons.favorite,
                                color: AppTheme.lifeRed,
                                size: 22,
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 12),
                        for (var i = 0; i < question.options.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: AnswerButton(
                              label: question.options[i],
                              state: _stateFor(i, question),
                              onPressed: state.lastAnswerCorrect == null
                                  ? () => _controller.answer(i)
                                  : null,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  AnswerState _stateFor(int i, Question q) {
    final last = _controller.state.lastSelectedOption;
    if (last == null) return AnswerState.idle;
    if (i == q.correctIndex) return AnswerState.correct;
    if (i == last) return AnswerState.wrong;
    return AnswerState.idle;
  }

  Widget _buildHeader(GameState state) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      color: AppTheme.headerBlue,
      child: Column(
        children: [
          Text(
            widget.displayName,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Lote ${state.currentBatchIndex + 1} / ${state.totalBatches}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

/// Diálogo que se muestra al terminar un lote, para preguntar al
/// usuario si desea continuar con el siguiente.
class _BatchInterstitialDialog extends StatelessWidget {
  const _BatchInterstitialDialog({
    required this.completedBatchIndex,
    required this.totalBatches,
    required this.score,
    required this.lives,
  });

  final int completedBatchIndex;
  final int totalBatches;
  final int score;
  final int lives;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      title: const Text('¡Bien hecho!', textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.collections_bookmark,
            size: 64,
            color: AppTheme.gameYellow,
          ),
          const SizedBox(height: 12),
          Text(
            'Has completado el lote ${completedBatchIndex + 1} de $totalBatches.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Puntaje actual: $score',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Vidas: $lives',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 12),
          const Text(
            '¿Deseas continuar con el siguiente lote?',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Terminar'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Continuar'),
        ),
      ],
    );
  }
}