import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:kino_bar_app/pages/tagesabschluss_schritt2_seite.dart';
import 'package:kino_bar_app/services/beleg_scan_service.dart';
import 'package:kino_bar_app/services/zahlungsarten_config_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Run 530 auf der echten Schritt-2-Seite: Summenabweichung im Scan-Popup
/// und grüner Haken der Unterkachel nur bei stimmender Summe (seit Run 534
/// auch erst, wenn jede unbekannte Kartenart ausgewählt ist).
void main() {
  late Directory tempDir;
  int visaCent = 0;
  String zweiteArt = 'Visa';

  setUpAll(() async {
    await initializeDateFormatting('de_DE');
    tempDir = Directory.systemTemp.createTempSync('hive_s2_summe_');
    Hive.init(tempDir.path);
    await Hive.openBox('box_schritt2_entwuerfe');
    await Hive.openBox('box_schritt3_entwuerfe');
    await ZahlungsartenConfigService.laden();
    final File foto = File('${tempDir.path}/beleg.jpg')
      ..writeAsBytesSync(<int>[1, 2, 3]);

    final TestDefaultBinaryMessenger messenger =
        TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/image_picker'),
      (MethodCall _) async => foto.path,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (MethodCall _) async => <String>['wifi'],
    );
    BelegScanService.httpPostUeberschreibung =
        (Uri _, Map<String, String> _, String _) async => http.Response(
              jsonEncode(<String, dynamic>{
                'content': <dynamic>[
                  <String, dynamic>{
                    'text': jsonEncode(<String, dynamic>{
                      'kein_terminal_beleg': false,
                      'terminal_id': '12345678',
                      'zahlungsarten': <dynamic>[
                        <String, dynamic>{
                          'art': 'girocard',
                          'betrag_cent': 5000,
                        },
                        <String, dynamic>{
                          'art': zweiteArt,
                          'betrag_cent': visaCent,
                        },
                      ],
                      'gesamt_betrag_cent': 7000,
                    }),
                  },
                ],
              }),
              200,
            );
  });

  // Kein Hive.close(), siehe kein_beleg_moeglich_seite_test.dart.
  tearDownAll(() {
    BelegScanService.httpPostUeberschreibung = null;
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  int testNr = 0;

  setUp(() {
    zweiteArt = 'Visa';
    SharedPreferences.setMockInitialValues(<String, Object>{
      BelegScanService.anthropicKeyPrefKey: 'test',
    });
  });

  Future<void> warte(WidgetTester tester) async {
    for (int i = 0; i < 10; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 30)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Beleg scannen und übernehmen (Gesamt laut Beleg immer 70,00 €,
  /// Girocard 50,00 €), danach einen zweiten Beleg anlegen, damit die
  /// Unterkacheln erscheinen.
  Future<void> scanneMitVisa(WidgetTester tester, int cent) async {
    visaCent = cent;
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: TagesabschlussSchritt2Seite(
          kinoId: 'kino_summe_${testNr++}',
          kinoName: 'Test',
          scheineCent: 0,
          loseMuenzenCent: 0,
          rollenCent: 0,
          umschlaegeCent: 0,
          wechselgeldSollwertCent: 0,
          barBestandAbzglWechselgeldCent: 0,
          stueckzahlen: const <String, int>{},
          loseMuenzenNachArtCent: const <String, int>{},
        ),
      ),
    );
    await warte(tester);
    await tester.tap(find.byIcon(Icons.camera_alt_outlined).first);
    await warte(tester);
  }

  Future<void> uebernehmenUndZweiterBeleg(WidgetTester tester) async {
    await tester.tap(find.text('übernehmen'));
    await warte(tester);
    await tester.tap(find.text('+ Weiteren Kassenschnitt hinzufügen'));
    await warte(tester);
    expect(find.text('TID 12345678'), findsOneWidget);
  }

  testWidgets('Summe weicht ab: Meldung im Popup, kein grüner Haken',
      (WidgetTester tester) async {
    await scanneMitVisa(tester, 1200);
    expect(
      find.textContaining('Die Kartenarten ergeben zusammen 62,00 €, '
          'laut Beleg sind es 70,00 €.'),
      findsOneWidget,
    );

    await uebernehmenUndZweiterBeleg(tester);
    expect(find.byIcon(Icons.check_circle), findsNothing);
  });

  testWidgets('Summe stimmt: keine Meldung, grüner Haken',
      (WidgetTester tester) async {
    await scanneMitVisa(tester, 2000);
    expect(find.textContaining('ergeben zusammen'), findsNothing);

    await uebernehmenUndZweiterBeleg(tester);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
  });

  testWidgets('Summe stimmt, aber unbekannte Kartenart nicht ausgewählt: '
      'kein grüner Haken (Run 534)', (WidgetTester tester) async {
    zweiteArt = 'Amex';
    await scanneMitVisa(tester, 2000);
    expect(find.text('Unbekannte Kartenart „Amex“'), findsOneWidget);

    await uebernehmenUndZweiterBeleg(tester);
    expect(find.byIcon(Icons.check_circle), findsNothing);
  });
}
