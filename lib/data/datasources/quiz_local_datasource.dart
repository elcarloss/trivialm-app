import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;

import '../../core/constants/app_constants.dart';
import '../models/question.dart';

/// Acceso local a las preguntas de trivia.
///
/// Las preguntas se incluyen empaquetadas en el APK como assets
/// (`assets/quizlm/*.json`), por lo que la app no necesita conexión a
/// Internet para jugar. Cada archivo se considera un lote y se entrega
/// al [QuizRepository] en el orden declarado en
/// [AppConstants.localQuestionAssets].
class QuizLocalDatasource {
  QuizLocalDatasource({AssetBundle? bundle})
      : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  /// Devuelve los lotes de preguntas en orden ascendente.
  ///
  /// Si un asset no se encuentra o tiene un formato inválido, se lanza
  /// [QuizLoadException] (debe ser detectado en build, no en runtime).
  Future<List<List<Question>>> loadAllBatches() async {
    final batches = <List<Question>>[];
    for (final fileName in AppConstants.localQuestionAssets) {
      final path = '${AppConstants.quizAssetsPath}$fileName';
      final raw = await _bundle.loadString(path);
      batches.add(_parseBatch(raw, fileName));
    }
    return batches;
  }

  List<Question> _parseBatch(String raw, String fileName) {
    final body = jsonDecode(raw);
    if (body is! List) {
      throw QuizLoadException('Estructura JSON inesperada en $fileName.');
    }
    return body
        .cast<Map<String, dynamic>>()
        .map(Question.fromJson)
        .toList(growable: false);
  }
}

/// Error al cargar las preguntas empaquetadas (normalmente un problema
/// de build: asset faltante o mal formado).
class QuizLoadException implements Exception {
  QuizLoadException(this.message);
  final String message;
  @override
  String toString() => 'QuizLoadException: $message';
}