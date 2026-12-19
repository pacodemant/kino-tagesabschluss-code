import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kino_bar_app/widgets/pin_eingabefeld.dart';

/// Run 531: Browser sollen im PIN-Feld kein gespeichertes Passwort
/// eintragen, und ein eingetragenes darf sich nicht selbst bestätigen.
void main() {
  late PinController controller;
  late List<String> fertig;

  Future<void> oeffne(WidgetTester tester) async {
    controller = PinController();
    fertig = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PinEingabefeld(controller: controller, onFertig: fertig.add),
        ),
      ),
    );
    await tester.pump();
  }

  Future<void> tippe(WidgetTester tester, String ziffern) async {
    for (final String z in ziffern.split('')) {
      await tester.enterText(find.byType(TextField), controller.text + z);
    }
    await tester.pump();
  }

  testWidgets('kein Passwortfeld für den Browser, Anzeige trotzdem verdeckt',
      (WidgetTester tester) async {
    await oeffne(tester);
    final Map<String, dynamic> konfig = tester.testTextInput.setClientArgs!;
    expect(konfig['obscureText'], isFalse);
    expect(konfig['autofill'], isNull);

    await tippe(tester, '123');
    final RenderEditable anzeige =
        tester.state<EditableTextState>(find.byType(EditableText))
            .renderEditable;
    expect(anzeige.text!.toPlainText(), '•••');
    expect(controller.text, '123');
  });

  testWidgets('vierte getippte Ziffer bestätigt', (WidgetTester tester) async {
    await oeffne(tester);
    await tippe(tester, '123');
    expect(fertig, isEmpty);
    await tippe(tester, '4');
    expect(fertig, <String>['1234']);
  });

  testWidgets('auf einmal eingetragener Wert bestätigt nicht und lässt sich '
      'ersetzen', (WidgetTester tester) async {
    await oeffne(tester);
    await tester.enterText(find.byType(TextField), 'geheim98765');
    expect(fertig, isEmpty);
    expect(controller.text, '9876');

    await tester.enterText(find.byType(TextField), '');
    await tippe(tester, '1234');
    expect(fertig, <String>['1234']);
  });
}
