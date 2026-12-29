import 'package:flutter_test/flutter_test.dart';
import 'package:trivialm_app/data/models/question.dart';
import 'package:trivialm_app/presentation/controllers/game_controller.dart';

Question _q(int i) => Question(
      text: 'P$i',
      options: const ['A', 'B', 'C', 'D'],
      correctIndex: 0,
    );

void main() {
  group('estado inicial', () {
    test('vidas 3, score 0, primer lote activo', () {
      final c = GameController(
        batches: [
          [_q(0), _q(1)],
          [_q(2), _q(3)],
        ],
        timedMode: false,
      );
      expect(c.state.score, 0);
      expect(c.state.lives, 3);
      expect(c.state.currentBatchIndex, 0);
      expect(c.state.totalBatches, 2);
      expect(c.state.globalQuestionNumber, 1);
      expect(c.state.totalQuestions, 4);
      expect(c.state.hasNextBatch, isTrue);
      expect(c.state.awaitingBatchDecision, isFalse);
      expect(c.state.isFinished, isFalse);
      c.dispose();
    });

    test('un solo lote no tiene siguiente', () {
      final c = GameController(
        batches: [[_q(0), _q(1)]],
        timedMode: false,
      );
      expect(c.state.hasNextBatch, isFalse);
      c.dispose();
    });
  });

  group('flujo de respuestas', () {
    test('acierto suma puntos y vidas no cambia', () {
      final c = GameController(
        batches: [[_q(0), _q(1)]],
        timedMode: false,
      );
      c.answer(0);
      expect(c.state.score, 50);
      expect(c.state.lives, 3);
      c.dispose();
    });

    test('error resta una vida', () {
      final c = GameController(
        batches: [[_q(0), _q(1)]],
        timedMode: false,
      );
      c.answer(1);
      expect(c.state.score, 0);
      expect(c.state.lives, 2);
      c.dispose();
    });

    testWidgets('tres errores seguidos termina el juego', (tester) async {
      final c = GameController(
        batches: [[_q(0), _q(1), _q(2)]],
        timedMode: false,
      );
      c.answer(1);
      await tester.pump(const Duration(milliseconds: 700));
      c.answer(1);
      await tester.pump(const Duration(milliseconds: 700));
      c.answer(1);
      await tester.pump(const Duration(milliseconds: 700));
      expect(c.state.lives, 0);
      expect(c.state.isFinished, isTrue);
      c.dispose();
    });
  });

  group('transición entre lotes', () {
    testWidgets('al terminar lote 1 entra en pausa con hasNextBatch=true',
        (tester) async {
      final c = GameController(
        batches: [
          [_q(0)],
          [_q(1)],
        ],
        timedMode: false,
      );
      c.answer(0);
      await tester.pump(const Duration(milliseconds: 700));
      expect(c.state.awaitingBatchDecision, isTrue);
      expect(c.state.isFinished, isFalse);
      expect(c.state.hasNextBatch, isTrue);
      c.dispose();
    });

    testWidgets('proceedToNextBatch avanza al segundo lote',
        (tester) async {
      final c = GameController(
        batches: [
          [_q(0)],
          [_q(1), _q(2)],
        ],
        timedMode: false,
      );
      c.answer(0);
      await tester.pump(const Duration(milliseconds: 700));
      expect(c.state.awaitingBatchDecision, isTrue);

      c.proceedToNextBatch();
      expect(c.state.awaitingBatchDecision, isFalse);
      expect(c.state.currentBatchIndex, 1);
      expect(c.state.globalQuestionNumber, 2);
      expect(c.state.hasNextBatch, isFalse);
      expect(c.state.score, 50);
      c.dispose();
    });

    testWidgets('finishCurrentBatchSession cierra la partida sin ir a lote 2',
        (tester) async {
      final c = GameController(
        batches: [
          [_q(0)],
          [_q(1)],
        ],
        timedMode: false,
      );
      c.answer(0);
      await tester.pump(const Duration(milliseconds: 700));
      expect(c.state.awaitingBatchDecision, isTrue);

      c.finishCurrentBatchSession();
      expect(c.state.isFinished, isTrue);
      expect(c.state.awaitingBatchDecision, isFalse);
      expect(c.state.score, 50);
      c.dispose();
    });

    testWidgets('última pregunta del último lote cierra sin interstitial',
        (tester) async {
      final c = GameController(
        batches: [
          [_q(0)],
        ],
        timedMode: false,
      );
      c.answer(0);
      await tester.pump(const Duration(milliseconds: 700));
      expect(c.state.awaitingBatchDecision, isFalse);
      expect(c.state.isFinished, isTrue);
      c.dispose();
    });
  });
}