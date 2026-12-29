import 'package:flutter/material.dart';

/// Pantalla estática con las reglas del juego (espejo del
/// screenshot `Screenshot_20260726_004836...jpg`).
class HelpPage extends StatelessWidget {
  const HelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(title: const Text('Ayuda')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: const [
            _SectionTitle('Bienvenido a la Trivia del Libro de Mormón'),
            _Body(
              'Esta aplicación es creó con el fin de poner a prueba nuestros conocimientos del Libro de Mormón. '
              'Cuenta con el fin de aprender nuevas cosas acerca de él.',
            ),
            SizedBox(height: 12),
            _Body(
              'Actualmente se cuenta con una base de datos de preguntas sobre el Libro de Mormón engiobadas en niveles '
              'de 10 preguntas cada uno, cada pregunta "vale" 50 puntos.',
            ),
            SizedBox(height: 16),
            _SectionTitle('Mecánica de la trivia'),
            _Body(
              'En el modo "Trivia con tiempo" se cuenta con 1 minuto para responder 10 preguntas. '
              'Si el tiempo se gana tienes la opción de intentarlo de nuevo o salir de la aplicación. '
              'Tienes hasta 3 oportunidades para intentar contestar completamente la trivia.',
            ),
            SizedBox(height: 16),
            _SectionTitle('Sobre las oportunidades de juego "vidas"'),
            _Body(
              'Cada 1500 puntos ganarás una vida extra. Puedes obtener 2 vidas extras al presionar el icono de corazón '
              'en la parte superior de la pantalla.',
            ),
            SizedBox(height: 16),
            _SectionTitle('Sobre el modo normal'),
            _Body(
              'En el modo normal no hay límite de tiempo. Dispones de 3 vidas iniciales y cada respuesta correcta '
              'suma 50 puntos.',
            ),
            SizedBox(height: 16),
            _Body(
              'Regresa a la pantalla principal con el botón regresar de tu teléfono.',
              style: TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.black87,
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body(this.text, {this.style});
  final String text;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: style ??
          const TextStyle(color: Colors.black87, fontSize: 14, height: 1.35),
    );
  }
}


