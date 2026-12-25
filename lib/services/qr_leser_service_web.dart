import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

// BarcodeDetector (Shape Detection API): laut MDN-Kompatibilitätsdaten
// ohne Schalter in Chrome für Android ab 83, Chrome am Mac und auf
// ChromeOS; nicht in Safari (iOS/Mac nur mit Entwicklerschalter),
// Firefox, Chrome unter Windows/Linux. Erkennung läuft auf dem Gerät,
// das Foto verlässt es nicht.

@JS('BarcodeDetector')
extension type _BarcodeDetector._(JSObject _) implements JSObject {
  external factory _BarcodeDetector(_DetectorOptionen optionen);
  external static JSPromise<JSArray<JSString>> getSupportedFormats();
  external JSPromise<JSArray<_Barcode>> detect(JSObject bild);
}

extension type _DetectorOptionen._(JSObject _) implements JSObject {
  external factory _DetectorOptionen({JSArray<JSString> formats});
}

extension type _Barcode._(JSObject _) implements JSObject {
  external String get rawValue;
}

@JS('Blob')
extension type _Blob._(JSObject _) implements JSObject {
  external factory _Blob(JSArray<JSAny> teile);
}

@JS('createImageBitmap')
external JSPromise<JSObject> _createImageBitmap(JSObject quelle);

/// Web: QR-Code über den BarcodeDetector des Browsers (Run 535).
class QrLeserService {
  /// Ob dieser Browser QR-Codes lesen kann.
  static Future<bool> verfuegbar() async {
    try {
      if (!globalContext.has('BarcodeDetector')) return false;
      final List<String> formate =
          (await _BarcodeDetector.getSupportedFormats().toDart).toDart
              .map((JSString f) => f.toDart)
              .toList();
      return formate.contains('qr_code');
    } catch (_) {
      return false;
    }
  }

  /// Inhalt des ersten QR-Codes im Foto, null wenn keiner erkannt wurde.
  static Future<String?> lese(Uint8List bild) async {
    try {
      final _Blob blob = _Blob(<JSAny>[bild.toJS].toJS);
      final JSObject bitmap = await _createImageBitmap(blob).toDart;
      final _BarcodeDetector detector = _BarcodeDetector(
        _DetectorOptionen(formats: <JSString>['qr_code'.toJS].toJS),
      );
      final List<_Barcode> treffer = (await detector.detect(bitmap).toDart)
          .toDart;
      for (final _Barcode code in treffer) {
        if (code.rawValue.trim().isNotEmpty) return code.rawValue;
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
