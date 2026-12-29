import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_session.dart';

/// Capa fina sobre [GoogleSignIn] para mantener el resto de la app
/// independiente del paquete externo (facilita testing).
class GoogleAuthDatasource {
  GoogleAuthDatasource({GoogleSignIn? googleSignIn})
      : _googleSignIn = googleSignIn ??
            GoogleSignIn(
              scopes: const <String>[
                'email',
                'profile',
              ],
              // El `serverClientId` se puede dejar vacío si solo quieres
              // recuperar datos básicos del perfil (nombre, correo, foto).
              // Si más adelante necesitas tokens de servidor, configura aquí
              // el "Web client ID" de Google Cloud Console.
            );

  final GoogleSignIn _googleSignIn;

  /// Abre el selector de cuenta de Google. Devuelve `null` si el usuario
  /// cancela el diálogo.
  Future<UserSession?> signIn() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return null;
      return UserSession(
        displayName: account.displayName ??
            account.email.split('@').first,
        email: account.email,
        photoUrl: account.photoUrl,
        isGuest: false,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> signOut() => _googleSignIn.signOut();

  Future<void> disconnect() => _googleSignIn.disconnect();
}
