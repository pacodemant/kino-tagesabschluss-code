import 'package:kino_bar_app/config/app_variante.dart';
import 'package:kino_bar_app/config/feature_flags.dart';
import 'package:kino_bar_app/services/api_upload_service.dart';
import 'package:kino_bar_app/services/beleg_scan_service.dart';
import 'package:kino_bar_app/services/dev_modus.dart';
import 'package:kino_bar_app/services/terminal_ids_config_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Prüft, ob dieses Gerät für einen Standort fertig eingerichtet ist
/// (seit Run 511, Go-Live-Plan). Einzige Quelle für den Hinweis auf dem
/// Startmenü und die Einrichtungs-Checkliste. Liest nur, ändert nichts.
class GeraeteEinrichtung {
  const GeraeteEinrichtung._();

  // Texte nennen die Beschriftung in den Einstellungen, damit man weiß,
  // wo man nachbessern muss (Run 514).
  static const String versandAus = 'Schalter "Flurbocash-Anbindung" ist aus';
  static const String urlFehlt = 'Upload-URL fehlt';
  static const String apiKeyFehlt = 'API-Key fehlt';
  static const String locationIdFehlt = 'location_id fehlt';
  static const String tidsFehlen = 'TIDs fehlen';
  static const String belegScanFehlt = 'Anthropic API-Key (Belegscan) fehlt';
  // Run 514: Dev-Modus schreibt "testdaten" in den Kommentar an FC.
  static const String devModusAn = 'Dev-Modus (Auto-Fill) ist an';

  // Run 539 (Audit D1): Sonst sendet ein beim Go-Live übersehenes Handy
  // unbemerkt weiter in die Sandbox.
  static const String testbetriebAn =
      'Testbetrieb ist an, Abrechnungen gehen nicht ans echte Flurbocash';

  /// Was für [kinoId] auf diesem Gerät noch fehlt, in Einrichtungs-
  /// Reihenfolge. Leere Liste = fertig eingerichtet. In der Live-App gilt
  /// die Sandbox als Mangel, die Test-App sendet immer dorthin.
  static Future<List<String>> fehlendePunkte(String kinoId) async {
    final List<String> fehlend = <String>[];
    if (!await FeatureFlags.apiUploadAktiv()) fehlend.add(versandAus);

    final SharedPreferences speicher = await SharedPreferences.getInstance();
    final bool live = await ApiUploadService.ladeLiveModus(kinoId);
    if (!live && !AppVariante.istTestApp) fehlend.add(testbetriebAn);
    final String url =
        speicher.getString(ApiUploadService.uploadUrlPrefKey(live: live)) ??
            '';
    if (url.trim().isEmpty) fehlend.add(urlFehlt);

    // Gleiche Reihenfolge wie beim Senden: Key je Kino, sonst der alte
    // geräteweite Key (nur Sandbox).
    final String keyKino =
        speicher.getString(
          ApiUploadService.apiKeyPrefKey(kinoId, live: live),
        ) ??
        '';
    final String keyAlt =
        live ? '' : speicher.getString('api_upload_key') ?? '';
    if (keyKino.trim().isEmpty && keyAlt.trim().isEmpty) {
      fehlend.add(apiKeyFehlt);
    }

    if (await ApiUploadService.ladeLocationId(kinoId) == null) {
      fehlend.add(locationIdFehlt);
    }
    if ((await TerminalIdsConfigService.ladeTids(kinoId)).isEmpty) {
      fehlend.add(tidsFehlen);
    }
    if (!await BelegScanService.istEingerichtet()) {
      fehlend.add(belegScanFehlt);
    }
    if (await DevModus.istAktiv()) fehlend.add(devModusAn);
    return fehlend;
  }
}
