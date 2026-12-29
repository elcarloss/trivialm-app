class AppConstants {
  AppConstants._();

  /// Ruta dentro del bundle de assets donde están los JSONs de preguntas.
  static const String quizAssetsPath = 'assets/quizlm/';

  /// Nombres exactos de los JSONs de preguntas incluidos en la app,
  /// en el orden en que se entregan al jugador.
  static const List<String> localQuestionAssets = [
    'quizlm.json',
    'quizlm2.json',
    'quizlm3.json',
    'quizlm4.json',
    'quizlm5.json',
    'quizlm6.json',
    'quizlm7.json',
  ];

  /// Modos de juego.
  /// - [normal]: sin límite de tiempo.
  /// - [timed]: 60 segundos por lote.
  static const String modeNormal = 'normal';
  static const String modeTimed = 'timed';

  /// Vidas iniciales en cualquier modo.
  static const int initialLives = 3;

  /// Puntos ganados por respuesta correcta.
  static const int pointsPerCorrect = 50;

  /// Cada esta cantidad de puntos se otorga una vida extra.
  static const int pointsPerExtraLife = 1500;

  /// Tiempo total en segundos para el modo "Trivia con tiempo" por lote.
  static const int timedDurationSeconds = 60;

  /// Nombre por defecto cuando se juega sin login.
  static const String defaultPlayerName = 'Jugador';

  /// Claves de SharedPreferences.
  static const String prefsRecordsKey = 'records_v1';

  /// Otras aplicaciones SUD que se muestran en la pantalla dedicada.
  /// Cada entrada contiene el nombre a mostrar y la URL que abre [url_launcher].
  static const List<({String name, String url})> sudApps = [
    (name: 'Libro de Mormón', url: 'https://play.google.com/store/apps/details?id=com.appybuilder.davburgos7.LibroDeMormon'),
    (name: 'Inspiración SUD', url: 'https://play.google.com/store/apps/details?id=com.appybuilder.davburgos7.InspiracionSUD'),
    (name: 'Gasolineras México', url: 'https://play.google.com/store/apps/details?id=com.appybuilder.davburgos7.GasolinerasMX'),
  ];
}
