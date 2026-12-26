import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kino_bar_app/pages/einstellungen/ui/einrichtung_einfuegen_dialog.dart';
import 'package:kino_bar_app/pages/einstellungen_seite.dart';
import 'package:kino_bar_app/services/admin_session.dart';
import 'package:kino_bar_app/services/api_upload_service.dart';
import 'package:kino_bar_app/services/terminal_ids_config_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Run 533: "Einrichtung einfügen" auf der Einstellungen-Seite. Alle Werte
/// sind erfunden.
const String fcKey = 'fck_erfunden_0000000000000001';
const String antKey = 'sk-ant-erfunden-0000000000000002';

String text({String standort = 'SB', String system = 'Sandbox'}) => '''
KASSENABRECHNUNG EINRICHTUNG 1
Standort: $standort
System: $system
Adresse: https://fc.example.test:666
API-Key: $fcKey
location_id: 1
TID: 99000001 KK
TID: 99000002
Wechselgeld: 1400,00
Anthropic-Key: $antKey
WLAN-Name: Kasse Test
ENDE''';

void main() {
  tearDown(() {
    AdminSession.entsperrt = false;
    qrFotoUeberschreibung = null;
  });

  final Finder dialogFeld = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.byType(TextField),
  );

  Future<void> oeffneDialog(
    WidgetTester tester, {
    Map<String, Object> weitere = const <String, Object>{},
  }) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'activeCinemaId': 'kino_01',
      'admin_status_halten_aktiv': true,
      'dev_api_upload_aktiv': true,
      'terminals_kino_01': '[{"tid":"99000009"}]',
      ...weitere,
    });
    AdminSession.entsperrt = true;
    await tester.pumpWidget(const MaterialApp(home: EinstellungenSeite()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TIDs'));
    await tester.pumpAndSettle();
    expect(find.text('99000009'), findsOneWidget);
    await tester.tap(find.text('Einrichtung einfügen'));
    await tester.pumpAndSettle();
  }

  Future<void> pruefe(WidgetTester tester, String eingabe) async {
    await tester.enterText(dialogFeld, eingabe);
    await tester.tap(find.text('Prüfen'));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'Einfügen, kontrollieren, übernehmen: Felder und TIDs zeigen die '
    'neuen Werte, Keys in der Kontrolle nur gekürzt',
    (WidgetTester tester) async {
      await oeffneDialog(tester);
      await pruefe(tester, text());

      expect(find.text('Werte kontrollieren'), findsOneWidget);
      expect(find.text('Schauburg (SB)'), findsOneWidget);
      expect(find.text('fck_erf…0001'), findsOneWidget);
      expect(find.text('sk-ant-…0002'), findsOneWidget);
      expect(find.text('Kasse Test'), findsOneWidget);
      expect(find.textContaining('99000001 · KK'), findsOneWidget);
      expect(find.textContaining('Achtung'), findsNothing);
      expect(find.textContaining(fcKey), findsNothing);
      // Vor dem Bestätigen ist nichts gespeichert.
      final SharedPreferences s = await SharedPreferences.getInstance();
      expect(s.getString('api_upload_url'), isNull);

      await tester.tap(find.text('Übernehmen'));
      await tester.pumpAndSettle();

      expect(s.getString('api_upload_url'), 'https://fc.example.test:666');
      expect(await TerminalIdsConfigService.ladeTids('kino_01'), <String>[
        '99000001',
        '99000002',
      ]);
      expect(
        find.textContaining('Einrichtung für Schauburg übernommen'),
        findsOneWidget,
      );
      // Angezeigte Felder sind neu geladen, sonst würde die nächste
      // Eingabe dort die alten Werte zurückschreiben.
      expect(
        find.text('https://fc.example.test:666', skipOffstage: false),
        findsOneWidget,
      );
      await tester.tap(find.text('TIDs'));
      await tester.pumpAndSettle();
      expect(find.text('99000001'), findsOneWidget);
      expect(find.text('99000009'), findsNothing);
    },
  );

  testWidgets('Abbrechen in der Kontrolle speichert nichts', (
    WidgetTester tester,
  ) async {
    await oeffneDialog(tester);
    await pruefe(tester, text());
    await tester.tap(find.text('Abbrechen'));
    await tester.pumpAndSettle();

    final SharedPreferences s = await SharedPreferences.getInstance();
    expect(s.getString('api_upload_url'), isNull);
    expect(s.getString('anthropic_api_key'), isNull);
    expect(find.text('99000009'), findsOneWidget);
  });

  testWidgets('Fehlerhafter Text bleibt stehen und zeigt den Grund', (
    WidgetTester tester,
  ) async {
    await oeffneDialog(tester);
    await pruefe(tester, text().replaceFirst('\nENDE', ''));
    expect(find.textContaining('unvollständig'), findsOneWidget);
    expect(find.text('Übernehmen'), findsNothing);
  });

  testWidgets('Warnt bei anderem Standort und beim Livesystem', (
    WidgetTester tester,
  ) async {
    await oeffneDialog(tester);
    await pruefe(tester, text(standort: 'AT', system: 'Live'));
    expect(
      find.textContaining('Der Text gilt für Atlantis'),
      findsOneWidget,
    );
    expect(find.textContaining('das echte Flurbocash'), findsOneWidget);
  });

  testWidgets('Warnt, wenn ein Sandbox-Text das Livesystem abschaltet '
      '(Run 534)', (WidgetTester tester) async {
    await oeffneDialog(
      tester,
      weitere: <String, Object>{
        ApiUploadService.liveModusPrefKey('kino_01'): true,
      },
    );
    await pruefe(tester, text());
    expect(
      find.textContaining('Schauburg sendet bisher ans Livesystem'),
      findsOneWidget,
    );
  });

  testWidgets('Ohne QR-Leser (native App, Safari) kein QR-Knopf (Run 535)', (
    WidgetTester tester,
  ) async {
    await oeffneDialog(tester);
    expect(find.text('QR-Code fotografieren'), findsNothing);
    expect(find.textContaining('hier einfügen'), findsOneWidget);
  });

  testWidgets('QR-Code fotografieren füllt den Text und prüft ihn sofort '
      '(Run 535)', (WidgetTester tester) async {
    qrFotoUeberschreibung = () async => (aufgenommen: true, text: text());
    await oeffneDialog(tester);
    await tester.tap(find.text('QR-Code fotografieren'));
    await tester.pumpAndSettle();
    expect(find.text('Werte kontrollieren'), findsOneWidget);
    expect(find.text('fck_erf…0001'), findsOneWidget);
    // Gespeichert wird weiter erst nach "Übernehmen".
    final SharedPreferences s = await SharedPreferences.getInstance();
    expect(s.getString('api_upload_url'), isNull);
  });

  testWidgets('Kein QR-Code im Foto: Hinweis, Eingabe bleibt offen '
      '(Run 535)', (WidgetTester tester) async {
    qrFotoUeberschreibung = () async => (aufgenommen: true, text: null);
    await oeffneDialog(tester);
    await tester.tap(find.text('QR-Code fotografieren'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kein QR-Code erkannt'), findsOneWidget);
    expect(find.text('Prüfen'), findsOneWidget);
  });

  testWidgets('Kamera abgebrochen: keine Meldung (Run 535)', (
    WidgetTester tester,
  ) async {
    qrFotoUeberschreibung = () async => (aufgenommen: false, text: null);
    await oeffneDialog(tester);
    await tester.tap(find.text('QR-Code fotografieren'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Kein QR-Code'), findsNothing);
    expect(find.text('Einrichtung einfügen'), findsWidgets);
  });
}
