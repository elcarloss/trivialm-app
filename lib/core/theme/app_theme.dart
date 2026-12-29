import 'package:flutter/material.dart';

/// Tema visual inspirado en los pantallazos de la app original:
/// cabecera azul intenso, fondo rosa pastel, acentos amarillos en
/// juego y tipografía oscura sobre los CTAs.
class AppTheme {
  AppTheme._();

  // --- Paleta extraída de los screenshots ---
  static const Color headerBlue = Color(0xFF3F51B5); // barra superior azul
  static const Color backgroundPink = Color(0xFFF7B6B5); // fondo rosa
  static const Color gameYellow = Color(0xFFFFC857); // barra de stats amarilla
  static const Color buttonWhite = Color(0xFFF1F1F1); // CTAs blanco/grises
  static const Color answerBlue = Color(0xFF4F86F7); // opciones de respuesta
  static const Color answerBlueDisabled = Color(0xFFB0BBD9);
  static const Color correctGreen = Color(0xFF2E7D32);
  static const Color wrongRed = Color(0xFFC62828);
  static const Color lifeRed = Color(0xFFE53935);

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    final scheme = ColorScheme.fromSeed(
      seedColor: headerBlue,
      primary: headerBlue,
      secondary: gameYellow,
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: backgroundPink,
      appBarTheme: const AppBarTheme(
        backgroundColor: headerBlue,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      textTheme: base.textTheme.apply(
        bodyColor: Colors.black87,
        displayColor: Colors.black87,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonWhite,
          foregroundColor: Colors.black87,
          textStyle: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: const BorderSide(color: Color(0xFFE9A8A8), width: 2),
          ),
        ),
      ),
    );
  }
}

/// Botón reutilizable tipo "card" de los menús.
class MenuButton extends StatelessWidget {
  const MenuButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.width,
  });

  final String label;
  final VoidCallback onPressed;
  final double? width;

  @override
  Widget build(BuildContext context) {
    final btn = ElevatedButton(onPressed: onPressed, child: Text(label));
    return width == null ? btn : SizedBox(width: width, child: btn);
  }
}
