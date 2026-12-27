import 'package:flutter/material.dart';
import 'package:kino_bar_app/pages/startmenue_seite.dart';
import 'package:kino_bar_app/pages/startpruefung_seite.dart';
import 'package:kino_bar_app/pages/stueckelung_vorschlag_seite.dart';
import 'package:kino_bar_app/pages/tagesabschluss_schritt1_seite.dart';
import 'package:kino_bar_app/pages/tagesabschluss_schritt2_seite.dart';
import 'package:kino_bar_app/pages/tagesabschluss_schritt3_seite.dart';
import 'package:kino_bar_app/pages/uebertrag_umschlag_seite.dart';
import 'package:kino_bar_app/utils/datums_helper.dart';

/// Run 543: Blieb die App auf einer Abrechnungsseite offen und beginnt ein
/// neuer Abrechnungstag (5 Uhr), geht es beim Zurückkehren ins Startmenü.
/// Vorher sah die nächste Schicht die Zahlen vom Vortag, bei Schritt 3
/// sogar unter dem heutigen Datum, und konnte sie noch einmal senden.
///
/// Verändert keine gespeicherten Daten, navigiert nur wie der Haus-Button.
class NeuerTagWaechter extends NavigatorObserver with WidgetsBindingObserver {
  NeuerTagWaechter({DateTime Function()? jetzt}) : _jetzt = jetzt ?? DateTime.now;

  /// Die eine Instanz der App. Muss dieselbe bleiben, wenn MeineApp neu
  /// gebaut wird, sonst ginge der gemerkte Stapel verloren.
  static final NeuerTagWaechter instanz = NeuerTagWaechter();

  /// Wer um 5 Uhr noch mitten in der Abrechnung steckt und nur kurz weg
  /// war (Bildschirm aus, Kamera), wird nicht herausgeworfen.
  static const Duration mindestAbwesenheit = Duration(minutes: 30);

  static const Set<String> _abrechnungsRouten = <String>{
    TagesabschlussSchritt1Seite.routenName,
    TagesabschlussSchritt2Seite.routenName,
    TagesabschlussSchritt3Seite.routenName,
    StueckelungVorschlagSeite.routenName,
    UebertragUmschlagSeite.routenName,
  };

  final DateTime Function() _jetzt;
  final List<Route<dynamic>> _stapel = <Route<dynamic>>[];

  /// Abrechnungstag, an dem die erste Abrechnungsseite im Stapel geöffnet
  /// wurde; null, solange keine offen ist.
  String? _geoeffnetAmTag;
  DateTime? _wegSeit;
  int _laufendeVersande = 0;

  /// Solange ein Versand läuft (inkl. Merken des Ergebnisses), bleibt die
  /// Seite stehen. Jeder Aufruf braucht genau ein [versandBeendet].
  void versandBegonnen() => _laufendeVersande++;
  void versandBeendet() => _laufendeVersande--;

  void starten() => WidgetsBinding.instance.addObserver(this);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _wegSeit ??= _jetzt();
      return;
    }
    final DateTime? wegSeit = _wegSeit;
    _wegSeit = null;
    if (wegSeit != null &&
        _jetzt().difference(wegSeit) >= mindestAbwesenheit) {
      _zumStartmenueWennNeuerTag();
    }
  }

  void _zumStartmenueWennNeuerTag() {
    final NavigatorState? nav = navigator;
    if (nav == null || _geoeffnetAmTag == null || _laufendeVersande > 0) {
      return;
    }
    if (_geoeffnetAmTag == DatumsHelper.logischesIsoDatum(jetzt: _jetzt())) {
      return;
    }
    if (_stapel.any(
      (Route<dynamic> r) => r.settings.name == StartmenueSeite.routenName,
    )) {
      nav.popUntil(ModalRoute.withName(StartmenueSeite.routenName));
    } else {
      nav.pushNamedAndRemoveUntil(
        StartpruefungSeite.routenName,
        (Route<dynamic> _) => false,
      );
    }
  }

  void _stapelGeaendert() {
    final bool offen = _stapel.any(
      (Route<dynamic> r) => _abrechnungsRouten.contains(r.settings.name),
    );
    _geoeffnetAmTag = offen
        ? _geoeffnetAmTag ?? DatumsHelper.logischesIsoDatum(jetzt: _jetzt())
        : null;
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stapel.add(route);
    _stapelGeaendert();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stapel.remove(route);
    _stapelGeaendert();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _stapel.remove(route);
    _stapelGeaendert();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final int index = oldRoute == null ? -1 : _stapel.indexOf(oldRoute);
    if (index >= 0) _stapel.removeAt(index);
    if (newRoute != null) {
      _stapel.insert(index >= 0 ? index : _stapel.length, newRoute);
    }
    _stapelGeaendert();
  }
}
