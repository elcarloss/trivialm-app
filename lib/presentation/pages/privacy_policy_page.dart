import 'package:flutter/material.dart';

/// Política de privacidad estática. En una versión de producción se
/// reemplaza por el contenido legal definitivo del producto.
class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Política de Privacidad')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            Text(
              'Política de Privacidad',
              textAlign: TextAlign.center,
              style:
                  TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            _Section(
              title: '1. Datos que recopilamos',
              body:
                  'Si inicias sesión con tu cuenta de Google, almacenamos tu '
                  'nombre, correo electrónico y foto de perfil únicamente con '
                  'el fin de personalizar tu experiencia en la Trivia. '
                  'Si entras como invitado, no guardamos datos personales.',
            ),
            _Section(
              title: '2. Uso de la información',
              body:
                  'Tus datos se utilizan exclusivamente para mostrar tu '
                  'nombre en el menú principal ("Bienvenido: <nombre>") y '
                  'guardar tus records de puntaje. No se comparten con '
                  'terceros ni se usan para publicidad.',
            ),
            _Section(
              title: '3. Almacenamiento',
              body:
                  'La sesión activa y los records se guardan localmente '
                  'en tu dispositivo (SharedPreferences). No se suben a '
                  'ningún servidor externo.',
            ),
            _Section(
              title: '4. Permisos',
              body:
                  'La aplicación no solicita acceso a cámara, micrófono, '
                  'contactos, ubicación ni almacenamiento externo. El único '
                  'permiso utilizado es el de Internet para descargar las '
                  'preguntas del trivia.',
            ),
            _Section(
              title: '5. Contacto',
              body:
                  'Si tienes preguntas sobre esta política, escribe a '
                  'soporte@trivialm.example.com.',
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: const TextStyle(
              color: Colors.black87,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
