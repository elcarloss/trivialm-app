// Widget test que ejercita el flujo continuo de QuizPage:
// terminar el primer lote, ver el interstitial, decidir continuar y
// avanzar al segundo lote.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trivialm_app/core/constants/app_constants.dart';
import 'package:trivialm_app/data/models/game_mode.dart';
import 'package:trivialm_app/data/models/question.dart';
import 'package:trivialm_app/data/repositories/records_repository.dart';
import 'package:trivialm_app/presentation/pages/quiz_page.dart';

Question _q(int i, {int correct = 0}) => Question(
      text: 'Pregunta $i',
      options: const ['A', 'B', 'C', 'D'],
      correctIndex: correct,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<RecordsRepository> makeRepo() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    return RecordsRepository(prefs);
  }

  testWidgets(
    'al terminar el primer lote aparece el interstitial con continuar/terminar',
    (tester) async {
      final repo = await makeRepo();
      await tester.pumpWidget(
        MaterialApp(
          home: QuizPage(
            mode: GameMode.normal,
            batches: [
              [_q(0)],
              [_q(1)],
            ],
            recordsRepository: repo,
            displayName: 'Tester',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pregunta 0'), findsOneWidget);
      expect(find.text('Lote 1 / 2'), findsOneWidget);

      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();

      expect(find.text('¡Bien hecho!'), findsOneWidget);
      expect(
        find.text('Has completado el lote 1 de 2.'),
        findsOneWidget,
      );
      expect(find.text('Continuar'), findsOneWidget);
      expect(find.text('Terminar'), findsOneWidget);
    },
  );

  testWidgets(
    'tocar Continuar avanza al segundo lote y actualiza el header',
    (tester) async {
      final repo = await makeRepo();
      await tester.pumpWidget(
        MaterialApp(
          home: QuizPage(
            mode: GameMode.normal,
            batches: [
              [_q(0)],
              [_q(1)],
            ],
            recordsRepository: repo,
            displayName: 'Tester',
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Continuar'));
      await tester.pumpAndSettle();

      expect(find.text('Pregunta 1'), findsOneWidget);
      expect(find.text('Lote 2 / 2'), findsOneWidget);
    },
  );

  testWidgets(
    'tocar Terminar desde el interstitial cierra la partida con ResultsPage',
    (tester) async {
      final repo = await makeRepo();
      await tester.pumpWidget(
        MaterialApp(
          home: QuizPage(
            mode: GameMode.normal,
            batches: [
              [_q(0)],
              [_q(1)],
            ],
            recordsRepository: repo,
            displayName: 'Tester',
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Terminar'));
      await tester.pumpAndSettle();

      expect(find.text('Resultado'), findsOneWidget);
      expect(find.text('¡Ganaste!'), findsOneWidget);
    },
  );

  testWidgets(
    'la primera pregunta muestra el progreso global correcto',
    (tester) async {
      final repo = await makeRepo();
      await tester.pumpWidget(
        MaterialApp(
          home: QuizPage(
            mode: GameMode.normal,
            batches: [
              [_q(0), _q(1), _q(2)],
              [_q(3), _q(4)],
            ],
            recordsRepository: repo,
            displayName: 'Tester',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1 / 5'), findsOneWidget);
    },
  );

  testWidgets(
    'al agotar las 3 vidas termina el juego y guarda récord',
    (tester) async {
      final repo = await makeRepo();
      await tester.pumpWidget(
        MaterialApp(
          home: QuizPage(
            mode: GameMode.normal,
            batches: [
              [_q(0), _q(1), _q(2)],
            ],
            recordsRepository: repo,
            displayName: 'Tester',
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('B'));
        await tester.pumpAndSettle();
      }

      expect(find.text('Resultado'), findsOneWidget);
      expect(find.text('Perdiste'), findsOneWidget);
      expect(repo.bestForMode(AppConstants.modeNormal)?.bestScore, 0);
    },
  );
}