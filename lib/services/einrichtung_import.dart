import 'package:kino_bar_app/config/app_variante.dart';
import 'package:kino_bar_app/models/kino.dart';
import 'package:kino_bar_app/models/terminal_eintrag.dart';
import 'package:kino_bar_app/services/api_upload_service.dart';
import 'package:kino_bar_app/services/beleg_scan_service.dart';
import 'package:kino_bar_app/services/terminal_ids_config_service.dart';
import 'package:kino_bar_app/storage/lokaler_speicher.dart';
import 'package:kino_bar_app/utils/tid_eingabe.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Der eingefügte Text ist unbrauchbar. [meldung] ist für den Bildschirm
/// gedacht und enthält nie einen Key.
class EinrichtungFehler implements Exception {
  const EinrichtungFehler(this.meldung);

  final String meldung;

  @override
  String toString() => meldung;
}

/// Einrichtungsdaten eines Standorts aus einem eingefügten Textblock
/// (Run 533), damit Adresse, Keys und TIDs nicht abgetippt werden.
/// null bzw. leer = steht nicht im Text, der Wert auf dem Gerät bleibt.
/// Die Admin-PIN gehört bewusst nicht dazu.
///
/// Aufbau (eine Angabe je Zeile, Reihenfolge egal, TID mehrfach):
///
///     KASSENABRECHNUNG EINRICHTUNG 1
///     Standort: SB
///     System: Sandbox
///     Adresse: https://…
///     API-Key: …
///     location_id: 1
///     TID: 99000001 Nr. 1 KK
///     Wechselgeld: 1400,00
///     Anthropic-Key: sk-ant-…
///     WLAN-Name: …
///     ENDE
///
/// Der WLAN-Name (Run 541) wird nur angezeigt und nicht gespeichert:
/// Verbinden muss man das Handy von Hand. Das Passwort gehört nicht dazu.
class EinrichtungImport {
  const EinrichtungImport({
    required this.kino,
    required this.live,
    this.url,
    this.apiKey,
    this.locationId,
    this.terminals = const <TerminalEintrag>[],
    this.wechselgeldCent,
    this.anthropicKey,
    this.wlanName,
  });

  static const String kopfzeile = 'KASSENABRECHNUNG EINRICHTUNG 1';
  static const String endzeile = 'ENDE';

  /// Schutz vor einer verrutschten Kommastelle (höchster Sollwert
  /// derzeit 1.400 €).
  static const int maxWechselgeldCent = 1000000;

  final Kino kino;
  final bool live;
  final String? url;
  final String? apiKey;
  final int? locationId;
  final List<TerminalEintrag> terminals;
  final int? wechselgeldCent;
  final String? anthropicKey;
  final String? wlanName;

  /// Liest und prüft [text] vollständig. Wirft [EinrichtungFehler] beim
  /// ersten Problem; es gibt keine teilweise gelesenen Ergebnisse.
  static EinrichtungImport lese(String text) {
    final List<String> zeilen = text
        .split(RegExp(r'[\r\n]+'))
        .map((String z) => z.replaceAll('\u00A0', ' ').trim())
        .where((String z) => z.isNotEmpty)
        .toList();
    if (zeilen.isEmpty) {
      throw const EinrichtungFehler('Es ist kein Text eingefügt.');
    }
    if (zeilen.first != kopfzeile) {
      throw const EinrichtungFehler(
        'Das ist kein Einrichtungstext. Er muss mit '
        '"$kopfzeile" beginnen.',
      );
    }
    if (zeilen.last != endzeile) {
      throw const EinrichtungFehler(
        'Der Text ist unvollständig: Die letzte Zeile "$endzeile" fehlt.',
      );
    }

    final Map<String, String> werte = <String, String>{};
    final List<TerminalEintrag> terminals = <TerminalEintrag>[];
    for (int i = 1; i < zeilen.length - 1; i++) {
      final int trenner = zeilen[i].indexOf(':');
      final String feld =
          trenner < 0 ? '' : zeilen[i].substring(0, trenner).trim();
      final String wert =
          trenner < 0 ? '' : zeilen[i].substring(trenner + 1).trim();
      if (feld == 'TID') {
        terminals.add(_leseTerminal(wert));
        continue;
      }
      if (!_felder.contains(feld)) {
        // Zeileninhalt nicht zeigen, er könnte ein Key sein.
        throw EinrichtungFehler('Zeile ${i + 1} ist nicht lesbar.');
      }
      if (wert.isEmpty) throw EinrichtungFehler('"$feld" ist leer.');
      if (werte.containsKey(feld)) {
        throw EinrichtungFehler('"$feld" steht doppelt im Text.');
      }
      werte[feld] = wert;
    }

    return EinrichtungImport(
      kino: _leseKino(werte['Standort']),
      live: _leseSystem(werte['System']),
      url: _leseUrl(werte['Adresse']),
      apiKey: _leseApiKey(werte['API-Key']),
      locationId: _leseLocationId(werte['location_id']),
      terminals: _pruefeTerminals(terminals),
      wechselgeldCent: _leseWechselgeld(werte['Wechselgeld']),
      anthropicKey: _leseAnthropicKey(werte['Anthropic-Key']),
      wlanName: werte['WLAN-Name'],
    );
  }

  static const Set<String> _felder = <String>{
    'Standort',
    'System',
    'Adresse',
    'API-Key',
    'location_id',
    'Wechselgeld',
    'Anthropic-Key',
    'WLAN-Name',
  };

  static Kino _leseKino(String? wert) {
    if (wert == null) throw const EinrichtungFehler('"Standort" fehlt.');
    for (final Kino kino in KinoRepository.kinos) {
      if (kino.kuerzel == wert) return kino;
    }
    throw EinrichtungFehler('Standort "$wert" ist unbekannt.');
  }

  static bool _leseSystem(String? wert) => switch (wert) {
    'Live' => true,
    'Sandbox' => false,
    null => throw const EinrichtungFehler('"System" fehlt.'),
    _ => throw const EinrichtungFehler(
      '"System" muss "Sandbox" oder "Live" sein.',
    ),
  };

  static String? _leseUrl(String? wert) {
    if (wert == null) return null;
    final Uri? uri = Uri.tryParse(wert);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        wert.contains(RegExp(r'\s'))) {
      throw const EinrichtungFehler(
        '"Adresse" ist keine gültige https-Adresse.',
      );
    }
    return wert;
  }

  static String? _leseApiKey(String? wert) {
    if (wert == null) return null;
    if (wert.startsWith('sk-ant-')) {
      throw const EinrichtungFehler(
        'Bei "API-Key" steht der Anthropic-Key statt des Flurbocash-Keys.',
      );
    }
    return _pruefeKey('API-Key', wert);
  }

  static String? _leseAnthropicKey(String? wert) {
    if (wert == null) return null;
    if (!wert.startsWith('sk-ant-')) {
      throw const EinrichtungFehler(
        '"Anthropic-Key" muss mit "sk-ant-" beginnen.',
      );
    }
    return _pruefeKey('Anthropic-Key', wert);
  }

  static String _pruefeKey(String feld, String wert) {
    if (wert.length < 20 || !RegExp(r'^[A-Za-z0-9_\-]+$').hasMatch(wert)) {
      throw EinrichtungFehler(
        '"$feld" ist unvollständig oder enthält falsche Zeichen.',
      );
    }
    return wert;
  }

  static int? _leseLocationId(String? wert) {
    if (wert == null) return null;
    final int? id =
        RegExp(r'^\d{1,6}$').hasMatch(wert) ? int.parse(wert) : null;
    if (id == null || id < 1) {
      throw const EinrichtungFehler('"location_id" ist keine gültige Zahl.');
    }
    return id;
  }

  static int? _leseWechselgeld(String? wert) {
    if (wert == null) return null;
    // Cent-Stellen sind Pflicht, sonst wäre "1400" mehrdeutig.
    final RegExpMatch? treffer =
        RegExp(r'^(\d{1,7}|\d{1,3}(?:\.\d{3})+),(\d{2})(?: ?€)?$')
            .firstMatch(wert);
    final int cent = treffer == null
        ? 0
        : int.parse(treffer.group(1)!.replaceAll('.', '')) * 100 +
              int.parse(treffer.group(2)!);
    if (cent < 1 || cent > maxWechselgeldCent) {
      throw const EinrichtungFehler(
        '"Wechselgeld" ist kein gültiger Betrag (z. B. 1400,00).',
      );
    }
    return cent;
  }

  static TerminalEintrag _leseTerminal(String wert) {
    final RegExpMatch? treffer =
        RegExp(r'^(\d{8})(?: Nr\. ?(\d))?( KK)?$').firstMatch(wert);
    if (treffer == null) {
      throw const EinrichtungFehler(
        'Eine TID ist nicht lesbar. Sie braucht genau 8 Ziffern.',
      );
    }
    return TerminalEintrag(
      tid: treffer.group(1)!,
      nummer: treffer.group(2) ?? '',
      kinokasse: treffer.group(3) != null,
    );
  }

  static List<TerminalEintrag> _pruefeTerminals(List<TerminalEintrag> liste) {
    if (liste.length > TerminalIdsConfigService.maxTerminals) {
      throw const EinrichtungFehler(
        'Es sind mehr als ${TerminalIdsConfigService.maxTerminals} TIDs.',
      );
    }
    if (liste.map((TerminalEintrag t) => t.tid).toSet().length !=
        liste.length) {
      throw const EinrichtungFehler('Eine TID steht doppelt im Text.');
    }
    if (liste.where((TerminalEintrag t) => t.kinokasse).length > 1) {
      throw const EinrichtungFehler(
        'Nur ein Terminal darf mit KK markiert sein.',
      );
    }
    return liste;
  }

  /// Terminal-Liste, wie sie nach dem Übernehmen auf dem Gerät steht.
  /// Nr. und KK-Haken, die der Text nicht nennt, bleiben für dieselbe TID
  /// erhalten — die trägt Paco vor Ort nach. Leer = TIDs unverändert.
  Future<List<TerminalEintrag>> neueTerminals() async {
    if (terminals.isEmpty) return const <TerminalEintrag>[];
    final Map<String, TerminalEintrag> bisher = <String, TerminalEintrag>{
      for (final TerminalEintrag t
          in await TerminalIdsConfigService.ladeTerminals(kino.id))
        TidEingabe.bereinige(t.tid): t,
    };
    final bool kkImText = terminals.any((TerminalEintrag t) => t.kinokasse);
    return <TerminalEintrag>[
      for (final TerminalEintrag t in terminals)
        TerminalEintrag(
          tid: t.tid,
          nummer: t.nummer.isNotEmpty ? t.nummer : bisher[t.tid]?.nummer ?? '',
          kinokasse:
              kkImText ? t.kinokasse : bisher[t.tid]?.kinokasse ?? false,
        ),
    ];
  }

  /// Schreibt die Angaben auf das Gerät, unter denselben Speicher-Keys wie
  /// die einzelnen Felder der Einstellungen.
  Future<void> uebernehmen() async {
    final SharedPreferences speicher = await SharedPreferences.getInstance();
    final List<TerminalEintrag> terminalListe = await neueTerminals();

    if (url != null) {
      await speicher.setString(
        ApiUploadService.uploadUrlPrefKey(live: live),
        url!,
      );
    }
    if (apiKey != null) {
      await speicher.setString(
        ApiUploadService.apiKeyPrefKey(kino.id, live: live),
        apiKey!,
      );
    }
    if (locationId != null) {
      final String key =
          ApiUploadService.locationIdPrefKey(kino.id, live: live);
      // Entspricht die ID dem Standard der App, bleibt das Feld leer (wie
      // bei der Eingabe von Hand).
      if (locationId ==
          ApiUploadService.standardLocationId(kino, live: live)) {
        await speicher.remove(key);
      } else {
        await speicher.setString(key, '$locationId');
      }
    }
    if (terminalListe.isNotEmpty) {
      await TerminalIdsConfigService.speichereTerminals(
        kino.id,
        terminalListe,
      );
    }
    if (wechselgeldCent != null) {
      await LokalerSpeicher.speichereWechselgeldSollwertCent(
        kino.id,
        wechselgeldCent!,
      );
    }
    if (anthropicKey != null) {
      await speicher.setString(
        BelegScanService.anthropicKeyPrefKey,
        anthropicKey!,
      );
    }
    // Run 537: Die Test-App speichert Live-Werte nur, sie bleibt auf Test.
    if (live && AppVariante.istTestApp) return;
    // Zuletzt umschalten: Bricht vorher etwas ab, zeigt das Gerät nicht
    // schon auf das neue System.
    await ApiUploadService.speichereLiveModus(kino.id, live);
  }
}
