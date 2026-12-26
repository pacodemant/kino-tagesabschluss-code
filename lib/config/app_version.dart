import 'package:kino_bar_app/config/app_variante.dart';

// Zweck: Einzige Quelle für den Versionsstring, der auf Kinoauswahl- und
// Startmenü-Seite angezeigt wird. Vorher an beiden Stellen als
// String-Literal dupliziert (Risiko: eine Stelle wird bei einem Run
// vergessen zu aktualisieren).
class AppVersion {
  const AppVersion._();

  static const String text = 'Web App 0.9.194 · r541c';

  /// Anzeige auf Startmenü und Kinoauswahl; die Test-App nennt sich so.
  static String get anzeige => AppVariante.istTestApp
      ? text.replaceFirst('Web App', 'Test-App')
      : text;
}
