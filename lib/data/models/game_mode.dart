/// Modo de juego seleccionado en el menú principal.
enum GameMode {
  normal,
  timed;

  String get label => switch (this) {
        GameMode.normal => 'Trivia Normal',
        GameMode.timed => 'Trivia con tiempo',
      };
}
