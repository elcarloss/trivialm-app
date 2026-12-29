import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Mejor puntaje histórico del jugador por modo de juego.
///
/// Con el flujo continuo de lotes, ya no existe el concepto de nivel: el
/// récord es simplemente el mejor puntaje alcanzado en cualquier partida
/// del modo indicado (normal o con tiempo).
class GameRecord {
  const GameRecord({
    required this.mode,
    required this.bestScore,
    required this.lastUpdated,
  });

  /// 'normal' o 'timed'.
  final String mode;
  final int bestScore;
  final DateTime lastUpdated;

  Map<String, dynamic> toJson() => {
        'mode': mode,
        'score': bestScore,
        'updated': lastUpdated.toIso8601String(),
      };

  factory GameRecord.fromJson(Map<String, dynamic> j) => GameRecord(
        mode: j['mode'] as String,
        bestScore: j['score'] as int,
        lastUpdated: DateTime.parse(j['updated'] as String),
      );
}

/// Persistencia simple en SharedPreferences (clave única, lista JSON).
class RecordsRepository {
  RecordsRepository(this._prefs);

  final SharedPreferences _prefs;

  /// Registra el resultado. Si ya existía un récord para ese modo y la
  /// nueva puntuación es mayor, lo reemplaza.
  ///
  /// Devuelve `true` si se actualizó el récord.
  Future<bool> register({
    required String mode,
    required int score,
  }) async {
    final all = _read();
    final existing = all[mode];
    if (existing != null && existing.bestScore >= score) {
      return false;
    }
    all[mode] = GameRecord(
      mode: mode,
      bestScore: score,
      lastUpdated: DateTime.now(),
    );
    await _write(all);
    return true;
  }

  /// Mejor récord de un modo concreto, o `null` si no hay.
  GameRecord? bestForMode(String mode) => _read()[mode];

  /// Todos los récords ordenados por puntaje descendente.
  List<GameRecord> all() {
    final list = _read().values.toList();
    list.sort((a, b) => b.bestScore.compareTo(a.bestScore));
    return list;
  }

  Map<String, GameRecord> _read() {
    final raw = _prefs.getString(AppConstants.prefsRecordsKey);
    if (raw == null || raw.isEmpty) return <String, GameRecord>{};
    try {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      return {
        for (final r in list) r['mode'] as String: GameRecord.fromJson(r),
      };
    } catch (_) {
      return <String, GameRecord>{};
    }
  }

  Future<void> _write(Map<String, GameRecord> records) async {
    final list = records.values.map((r) => r.toJson()).toList();
    await _prefs.setString(AppConstants.prefsRecordsKey, jsonEncode(list));
  }
}