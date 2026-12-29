import '../datasources/quiz_local_datasource.dart';
import '../models/question.dart';

/// Fachada del acceso a preguntas.
///
/// Las preguntas vienen empaquetadas en el APK; la app las recorre como
/// una sucesión continua de lotes.
class QuizRepository {
  QuizRepository(this._ds);

  final QuizLocalDatasource _ds;

  /// Devuelve los lotes de preguntas empaquetadas en orden ascendente.
  /// Cada elemento es la lista de [Question] de un JSON.
  Future<List<List<Question>>> loadAvailableBatches() =>
      _ds.loadAllBatches();
}