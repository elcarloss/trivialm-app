import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trivialm_app/data/datasources/google_auth_datasource.dart';
import 'package:trivialm_app/data/models/user_session.dart';
import 'package:trivialm_app/data/repositories/auth_repository.dart';

/// Stub de [GoogleAuthDatasource] que no toca Google Sign-In real.
class FakeGoogleAuth implements GoogleAuthDatasource {
  UserSession? nextSession;
  int signInCalls = 0;

  @override
  Future<UserSession?> signIn() async {
    signInCalls += 1;
    return nextSession;
  }

  @override
  Future<void> signOut() async {}

  @override
  Future<void> disconnect() async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late AuthRepository repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    repo = AuthRepository(
      googleAuth: FakeGoogleAuth(),
      prefs: prefs,
    );
  });

  test('currentSession() es null al inicio', () {
    expect(repo.currentSession(), isNull);
  });

  test('signInAsGuest persiste y devuelve sesión de invitado', () async {
    final session = await repo.signInAsGuest();
    expect(session, UserSession.guest);
    expect(session.isGuest, isTrue);
    expect(repo.currentSession(), isNotNull);
  });

  test('signInWithGoogle guarda la sesión recibida', () async {
    final fake = FakeGoogleAuth();
    fake.nextSession = const UserSession(
      displayName: 'Ana',
      email: 'ana@gmail.com',
      photoUrl: 'https://example.com/photo.png',
      isGuest: false,
    );
    final r = AuthRepository(googleAuth: fake, prefs: prefs);

    final session = await r.signInWithGoogle();
    expect(session, isNotNull);
    expect(session!.displayName, 'Ana');
    expect(session.email, 'ana@gmail.com');
    expect(session.isGuest, isFalse);
    expect(fake.signInCalls, 1);

    final stored = prefs.getString('user_session_v1');
    expect(stored, isNotNull);
    final json = jsonDecode(stored!) as Map<String, dynamic>;
    expect(json['name'], 'Ana');
    expect(json['email'], 'ana@gmail.com');
  });

  test('signInWithGoogle devuelve null si Google canceló', () async {
    final fake = FakeGoogleAuth()..nextSession = null;
    final r = AuthRepository(googleAuth: fake, prefs: prefs);

    final session = await r.signInWithGoogle();
    expect(session, isNull);
  });

  test('signOut borra la sesión persistida', () async {
    await repo.signInAsGuest();
    expect(repo.currentSession(), isNotNull);
    await repo.signOut();
    expect(repo.currentSession(), isNull);
  });

  test('currentSession ignora JSON corrupto', () {
    prefs.setString('user_session_v1', 'esto no es json');
    expect(repo.currentSession(), isNull);
  });
}
