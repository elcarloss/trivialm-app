import 'package:flutter_test/flutter_test.dart';
import 'package:trivialm_app/data/models/question.dart';

void main() {
  group('Question.fromJson', () {
    test('parsea correctamente una pregunta con RESP OPC1', () {
      final q = Question.fromJson(const {
        'pregunta': '¿Color del cielo?',
        'OPC1': 'Azul',
        'OPC2': 'Verde',
        'OPC3': 'Rojo',
        'OPC4': 'Negro',
        'RESP': 'OPC1',
      });
      expect(q.text, '¿Color del cielo?');
      expect(q.options, const ['Azul', 'Verde', 'Rojo', 'Negro']);
      expect(q.correctIndex, 0);
      expect(q.correctAnswer, 'Azul');
    });

    test('parsea RESP numérico', () {
      final q = Question.fromJson(const {
        'pregunta': '¿2+2?',
        'OPC1': '3',
        'OPC2': '4',
        'OPC3': '5',
        'OPC4': '6',
        'RESP': '2',
      });
      expect(q.correctIndex, 1);
    });

    test('lanza FormatException si RESP es inválido', () {
      expect(
        () => Question.fromJson(const {
          'pregunta': 'p',
          'OPC1': 'a',
          'OPC2': 'b',
          'OPC3': 'c',
          'OPC4': 'd',
          'RESP': 'OPC9',
        }),
        throwsA(isA<FormatException>()),
      );
    });

    test('parsea RESP como texto de la opción correcta', () {
      final q = Question.fromJson(const {
        'pregunta': 'Hermano mayor de nefi que no murmuró?',
        'OPC1': 'Laman',
        'OPC2': 'Sam',
        'OPC3': 'Lemuel',
        'OPC4': 'Todos murmuraron',
        'RESP': 'Sam',
      });
      expect(q.correctIndex, 1);
      expect(q.correctAnswer, 'Sam');
    });

    test('compara RESP con la opción ignorando mayúsculas y espacios', () {
      final q = Question.fromJson({
        'pregunta': '¿Libro?',
        'OPC1': '  Génesis  ',
        'OPC2': 'Éxodo',
        'OPC3': 'Levítico',
        'OPC4': 'Números',
        'RESP': 'génesis',
      });
      expect(q.correctIndex, 0);
    });
  });
}
