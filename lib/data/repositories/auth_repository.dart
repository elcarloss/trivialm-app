import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../datasources/google_auth_datasource.dart';
import '../models/user_session.dart';

/// Repositorio de autenticación. Combina Google Sign-In (cuando aplica) y
/// la persistencia local de la sesión para que el usuario permanezca
/// conectado entre lanzamientos.
class AuthRepository {
  AuthRepository({
    required GoogleAuthDatasource googleAuth,
    required SharedPreferences prefs,
  })  : _google = googleAuth,
        _prefs = prefs;

  final GoogleAuthDatasource _google;
  final SharedPreferences _prefs;

  static const _sessionKey = 'user_session_v1';

  /// Devuelve la sesión persistida o `null` si no hay.
  UserSession? currentSession() {
    final raw = _prefs.getString(_sessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserSession.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Crea y persiste una sesión de invitado.
  Future<UserSession> signInAsGuest() async {
    await _save(UserSession.guest);
    return UserSession.guest;
  }

  /// Intenta autenticar con Google. Devuelve `null` si el usuario cancela
  /// o si ocurre un error (no red, configuración faltante, etc.).
  Future<UserSession?> signInWithGoogle() async {
    final session = await _google.signIn();
    if (session != null) {
      await _save(session);
    }
    return session;
  }

  /// Cierra la sesión: limpia Google y borra la sesión persistida.
  Future<void> signOut() async {
    try {
      await _google.signOut();
    } catch (_) {
      // Se ignora el error: no afecta el borrado local.
    }
    await _prefs.remove(_sessionKey);
  }

  Future<void> _save(UserSession s) async {
    await _prefs.setString(_sessionKey, jsonEncode(s.toJson()));
  }
}
