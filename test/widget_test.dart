// Smoke test que valida que el AuthGate muestre el login cuando no hay
// sesión y el menú principal cuando sí la hay.

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:trivialm_app/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Sin sesión guardada muestra LoginChoicePage', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(TriviaApp(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.text('Bienvenido a la Trivia del Libro de Mormón'),
        findsOneWidget);
    expect(find.text('Acceder con mi cuenta de Gmail'), findsOneWidget);
    expect(find.text('Entrar como Invitado'), findsOneWidget);
    expect(find.text('Política de Privacidad'), findsOneWidget);
    expect(find.text('Salir'), findsOneWidget);
  });

  testWidgets('Con sesión guardada muestra directamente HomeMenuPage',
      (tester) async {
    SharedPreferences.setMockInitialValues({
      'user_session_v1':
          '{"name":"Carlos","email":"carlos@example.com","photo":null,"guest":false}',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(TriviaApp(prefs: prefs));
    await tester.pumpAndSettle();

    expect(find.text('TRIVIA DEL LIBRO DE MORMON'), findsOneWidget);
    expect(find.text('Bienvenido:Carlos'), findsOneWidget);
    expect(find.text('Trivia Normal'), findsOneWidget);
  });
}
