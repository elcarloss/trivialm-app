import 'package:equatable/equatable.dart';

/// Sesión activa del usuario. Se persiste en [SharedPreferences] y se
/// reconstruye al iniciar la app para mantener iniciada la sesión entre
/// lanzamientos.
class UserSession extends Equatable {
  const UserSession({
    required this.displayName,
    this.email,
    this.photoUrl,
    this.isGuest = false,
  });

  /// Nombre a mostrar en el menú ("Bienvenido: `{nombre}`").
  final String displayName;

  /// Correo si el usuario entró con Google.
  final String? email;

  /// Foto de perfil (opcional).
  final String? photoUrl;

  /// True si entró como invitado.
  final bool isGuest;

  static const UserSession guest =
      UserSession(displayName: 'Jugador', isGuest: true);

  Map<String, dynamic> toJson() => {
        'name': displayName,
        'email': email,
        'photo': photoUrl,
        'guest': isGuest,
      };

  factory UserSession.fromJson(Map<String, dynamic> j) => UserSession(
        displayName: (j['name'] as String?) ?? 'Jugador',
        email: j['email'] as String?,
        photoUrl: j['photo'] as String?,
        isGuest: (j['guest'] as bool?) ?? false,
      );

  @override
  List<Object?> get props => [displayName, email, photoUrl, isGuest];
}
