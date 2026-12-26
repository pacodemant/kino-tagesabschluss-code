import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kino_bar_app/config/app_variante.dart';
import 'package:kino_bar_app/pages/einstellungen_seite.dart';
import 'package:kino_bar_app/services/admin_session.dart';
import 'package:kino_bar_app/services/api_upload_service.dart';
import 'package:kino_bar_app/services/system_anzeige.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Run 537: Test- und Live-Daten stehen beide in den Einstellungen, ein
/// Schalter wählt das System. Alle Werte sind erfunden.
void main() {
  tearDown(() {
    AdminSession.entsperrt = false;
    AppVariante.testUeberschreibung = null;
  });

  Future<SharedPreferences> oeffne(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 6000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(<String, Object>{
      'activeCinemaId': 'kino_01',
      'admin_status_halten_aktiv': true,
      'dev_api_upload_aktiv': true,
      'api_upload_url': 'https://test.example',
      'flurbocash_api_key_kino_01': 'key-test',
      'api_upload_url_live': 'https://live.example',
      'flurbocash_api_key_live_kino_01': 'key-live',
    });
    AdminSession.entsperrt = true;
    await tester.pumpWidget(const MaterialApp(home: EinstellungenSeite()));
    await tester.pumpAndSettle();
    return SharedPreferences.getInstance();
  }

  Finder feld(String system, String label) => find.descendant(
    of: find.byKey(ValueKey<String>('flurbocash_$system')),
    matching: find.widgetWithText(TextField, label),
  );

  String inhalt(WidgetTester tester, Finder f) =>
      tester.widget<TextField>(f).controller!.text;

  testWidgets('Beide Datensätze sichtbar, Umschalten ändert nur das System', (
    WidgetTester tester,
  ) async {
    await oeffne(tester);
    expect(find.text('Test-Daten (Sandbox) · aktiv'), findsOneWidget);
    expect(SystemAnzeige.testbetrieb.value, isTrue);

    await tester.tap(find.text('Live'));
    await tester.pumpAndSettle();

    expect(find.text('Live-Daten · aktiv'), findsOneWidget);
    expect(await ApiUploadService.ladeLiveModus('kino_01'), isTrue);
    expect(SystemAnzeige.testbetrieb.value, isFalse);
    expect(inhalt(tester, feld('test', 'Upload-URL')), 'https://test.example');
    expect(inhalt(tester, feld('test', 'API-Key')), 'key-test');
    expect(inhalt(tester, feld('live', 'Upload-URL')), 'https://live.example');
    expect(inhalt(tester, feld('live', 'API-Key')), 'key-live');

    await tester.tap(find.text('Test'));
    await tester.pumpAndSettle();
    expect(await ApiUploadService.ladeLiveModus('kino_01'), isFalse);
    expect(SystemAnzeige.testbetrieb.value, isTrue);
  });

  testWidgets('Dev-Modus färbt auch im Livesystem orange (Run 541)', (
    WidgetTester tester,
  ) async {
    final SharedPreferences s = await oeffne(tester);
    await tester.tap(find.text('Live'));
    await tester.pumpAndSettle();
    expect(SystemAnzeige.testbetrieb.value, isFalse);

    final Finder schalter = find.widgetWithText(
      SwitchListTile,
      'Dev-Modus (Auto-Fill)',
    );
    await tester.tap(schalter);
    await tester.pumpAndSettle();
    expect(SystemAnzeige.testbetrieb.value, isTrue);
    // Nur die Farbe: gesendet wird weiter ans Livesystem.
    expect(await ApiUploadService.ladeLiveModus('kino_01'), isTrue);

    await tester.tap(schalter);
    await tester.pumpAndSettle();
    expect(s.getBool('dev_modus_aktiv'), isFalse);
    expect(SystemAnzeige.testbetrieb.value, isFalse);
  });

  testWidgets('Eingabe bei Live lässt die Test-Daten unberührt', (
    WidgetTester tester,
  ) async {
    final SharedPreferences s = await oeffne(tester);
    await tester.enterText(feld('live', 'API-Key'), 'key-neu');
    await tester.enterText(feld('live', 'location_id'), '1');
    await tester.pumpAndSettle();

    expect(s.getString('flurbocash_api_key_live_kino_01'), 'key-neu');
    expect(s.getString('flurbocash_location_id_live_kino_01'), '1');
    expect(s.getString('flurbocash_api_key_kino_01'), 'key-test');
    expect(s.getString('flurbocash_location_id_kino_01'), isNull);
    expect(s.getString('api_upload_url_live'), 'https://live.example');
  });

  testWidgets('Test-App: Live ist gesperrt', (WidgetTester tester) async {
    AppVariante.testUeberschreibung = true;
    final SharedPreferences s = await oeffne(tester);
    await tester.tap(find.text('Live'));
    await tester.pumpAndSettle();
    expect(s.getBool(ApiUploadService.liveModusPrefKey('kino_01')), isNull);
    expect(find.textContaining('Das ist die Test-App'), findsOneWidget);
    expect(feld('live', 'API-Key'), findsOneWidget);
  });
}
