import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/models/game_mode.dart';
import '../../data/models/question.dart';
import '../../data/repositories/quiz_repository.dart';
import '../../data/repositories/records_repository.dart';
import '../controllers/auth_controller.dart';
import '../widgets/illustration_placeholder.dart';
import 'quiz_page.dart';
import 'records_page.dart';

/// Pantalla principal con la imagen del Libro de Mormón y el menú de opciones.
///
/// Las dos opciones de trivia (Normal / Con tiempo) ya no abren un selector
/// de niveles: cargan todos los lotes disponibles de preguntas y los
/// entregan a [QuizPage] como una sucesión continua.
class HomeMenuPage extends StatelessWidget {
  const HomeMenuPage({
    super.key,
    required this.auth,
    required this.quizRepository,
    required this.recordsRepository,
  });

  final AuthController auth;
  final QuizRepository quizRepository;
  final RecordsRepository recordsRepository;

  Future<void> _startGame(BuildContext context, GameMode mode) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _LoadingDialog(message: 'Cargando preguntas...'),
    );

    List<List<Question>> batches;
    try {
      batches = await quizRepository.loadAvailableBatches();
    } catch (e) {
      if (navigator.canPop()) {
        navigator.pop();
      }
      messenger.showSnackBar(
        const SnackBar(
          content: Text(
            'No se pudieron cargar las preguntas. Verifica tu conexión.',
          ),
        ),
      );
      return;
    }

    if (batches.isEmpty) {
      if (navigator.canPop()) {
        navigator.pop();
      }
      messenger.showSnackBar(
        const SnackBar(
          content: Text('No hay preguntas disponibles por ahora.'),
        ),
      );
      return;
    }

    if (navigator.canPop()) {
      navigator.pop();
    }

    await navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => QuizPage(
          mode: mode,
          batches: batches,
          recordsRepository: recordsRepository,
          displayName: auth.session?.displayName ?? 'Jugador',
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    await auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final user = auth.session;
    final userName = user?.displayName ?? 'Jugador';
    final isGuest = user?.isGuest ?? true;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: auth,
          builder: (context, _) {
            return SingleChildScrollView(
              child: Column(
                children: [
                  const _Header(title: 'TRIVIA DEL LIBRO DE MORMON'),
                  const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 12,
                    ),
                    child: TriviaIllustration(),
                  ),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (user != null && !isGuest && user.photoUrl != null)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: CircleAvatar(
                              radius: 16,
                              backgroundImage:
                                  NetworkImage(user.photoUrl!),
                            ),
                          ),
                        Text(
                          'Bienvenido:$userName',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  MenuButton(
                    label: 'Trivia Normal',
                    onPressed: () => _startGame(context, GameMode.normal),
                  ),
                  const SizedBox(height: 12),
                  MenuButton(
                    label: 'Trivia con tiempo',
                    onPressed: () => _startGame(context, GameMode.timed),
                  ),
                  const SizedBox(height: 12),
                  MenuButton(
                    label: 'Records',
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => RecordsPage(
                          recordsRepository: recordsRepository,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  MenuButton(
                    label: 'Otras Aplicaciones SUD',
                    onPressed: () =>
                        Navigator.of(context).pushNamed('/sud-apps'),
                  ),
                  const SizedBox(height: 12),
                  MenuButton(
                    label: 'Ayuda',
                    onPressed: () =>
                        Navigator.of(context).pushNamed('/help'),
                  ),
                  const SizedBox(height: 12),
                  if (!isGuest)
                    MenuButton(
                      label: 'Cerrar sesión',
                      onPressed: _signOut,
                    ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _LoadingDialog extends StatelessWidget {
  const _LoadingDialog({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Row(
          children: [
            const CircularProgressIndicator(),
            const SizedBox(width: 16),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      color: Theme.of(context).appBarTheme.backgroundColor,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}