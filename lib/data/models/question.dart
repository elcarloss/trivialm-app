import 'package:equatable/equatable.dart';

/// Pregunta individual de la trivia.
///
/// Estructura del JSON:
/// ```json
/// {
///   "pregunta": "...",
///   "OPC1": "...",
///   "OPC2": "...",
///   "OPC3": "...",
///   "OPC4": "...",
///   "RESP": "<texto de la opción correcta>"
/// }
/// ```
///
/// En producción el campo [RESP] trae el texto literal de la respuesta
/// correcta (por ejemplo `"Sam"` o `"1 Nefi 3:7"`). Se resuelve buscando
/// la opción cuyo texto coincida con [RESP] (comparación insensible a
/// mayúsculas y espacios). Como fallback también se aceptan los formatos
/// históricos `OPC1..OPC4` y `1..4`.
class Question extends Equatable {
  const Question({
    required this.text,
    required this.options,
    required this.correctIndex,
  });

  final String text;
  final List<String> options; // tamaño 4
  final int correctIndex; // 0..3

  factory Question.fromJson(Map<String, dynamic> json) {
    final options = <String>[
      json['OPC1'] as String,
      json['OPC2'] as String,
      json['OPC3'] as String,
      json['OPC4'] as String,
    ];
    final raw = (json['RESP'] as String).trim();
    var correctIndex = _indexFromOptionLabel(raw.toUpperCase());
    if (correctIndex < 0) {
      correctIndex = _indexFromMatchingText(raw, options);
    }
    if (correctIndex < 0) {
      throw FormatException(
        'Respuesta inválida "${json['RESP']}" en pregunta "${json['pregunta']}"',
      );
    }
    return Question(
      text: json['pregunta'] as String,
      options: options,
      correctIndex: correctIndex,
    );
  }

  /// Resuelve referencias tipo "OPC1" / "1" / "OPC4".
  static int _indexFromOptionLabel(String resp) {
    switch (resp) {
      case 'OPC1':
      case '1':
        return 0;
      case 'OPC2':
      case '2':
        return 1;
      case 'OPC3':
      case '3':
        return 2;
      case 'OPC4':
      case '4':
        return 3;
      default:
        return -1;
    }
  }

  /// Busca el índice cuyo texto de opción coincide con [resp], ignorando
  /// mayúsculas y diferencias de espacios al inicio/final.
  static int _indexFromMatchingText(String resp, List<String> options) {
    final target = resp.toLowerCase();
    for (var i = 0; i < options.length; i++) {
      if (options[i].trim().toLowerCase() == target) return i;
    }
    return -1;
  }

  String get correctAnswer => options[correctIndex];

  @override
  List<Object?> get props => [text, options, correctIndex];
}
