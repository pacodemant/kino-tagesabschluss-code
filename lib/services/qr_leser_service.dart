// QR-Code aus einem Foto lesen (Run 535), über BarcodeDetector des
// Browsers. Ohne Web (native App, Tests) gibt es keinen QR-Leser.
export 'qr_leser_service_web.dart'
    if (dart.library.io) 'qr_leser_service_stub.dart';
