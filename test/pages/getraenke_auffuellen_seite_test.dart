import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:kino_bar_app/config/app_variante.dart';
import 'package:kino_bar_app/pages/getraenke_auffuellen_seite.dart';
import 'package:kino_bar_app/storage/lokaler_speicher.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _kino = 'kino_01';
final Finder _felder = find.byType(TextField);

Future<void> _starte(WidgetTester tester) async {
  await tester.pumpWidget(
    const MaterialApp(home: GetraenkeAuffuellenSeite(kinoId: _kino)),
  );
  await tester.pumpAndSettle();
  expect(_felder, findsNWidgets(3));
}

Future<void> _tippe(WidgetTester tester, Finder ziel) async {
  await tester.tap(ziel);
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _gibEin(WidgetTester tester, int zeile, String wert) async {
  await _tippe(tester, _felder.at(zeile));
  await tester.enterText(_felder.at(zeile), wert);
  await tester.pump();
}

TextField _feld(WidgetTester tester, int zeile) =>
    tester.widget<TextField>(_felder.at(zeile));

String _text(WidgetTester tester, int zeile) =>
    _feld(tester, zeile).controller!.text;

Future<List<dynamic>> _gespeichert() async =>
    (await LokalerSpeicher.ladeGetraenkeMengen(_kino))!['mengen']
        as List<dynamic>;

void main() {
  setUp(() async {
    const String liste = '["Cola","Fanta","Bier"]';
    SharedPreferences.setMockInitialValues(<String, Object>{
      'getraenke_$_kino': liste,
      'test_getraenke_$_kino': liste,
    });
    await Hive.openBox<dynamic>(
      AppVariante.box('box_getraenke_mengen'),
      bytes: Uint8List(0),
    );
  });
  tearDown(() async => Hive.close());

  testWidgets('Tastatur zu, Feld erneut antippen: alter Wert bleibt erhalten', (
    WidgetTester tester,
  ) async {
    await _starte(tester);
    await _gibEin(tester, 0, '12');
    tester.testTextInput.closeConnection();
    await tester.pump(const Duration(milliseconds: 400));

    await _tippe(tester, _felder.at(0));
    expect(_text(tester, 0), '');
    expect(_feld(tester, 0).decoration!.hintText, '12');
    // Gesamtzeile zählt den grauen Wert weiter mit.
    expect(find.text('12'), findsNWidgets(2));

    await _gibEin(tester, 1, '3');
    expect(_text(tester, 0), '12');
    expect(find.text('15'), findsOneWidget);
    expect(await _gespeichert(), <String>['12', '3', '']);
  });

  testWidgets('Neue Eingabe ersetzt den alten Wert, 0 löscht ihn', (
    WidgetTester tester,
  ) async {
    await _starte(tester);
    await _gibEin(tester, 0, '12');
    await _gibEin(tester, 1, '3');
    await _gibEin(tester, 0, '7');
    await _gibEin(tester, 1, '0');
    await _tippe(tester, _felder.at(2));

    expect(_text(tester, 0), '7');
    expect(_text(tester, 1), '0');
    expect(await _gespeichert(), <String>['7', '0', '']);
  });

  testWidgets('Eingabe wieder gelöscht: alter Wert bleibt gespeichert', (
    WidgetTester tester,
  ) async {
    await _starte(tester);
    await _gibEin(tester, 0, '12');
    await _gibEin(tester, 1, '3');
    await _gibEin(tester, 0, '5');
    await tester.enterText(_felder.at(0), '');
    await tester.pump();

    expect(await _gespeichert(), <String>['12', '3', '']);
  });

  testWidgets('"nur benötigte anzeigen" zeigt das angetippte Feld gefüllt', (
    WidgetTester tester,
  ) async {
    await _starte(tester);
    await _gibEin(tester, 0, '12');
    await _gibEin(tester, 1, '3');
    await _tippe(tester, _felder.at(0));
    await _tippe(tester, find.text('nur benötigte anzeigen'));

    expect(_felder, findsNWidgets(2));
    expect(_text(tester, 0), '12');
  });

  testWidgets('"Löschen" holt alte Werte nicht zurück', (
    WidgetTester tester,
  ) async {
    await _starte(tester);
    await _gibEin(tester, 0, '12');
    await _gibEin(tester, 1, '3');
    await _tippe(tester, _felder.at(0));
    await _tippe(tester, find.text('Löschen'));
    await _tippe(tester, _felder.at(2));

    expect(_text(tester, 0), '');
    expect(await _gespeichert(), <String>['', '', '']);
  });

  testWidgets('Langes Drücken zeigt keine Lupe und keinen wandernden Cursor', (
    WidgetTester tester,
  ) async {
    await _starte(tester);
    await _gibEin(tester, 0, '23');
    final TestGesture finger = await tester.startGesture(
      tester.getCenter(_felder.at(0)),
    );
    for (int i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }

    expect(find.byType(RawMagnifier), findsNothing);
    final EditableTextState eingabe = tester.state<EditableTextState>(
      find.byType(EditableText).first,
    );
    expect(eingabe.renderEditable.floatingCursorOn, isFalse);
    await finger.up();
    await tester.pumpAndSettle();
    expect(_text(tester, 0), '23');
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));
}
