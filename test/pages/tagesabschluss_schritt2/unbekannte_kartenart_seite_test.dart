import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:http/http.dart' as http;
import 'package:intl/date_symbol_data_local.dart';
import 'package:kino_bar_app/models/beleg_scan_ergebnis.dart';
import 'package:kino_bar_app/pages/tagesabschluss_schritt2_seite.dart';
import 'package:kino_bar_app/pages/tagesabschluss_schritt3_seite.dart';
import 'package:kino_bar_app/services/beleg_scan_service.dart';
import 'package:kino_bar_app/services/zahlungsarten_config_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Run 529 auf der echten Schritt-2-Seite: Scan mit einer Kartenart, die
/// die App nicht kennt ("Amex"). Nach der Meldung "Bitte ... die Kartenart
/// auswählen" (Run 528) muss die Auswahlliste weiter gefüllt sein.
void main() {
  late Directory tempDir;
  TagesabschlussSchritt3Argumente? schritt3Argumente;

  setUpAll(() async {
    await initializeDateFormatting('de_DE');
    tempDir = Directory.systemTemp.createTempSync('hive_s2_unbekannt_');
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
                        <String, dynamic>{'art': 'VPAY', 'betrag_cent': 1200},
                        <String, dynamic>{'art': 'Amex', 'betrag_cent': 800},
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
    schritt3Argumente = null;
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

  Future<void> tippeWeiter(WidgetTester tester) async {
    await tester.tap(find.text('Übertrag auf Umschlag (3/4)'));
    await warte(tester);
  }

  final Finder auswahl = find.byType(DropdownButton<String?>);

  List<String?> optionen(WidgetTester tester) => tester
      .widget<DropdownButton<String?>>(auswahl)
      .items!
      .map((DropdownMenuItem<String?> i) => i.value)
      .toList();

  /// Betragsfeld in der Zeile von [widget] (Name oder Auswahlliste).
  Finder betragsfeldNeben(Finder widget) => find.descendant(
        of: find.ancestor(of: widget, matching: find.byType(Row)).first,
        matching: find.byType(TextField),
      );

  /// Seite öffnen, Soll-Werte füllen, Beleg scannen und übernehmen, dann
  /// ohne gewählte Kartenart auf "Übertrag auf Umschlag" tippen.
  Future<void> scanneUndTippeZuFrueh(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: TagesabschlussSchritt2Seite(
          kinoId: 'kino_unbekannt_${testNr++}',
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
        onGenerateRoute: (RouteSettings einstellungen) {
          schritt3Argumente =
              einstellungen.arguments as TagesabschlussSchritt3Argumente?;
          return MaterialPageRoute<void>(
            builder: (_) => const Text('Schritt 3 offen'),
          );
        },
      ),
    );
    await warte(tester);
    await tester.enterText(find.byType(TextField).at(1), '10000');
    await tester.enterText(find.byType(TextField).at(2), '10000');
    await tester.tap(find.byIcon(Icons.camera_alt_outlined).first);
    await warte(tester);
    expect(find.text('Unbekannte Kartenart „Amex“'), findsOneWidget);
    await tester.tap(find.text('übernehmen'));
    await warte(tester);

    await tippeWeiter(tester);
    expect(
      find.text('Bitte für 8,00 € die Kartenart auswählen '
          '(Terminal 12345678).'),
      findsOneWidget,
    );
    await tester.tap(find.text('Ändern'));
    await warte(tester);
  }

  Map<String, int?> gesendeteKartenarten() => <String, int?>{
        for (final ZahlungsartErgebnis z
            in schritt3Argumente!.zahlungsartenAufschluesselung!)
          z.art: z.betragCent,
      };

  testWidgets('Auswahl ist nach der Meldung noch möglich',
      (WidgetTester tester) async {
    await scanneUndTippeZuFrueh(tester);

    // Girocard und V Pay haben schon einen Betrag vom Beleg.
    expect(
      optionen(tester),
      <String>['SEPA Lastschrift', 'MasterCard', 'Visa', 'Maestro'],
    );

    await tester.tap(auswahl);
    await warte(tester);
    await tester.tap(find.text('Visa').last);
    await warte(tester);
    await tippeWeiter(tester);

    expect(find.text('Schritt 3 offen'), findsOneWidget);
    expect(gesendeteKartenarten(),
        <String, int>{'Visa': 800, 'Girocard': 5000, 'V Pay': 1200});
  });

  testWidgets('gewählte Kartenart bleibt in der Liste, wenn ihre Zeile '
      'danach einen Betrag bekommt', (WidgetTester tester) async {
    await scanneUndTippeZuFrueh(tester);
    await tester.tap(auswahl);
    await warte(tester);
    await tester.tap(find.text('Visa').last);
    await warte(tester);

    await tester.enterText(betragsfeldNeben(find.text('Visa').last), '100');
    await warte(tester);

    expect(tester.takeException(), isNull);
    expect(optionen(tester), contains('Visa'));
  });

  testWidgets('Betrag von Hand umgetragen, Feld neben "Kartenart?" geleert',
      (WidgetTester tester) async {
    await scanneUndTippeZuFrueh(tester);

    await tester.enterText(betragsfeldNeben(find.text('Visa')), '800');
    await tester.enterText(betragsfeldNeben(auswahl), '');
    await warte(tester);
    await tippeWeiter(tester);

    expect(find.text('Schritt 3 offen'), findsOneWidget);
    expect(gesendeteKartenarten(),
        <String, int>{'Girocard': 5000, 'V Pay': 1200, 'Visa': 800});
  });
}
