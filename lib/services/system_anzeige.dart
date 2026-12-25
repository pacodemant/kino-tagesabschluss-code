import 'package:flutter/foundation.dart';
import 'package:kino_bar_app/config/app_variante.dart';
import 'package:kino_bar_app/services/api_upload_service.dart';

/// Ob die App gerade im Testbetrieb ist (Run 537): Das aktive Kino sendet an
/// die Sandbox. Steuert nur die Farbe (Kopfzeile und Figuren orange statt
/// rot), nicht den Versand; der liest das System selbst.
class SystemAnzeige {
  const SystemAnzeige._();

  static final ValueNotifier<bool> testbetrieb =
      ValueNotifier<bool>(AppVariante.istTestApp);

  static Future<void> fuerKino(String kinoId) async {
    testbetrieb.value = !await ApiUploadService.ladeLiveModus(kinoId);
  }
}
