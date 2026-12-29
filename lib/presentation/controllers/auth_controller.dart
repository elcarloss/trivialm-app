import 'package:flutter/foundation.dart';

import '../../data/models/user_session.dart';
import '../../data/repositories/auth_repository.dart';

/// Estado de autenticación expuesto a la UI vía [ChangeNotifier].
///
/// Permite que `app.dart` cambie la ruta mostrada (login ↔ menú) y que
/// las páginas reaccionen al nombre de usuario / opción de logout.
class AuthController extends ChangeNotifier {
  AuthController(this._repo) : _session = _repo.currentSession();

  final AuthRepository _repo;
  UserSession? _session;
  bool _busy = false;
  String? _lastError;

  /// Sesión actual o `null` si el usuario no está autenticado.
  UserSession? get session => _session;

  bool get isAuthenticated => _session != null;
  bool get isBusy => _busy;
  String? get lastError => _lastError;

  Future<bool> signInWithGoogle() async {
    if (_busy) return false;
    _busy = true;
    _lastError = null;
    notifyListeners();
    try {
      final s = await _repo.signInWithGoogle();
      if (s == null) {
        _lastError = 'No se pudo iniciar sesión con Google';
        return false;
      }
      _session = s;
      return true;
    } catch (e) {
      _lastError = e.toString();
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signInAsGuest() async {
    if (_busy) return;
    _busy = true;
    _lastError = null;
    notifyListeners();
    try {
      _session = await _repo.signInAsGuest();
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    await _repo.signOut();
    _session = null;
    notifyListeners();
  }
}
