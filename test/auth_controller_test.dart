import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trivialm_app/data/datasources/google_auth_datasource.dart';
import 'package:trivialm_app/data/models/user_session.dart';
import 'package:trivialm_app/data/repositories/auth_repository.dart';
import 'package:trivialm_app/presentation/controllers/auth_controller.dart';

class FakeGoogleAuth implements GoogleAuthDatasource {
  UserSession? nextSession;

  @override
  Future<UserSession?> signIn() async => nextSession;

  @override
  Future<void> signOut() async {}

  @override
  Future<void> disconnect() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AuthRepository repo;
  late FakeGoogleAuth fakeGoogle;
  late AuthController controller;

  Future<AuthController> build({Map<String, Object> initialPrefs = const {}}) async {
    SharedPreferences.setMockInitialValues(initialPrefs);
    final prefs = await SharedPreferences.getInstance();
    fakeGoogle = FakeGoogleAuth();
    repo = AuthRepository(googleAuth: fakeGoogle, prefs: prefs);
    return AuthController(repo);
  }

  test('Inicia sin sesión cuando no hay nada en prefs', () async {
    controller = await build();
    expect(controller.session, isNull);
    expect(controller.isAuthenticated, isFalse);
  });

  test('Inicia con sesión si hay un user_session_v1 guardado', () async {
    controller = await build(initialPrefs: {
      'user_session_v1':
          '{"name":"Pedro","email":"p@x.com","photo":null,"guest":false}',
    });
    expect(controller.session, isNotNull);
    expect(controller.session!.displayName, 'Pedro');
  });

  test('signInAsGuest activa la sesión de invitado', () async {
    controller = await build();
    await controller.signInAsGuest();
    expect(controller.session, isNotNull);
    expect(controller.session!.isGuest, isTrue);
    expect(controller.isAuthenticated, isTrue);
  });

  test('signInWithGoogle exitoso activa la sesión', () async {
    controller = await build();
    fakeGoogle.nextSession = const UserSession(
      displayName: 'Maria',
      email: 'm@x.com',
      isGuest: false,
    );
    final ok = await controller.signInWithGoogle();
    expect(ok, isTrue);
    expect(controller.session!.displayName, 'Maria');
    expect(controller.lastError, isNull);
  });

  test('signInWithGoogle devuelve false y guarda error si Google cancela',
      () async {
    controller = await build();
    fakeGoogle.nextSession = null;
    final ok = await controller.signInWithGoogle();
    expect(ok, isFalse);
    expect(controller.lastError, isNotNull);
    expect(controller.session, isNull);
  });

  test('signOut limpia la sesión', () async {
    controller = await build();
    await controller.signInAsGuest();
    expect(controller.isAuthenticated, isTrue);
    await controller.signOut();
    expect(controller.session, isNull);
    expect(controller.isAuthenticated, isFalse);
  });

  test('notifyListeners se dispara en cada cambio de estado', () async {
    controller = await build();
    var calls = 0;
    controller.addListener(() => calls += 1);
    await controller.signInAsGuest();
    expect(calls, greaterThanOrEqualTo(2)); // busy=true, busy=false + sesión
    calls = 0;
    await controller.signOut();
    expect(calls, greaterThanOrEqualTo(1));
  });
}
