import 'package:flutter/foundation.dart';

/// Unterscheidet die Test-App (eigener Link, Unterordner /test/) von der
/// Live-App (Run 536). Gesetzt beim Bauen:
/// `flutter build web --dart-define=TEST_APP=true`, siehe deploy.yml.
/// Ohne diese Angabe ist es immer die Live-App.
class AppVariante {
  const AppVariante._();

  static const bool _ausBuild = bool.fromEnvironment('TEST_APP');

  @visibleForTesting
  static bool? testUeberschreibung;

  static bool get istTestApp => testUeberschreibung ?? _ausBuild;

  /// Beide Apps liegen auf derselben Domain, der Browser gibt ihnen
  /// deshalb denselben Speicher. Eigene Namen halten Abrechnungen, Keys
  /// und Einstellungen getrennt. Die Live-App behält die alten Namen.
  static String box(String name) => istTestApp ? 'test_$name' : name;

  static const String prefsPraefix = 'testapp.';
}
