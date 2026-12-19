import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kino_bar_app/models/beleg_scan_ergebnis.dart';
import 'package:kino_bar_app/widgets/beleg_scan_bestaetigen_dialog.dart';

/// Run 530: Das Scan-Popup rechnet die Kartenarten selbst nach, statt sich
/// auf den Hinweis der KI zu verlassen.
void main() {
  Future<void> oeffne(
    WidgetTester tester, {
    required List<int?> betraege,
    required int? gesamt,
    int? trinkgeld,
    String? kiHinweis,
  }) async {
    final BelegScanErgebnis ergebnis = BelegScanErgebnis(
      terminalId: '12345678',
      zahlungsarten: <ZahlungsartErgebnis>[
        for (final int? b in betraege)
          ZahlungsartErgebnis(art: 'Visa', betragCent: b),
      ],
      gesamtBetragCent: gesamt,
      trinkgeldCent: trinkgeld,
      hinweis: kiHinweis,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () => zeigeBelegScanBestaetigenDialog(
              context,
              ergebnis: ergebnis,
              zeilen: <BelegScanZeilenVorschau>[
                for (final int? b in betraege)
                  BelegScanZeilenVorschau(
                    name: 'Visa',
                    betragCent: b,
                    nichtLesbar: b == null,
                  ),
              ],
            ),
            child: const Text('öffnen'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('öffnen'));
    await tester.pumpAndSettle();
    expect(find.text('Scan-Ergebnis prüfen'), findsOneWidget);
  }

  final Finder abweichung = find.textContaining('ergeben zusammen');

  testWidgets('Abweichung wird gemeldet, auch wenn die KI nichts sagt',
      (WidgetTester tester) async {
    await oeffne(tester, betraege: <int?>[5000, 1200], gesamt: 7000);

    expect(
      find.textContaining('Die Kartenarten ergeben zusammen 62,00 €, '
          'laut Beleg sind es 70,00 €.'),
      findsOneWidget,
    );
  });

  testWidgets('Summe stimmt: kein Hinweis, auch nicht der falsche der KI',
      (WidgetTester tester) async {
    await oeffne(
      tester,
      betraege: <int?>[5000, 2000],
      gesamt: 7000,
      kiHinweis: 'Summe stimmt nicht überein',
    );

    expect(abweichung, findsNothing);
    expect(find.text('Summe stimmt nicht überein'), findsNothing);
  });

  testWidgets('Trinkgeld zählt nicht mit', (WidgetTester tester) async {
    await oeffne(
      tester,
      betraege: <int?>[7000],
      gesamt: 7000,
      trinkgeld: 500,
    );

    expect(abweichung, findsNothing);
  });

  testWidgets('unlesbarer Betrag oder unlesbare Gesamtsumme: keine '
      'Abweichung behaupten', (WidgetTester tester) async {
    await oeffne(tester, betraege: <int?>[5000, null], gesamt: 7000);
    expect(abweichung, findsNothing);

    await tester.tap(find.text('übernehmen'));
    await tester.pumpAndSettle();
    await oeffne(tester, betraege: <int?>[5000], gesamt: null);
    expect(abweichung, findsNothing);
  });
}
