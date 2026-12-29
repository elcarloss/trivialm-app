import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/constants/app_constants.dart';
import '../../data/models/question.dart';

/// Snapshot inmutable del estado durante una partida.
///
/// La partida recorre una sucesión de [Question]s provenientes de varios
/// lotes (cada lote = un JSON remoto). El estado lleva los índices para
/// que la vista pueda mostrar el progreso global.
@immutable
class GameState {
  const GameState({
    required this.currentBatchQuestions,
    required this.currentBatchIndex,
    required this.totalBatches,
    required this.globalQuestionNumber,
    required this.totalQuestions,
    required this.indexInBatch,
    required this.score,
    required this.lives,
    required this.secondsRemaining,
    required this.isFinished,
    required this.awaitingBatchDecision,
    required this.hasNextBatch,
    required this.lastAnswerCorrect,
    required this.lastSelectedOption,
  });

  /// Preguntas del lote actualmente en curso.
  final List<Question> currentBatchQuestions;

  /// Índice (0-based) del lote actual dentro de la sucesión.
  final int currentBatchIndex;

  /// Cantidad total de lotes que componen la partida.
  final int totalBatches;

  /// Número (1-based) de la pregunta actual contando todos los lotes.
  final int globalQuestionNumber;

  /// Total de preguntas en todos los lotes (constante durante la partida).
  final int totalQuestions;

  /// Índice (0-based) de la pregunta actual dentro del lote actual.
  final int indexInBatch;

  final int score;
  final int lives;
  final int secondsRemaining; // -1 si el modo no usa cronómetro

  /// La partida terminó: vidas agotadas, sin más lotes o tiempo agotado.
  final bool isFinished;

  /// Estamos en la pausa entre lotes, esperando que el usuario decida si
  /// continuar con el siguiente. Solo `true` cuando aún hay un lote
  /// siguiente disponible.
  final bool awaitingBatchDecision;

  /// Indica si, al terminar el lote actual, existe un siguiente lote al
  /// que podríamos continuar. `false` cuando estamos en el último lote.
  final bool hasNextBatch;

  final bool? lastAnswerCorrect;
  final int? lastSelectedOption;

  bool get hasMoreQuestionsInBatch =>
      indexInBatch < currentBatchQuestions.length;

  Question? get currentQuestion => hasMoreQuestionsInBatch
      ? currentBatchQuestions[indexInBatch]
      : null;

  GameState copyWith({
    List<Question>? currentBatchQuestions,
    int? currentBatchIndex,
    int? globalQuestionNumber,
    int? indexInBatch,
    int? score,
    int? lives,
    int? secondsRemaining,
    bool? isFinished,
    bool? awaitingBatchDecision,
    bool? hasNextBatch,
    bool? lastAnswerCorrect,
    int? lastSelectedOption,
    bool resetLastAnswer = false,
  }) {
    return GameState(
      currentBatchQuestions:
          currentBatchQuestions ?? this.currentBatchQuestions,
      currentBatchIndex: currentBatchIndex ?? this.currentBatchIndex,
      totalBatches: totalBatches,
      globalQuestionNumber: globalQuestionNumber ?? this.globalQuestionNumber,
      totalQuestions: totalQuestions,
      indexInBatch: indexInBatch ?? this.indexInBatch,
      score: score ?? this.score,
      lives: lives ?? this.lives,
      secondsRemaining: secondsRemaining ?? this.secondsRemaining,
      isFinished: isFinished ?? this.isFinished,
      awaitingBatchDecision:
          awaitingBatchDecision ?? this.awaitingBatchDecision,
      hasNextBatch: hasNextBatch ?? this.hasNextBatch,
      lastAnswerCorrect: resetLastAnswer
          ? null
          : (lastAnswerCorrect ?? this.lastAnswerCorrect),
      lastSelectedOption: resetLastAnswer
          ? null
          : (lastSelectedOption ?? this.lastSelectedOption),
    );
  }
}

/// Máquina de estados de la trivia en flujo continuo.
///
/// Recibe todos los [batches] por anticipado (cada batch es un JSON).
/// Las reglas de juego son globales a toda la partida (no se reinician al
/// cambiar de lote):
///
/// - Inicia con [AppConstants.initialLives] vidas.
/// - Acierto = +[AppConstants.pointsPerCorrect]; error = -1 vida.
/// - Cada [AppConstants.pointsPerExtraLife] puntos genera una vida extra.
/// - Modo "timed": cronómetro de [AppConstants.timedDurationSeconds]
///   segundos POR LOTE (se reinicia al empezar cada nuevo lote). Mientras
///   el usuario decide si continuar, el cronómetro se pausa.
class GameController extends ChangeNotifier {
  GameController({
    required List<List<Question>> batches,
    required bool timedMode,
  })  : _timedMode = timedMode,
        _batches = List.unmodifiable(batches),
        _state = GameState(
          currentBatchQuestions: batches.first,
          currentBatchIndex: 0,
          totalBatches: batches.length,
          globalQuestionNumber: 1,
          totalQuestions:
              batches.fold(0, (sum, b) => sum + b.length),
          indexInBatch: 0,
          score: 0,
          lives: AppConstants.initialLives,
          secondsRemaining: timedMode ? AppConstants.timedDurationSeconds : -1,
          isFinished: false,
          awaitingBatchDecision: false,
          hasNextBatch: batches.length > 1,
          lastAnswerCorrect: null,
          lastSelectedOption: null,
        ) {
    if (timedMode) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
    }
  }

  final bool _timedMode;
  final List<List<Question>> _batches;
  GameState _state;
  Timer? _timer;

  GameState get state => _state;

  /// Procesa la respuesta del usuario.
  void answer(int optionIndex) {
    if (_state.isFinished || _state.awaitingBatchDecision) return;
    final q = _state.currentQuestion;
    if (q == null) return;

    final correct = optionIndex == q.correctIndex;
    final oldScore = _state.score;
    var newScore = oldScore;
    var newLives = _state.lives;

    if (correct) {
      newScore += AppConstants.pointsPerCorrect;
      final oldTier = oldScore ~/ AppConstants.pointsPerExtraLife;
      final newTier = newScore ~/ AppConstants.pointsPerExtraLife;
      newLives += (newTier - oldTier).clamp(0, 99);
    } else {
      newLives -= 1;
    }

    _state = _state.copyWith(
      score: newScore,
      lives: newLives,
      lastAnswerCorrect: correct,
      lastSelectedOption: optionIndex,
    );
    notifyListeners();

    // Pequeño delay visual antes de avanzar.
    Future<void>.delayed(const Duration(milliseconds: 600), _advance);
  }

  /// Llamado por la vista cuando el usuario confirma que quiere seguir
  /// con el siguiente lote.
  void proceedToNextBatch() {
    if (!_state.awaitingBatchDecision) return;
    final nextIndex = _state.currentBatchIndex + 1;
    if (nextIndex >= _batches.length) return;

    final nextBatch = _batches[nextIndex];
    final isLastBatch = nextIndex == _batches.length - 1;

    // Número global (1-based) de la primera pregunta del nuevo lote:
    // sumamos todas las preguntas de los lotes previos y sumamos 1.
    var prefix = 0;
    for (var i = 0; i < nextIndex; i++) {
      prefix += _batches[i].length;
    }
    final newGlobal = prefix + 1;

    _state = _state.copyWith(
      currentBatchQuestions: nextBatch,
      currentBatchIndex: nextIndex,
      globalQuestionNumber: newGlobal,
      indexInBatch: 0,
      awaitingBatchDecision: false,
      hasNextBatch: !isLastBatch,
      // El cronómetro se reinicia en cada lote, en modo con tiempo.
      secondsRemaining:
          _timedMode ? AppConstants.timedDurationSeconds : _state.secondsRemaining,
      resetLastAnswer: true,
    );
    notifyListeners();
  }

  /// Llamado por la vista cuando el usuario decide no continuar con el
  /// siguiente lote. Cierra la partida manteniendo el puntaje acumulado.
  void finishCurrentBatchSession() {
    if (_state.isFinished) return;
    _finish();
  }

  void _onTick() {
    if (_state.isFinished || !_timedMode) return;
    // Pausa mientras el usuario decide continuar.
    if (_state.awaitingBatchDecision) return;
    if (_state.secondsRemaining <= 0) return;
    final remaining = _state.secondsRemaining - 1;
    _state = _state.copyWith(secondsRemaining: remaining);
    if (remaining <= 0) {
      _finish();
      return;
    }
    notifyListeners();
  }

  void _advance() {
    if (_state.isFinished || _state.awaitingBatchDecision) return;

    final hasNextInBatch =
        _state.indexInBatch + 1 < _state.currentBatchQuestions.length;
    final outOfLives = _state.lives <= 0;

    if (outOfLives) {
      _finish();
      return;
    }

    if (hasNextInBatch) {
      _state = _state.copyWith(
        indexInBatch: _state.indexInBatch + 1,
        globalQuestionNumber: _state.globalQuestionNumber + 1,
        resetLastAnswer: true,
      );
      notifyListeners();
      return;
    }

    // Última pregunta del lote actual.
    if (_state.hasNextBatch) {
      // Pausa: mostramos interstitial y esperamos decisión del usuario.
      _state = _state.copyWith(
        awaitingBatchDecision: true,
        resetLastAnswer: true,
      );
      notifyListeners();
      return;
    }

    // No hay más lotes: la partida termina.
    _finish();
  }

  void _finish() {
    _timer?.cancel();
    _timer = null;
    _state = _state.copyWith(
      isFinished: true,
      awaitingBatchDecision: false,
      resetLastAnswer: true,
      secondsRemaining: _timedMode ? _state.secondsRemaining : -1,
    );
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _timer = null;
    super.dispose();
  }
}