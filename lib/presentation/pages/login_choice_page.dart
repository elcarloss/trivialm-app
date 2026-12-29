import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../controllers/auth_controller.dart';
import 'privacy_policy_page.dart';

/// Pantalla de selección de acceso.
///
/// Reproduce el layout del screenshot `Screenshot_20260726_004814...jpg`:
/// cabecera azul con el título, fondo rosa, texto centrado
/// "Como quieres acceder al juego??" y cuatro botones apilados.
///
/// No navega explícitamente al menú principal: dispara la acción sobre
/// [AuthController] y el [AuthGate] raíz redibuja automáticamente la app
/// cuando hay una sesión activa.
class LoginChoicePage extends StatelessWidget {
  const LoginChoicePage({super.key, required this.auth});

  final AuthController auth;

  void _exitApp() {
    // En Android, sale del proceso de la app.
    SystemNavigator.pop(animated: true);
  }

  Future<void> _signInWithGoogle(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await auth.signInWithGoogle();
    if (!ok && auth.lastError != null) {
      messenger.showSnackBar(SnackBar(content: Text(auth.lastError!)));
    }
  }

  Future<void> _signInAsGuest() async {
    await auth.signInAsGuest();
  }

  void _openPrivacy(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: auth,
          builder: (context, _) {
            return Column(
              children: [
                const _Header(
                  title: 'Bienvenido a la Trivia del Libro de Mormón',
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Como quieres acceder al juego??',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 32),
                        _ActionButton(
                          icon: Icons.mail_outline,
                          label: 'Acceder con mi cuenta de Gmail',
                          onPressed: auth.isBusy
                              ? null
                              : () => _signInWithGoogle(context),
                          busy: auth.isBusy,
                        ),
                        const SizedBox(height: 12),
                        _ActionButton(
                          icon: Icons.person_outline,
                          label: 'Entrar como Invitado',
                          onPressed: auth.isBusy
                              ? null
                              : _signInAsGuest,
                        ),
                        const SizedBox(height: 12),
                        _ActionButton(
                          icon: Icons.shield_outlined,
                          label: 'Política de Privacidad',
                          onPressed: () => _openPrivacy(context),
                        ),
                        const SizedBox(height: 12),
                        _ActionButton(
                          icon: Icons.exit_to_app,
                          label: 'Salir',
                          onPressed: _exitApp,
                        ),
                      ],
                    ),
                  ),
                ),
                if (auth.isBusy)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 24),
                    child: CircularProgressIndicator(),
                  ),
              ],
            );
          },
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
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      color: AppTheme.headerBlue,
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

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 360),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: Colors.black87),
        label: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(label, textAlign: TextAlign.center),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor:
              disabled ? const Color(0xFFE0E0E0) : AppTheme.buttonWhite,
          foregroundColor: Colors.black87,
          alignment: Alignment.center,
          padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: const BorderSide(color: Color(0xFFE9A8A8), width: 2),
          ),
        ),
      ),
    );
  }
}
