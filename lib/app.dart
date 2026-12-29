import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'data/datasources/google_auth_datasource.dart';
import 'data/datasources/quiz_local_datasource.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/quiz_repository.dart';
import 'data/repositories/records_repository.dart';
import 'presentation/controllers/auth_controller.dart';
import 'presentation/pages/help_page.dart';
import 'presentation/pages/home_menu_page.dart';
import 'presentation/pages/login_choice_page.dart';
import 'presentation/pages/sud_apps_page.dart';

/// Widget raíz. Construye el grafo de dependencias simple (sin get_it)
/// para mantener el proyecto ligero.
class TriviaApp extends StatelessWidget {
  const TriviaApp({super.key, required this.prefs});

  final SharedPreferences prefs;

  @override
  Widget build(BuildContext context) {
    final googleAuth = GoogleAuthDatasource();
    final authRepo = AuthRepository(
      googleAuth: googleAuth,
      prefs: prefs,
    );
    final authController = AuthController(authRepo);

    final datasource = QuizLocalDatasource();
    final quizRepo = QuizRepository(datasource);
    final recordsRepo = RecordsRepository(prefs);

    return MaterialApp(
      title: 'Trivia del Libro de Mormón',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es'), Locale('en')],
      home: AuthGate(
        auth: authController,
        quizRepository: quizRepo,
        recordsRepository: recordsRepo,
      ),
      routes: <String, WidgetBuilder>{
        '/help': (_) => const HelpPage(),
        '/sud-apps': (_) => const SudAppsPage(),
      },
    );
  }
}

/// Decide qué pantalla mostrar según exista o no una sesión activa.
///
/// Reacciona a los cambios de [AuthController] para que el logout desde
/// el menú principal redirija automáticamente al login.
class AuthGate extends StatelessWidget {
  const AuthGate({
    super.key,
    required this.auth,
    required this.quizRepository,
    required this.recordsRepository,
  });

  final AuthController auth;
  final QuizRepository quizRepository;
  final RecordsRepository recordsRepository;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: auth,
      builder: (context, _) {
        if (auth.isAuthenticated) {
          return HomeMenuPage(
            auth: auth,
            quizRepository: quizRepository,
            recordsRepository: recordsRepository,
          );
        }
        return LoginChoicePage(auth: auth);
      },
    );
  }
}
