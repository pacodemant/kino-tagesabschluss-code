import 'dart:typed_data';

/// Native App und Tests: kein QR-Leser (Run 535).
class QrLeserService {
  static Future<bool> verfuegbar() async => false;

  static Future<String?> lese(Uint8List bild) async => null;
}
