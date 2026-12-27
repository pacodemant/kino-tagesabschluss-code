import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kino_bar_app/pages/startmenue_seite.dart';
import 'package:kino_bar_app/pages/tagesabschluss_schritt3_seite.dart';
import 'package:kino_bar_app/pages/uebertrag_umschlag_seite.dart';
import 'package:kino_bar_app/pages/verlauf_seite.dart';
import 'package:kino_bar_app/services/neuer_tag_waechter.dart';

/// Run 543: Rückkehr in die App an einem neuen Abrechnungstag.
void main() {
  late DateTime jetzt;
  late NeuerTagWaechter waechter;
  final GlobalKey<NavigatorState> navKey = GlobalKey<NavigatorState>();

  Future<void> starte(WidgetTester tester, List<String> seiten) async {
    jetzt = DateTime(2026, 12, 26, 23);
    waechter = NeuerTagWaechter(jetzt: () => jetzt);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navKey,
        navigatorObservers: <NavigatorObserver>[waechter],
        initialRoute: StartmenueSeite.routenName,
        onGenerateInitialRoutes: (String name) => <Route<void>>[
          MaterialPageRoute<void>(
            settings: RouteSettings(name: name),
            builder: (_) => Scaffold(body: Text(name)),
          ),
        ],
        onGenerateRoute: (RouteSettings s) => MaterialPageRoute<void>(
          settings: s,
          builder: (_) => Scaffold(body: Text(s.name!)),
        ),
      ),
    );
    for (final String seite in seiten) {
      navKey.currentState!.pushNamed(seite);
      await tester.pumpAndSettle();
    }
  }

  Future<void> wegUndZurueck(
    WidgetTester tester, {
    required DateTime weg,
    required DateTime zurueck,
  }) async {
    jetzt = weg;
    waechter.didChangeAppLifecycleState(AppLifecycleState.inactive);
    waechter.didChangeAppLifecycleState(AppLifecycleState.hidden);
    jetzt = zurueck;
    waechter.didChangeAppLifecycleState(AppLifecycleState.inactive);
    waechter.didChangeAppLifecycleState(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  }

  final DateTime nachts = DateTime(2026, 12, 26, 23, 30);
  final DateTime naechsterTag = DateTime(2026, 12, 27, 14);

  for (final String seite in <String>[
    TagesabschlussSchritt3Seite.routenName,
    UebertragUmschlagSeite.routenName,
  ]) {
    testWidgets('$seite: am nächsten Tag ins Startmenü', (tester) async {
      await starte(tester, <String>[seite]);
      await wegUndZurueck(tester, weg: nachts, zurueck: naechsterTag);
      expect(find.text(StartmenueSeite.routenName), findsOneWidget);
      expect(navKey.currentState!.canPop(), isFalse);
    });
  }

  testWidgets('auch mit offenem Dialog darüber', (tester) async {
    await starte(tester, <String>[TagesabschlussSchritt3Seite.routenName]);
    showDialog<void>(
      context: navKey.currentContext!,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(title: Text('Dialog')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Dialog'), findsOneWidget);
    await wegUndZurueck(tester, weg: nachts, zurueck: naechsterTag);
    expect(find.text('Dialog'), findsNothing);
    expect(find.text(StartmenueSeite.routenName), findsOneWidget);
  });

  testWidgets('vor 5 Uhr bleibt die Seite stehen', (tester) async {
    await starte(tester, <String>[TagesabschlussSchritt3Seite.routenName]);
    await wegUndZurueck(
      tester,
      weg: nachts,
      zurueck: DateTime(2026, 12, 27, 4, 59),
    );
    expect(find.text(TagesabschlussSchritt3Seite.routenName), findsOneWidget);
  });

  testWidgets('kurz weg über 5 Uhr: bleibt, nach langer Pause Startmenü',
      (tester) async {
    await starte(tester, <String>[TagesabschlussSchritt3Seite.routenName]);
    await wegUndZurueck(
      tester,
      weg: DateTime(2026, 12, 27, 4, 58),
      zurueck: DateTime(2026, 12, 27, 5, 2),
    );
    expect(find.text(TagesabschlussSchritt3Seite.routenName), findsOneWidget);
    await wegUndZurueck(
      tester,
      weg: DateTime(2026, 12, 27, 5, 10),
      zurueck: naechsterTag,
    );
    expect(find.text(StartmenueSeite.routenName), findsOneWidget);
  });

  testWidgets('während des Sendens bleibt die Seite stehen', (tester) async {
    await starte(tester, <String>[TagesabschlussSchritt3Seite.routenName]);
    waechter.versandBegonnen();
    await wegUndZurueck(tester, weg: nachts, zurueck: naechsterTag);
    expect(find.text(TagesabschlussSchritt3Seite.routenName), findsOneWidget);
    waechter.versandBeendet();
    await wegUndZurueck(
      tester,
      weg: naechsterTag,
      zurueck: naechsterTag.add(const Duration(hours: 1)),
    );
    expect(find.text(StartmenueSeite.routenName), findsOneWidget);
  });

  testWidgets('andere Seiten (Verlauf) bleiben stehen', (tester) async {
    await starte(tester, <String>[VerlaufSeite.routenName]);
    await wegUndZurueck(tester, weg: nachts, zurueck: naechsterTag);
    expect(find.text(VerlaufSeite.routenName), findsOneWidget);
  });

  testWidgets('am neuen Tag begonnene Abrechnung bleibt stehen',
      (tester) async {
    await starte(tester, <String>[TagesabschlussSchritt3Seite.routenName]);
    navKey.currentState!.pop();
    await tester.pumpAndSettle();
    jetzt = naechsterTag;
    navKey.currentState!.pushNamed(TagesabschlussSchritt3Seite.routenName);
    await tester.pumpAndSettle();
    await wegUndZurueck(
      tester,
      weg: naechsterTag,
      zurueck: DateTime(2026, 12, 27, 22),
    );
    expect(find.text(TagesabschlussSchritt3Seite.routenName), findsOneWidget);
  });
}
