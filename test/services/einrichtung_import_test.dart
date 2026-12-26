import 'package:flutter_test/flutter_test.dart';
import 'package:kino_bar_app/config/app_variante.dart';
import 'package:kino_bar_app/models/terminal_eintrag.dart';
import 'package:kino_bar_app/services/admin_pin.dart';
import 'package:kino_bar_app/services/api_upload_service.dart';
import 'package:kino_bar_app/services/einrichtung_import.dart';
import 'package:kino_bar_app/services/terminal_ids_config_service.dart';
import 'package:kino_bar_app/storage/lokaler_speicher.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Run 533: Einrichtungstext lesen, prüfen und speichern. Alle Werte hier
/// sind erfunden.
const String fcKey = 'fck_erfunden_0000000000000001';
const String antKey = 'sk-ant-erfunden-0000000000000002';

const List<String> vollerText = <String>[
  'KASSENABRECHNUNG EINRICHTUNG 1',
  'Standort: SB',
  'System: Sandbox',
  'Adresse: https://fc.example.test:666',
  'API-Key: $fcKey',
  'location_id: 1',
  'TID: 99000001 Nr. 2 KK',
  'TID: 99000002',
  'Wechselgeld: 1.400,00',
  'Anthropic-Key: $antKey',
  'WLAN-Name: Kasse Test: 1',
  'ENDE',
];

/// [vollerText], aber die Zeile mit [anfang] ersetzt (null = entfernt).
String mit(String anfang, String? ersatz) => <String>[
  for (final String z in vollerText)
    if (!z.startsWith(anfang)) z else ?ersatz,
].join('\n');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Matcher fehler(String teil) => throwsA(
    isA<EinrichtungFehler>().having(
      (EinrichtungFehler f) => f.meldung,
      'meldung',
      contains(teil),
    ),
  );

  group('lesen', () {
    test('vollständiger Text', () {
      final EinrichtungImport e = EinrichtungImport.lese(vollerText.join('\n'));
      expect(e.kino.id, 'kino_01');
      expect(e.live, isFalse);
      expect(e.url, 'https://fc.example.test:666');
      expect(e.apiKey, fcKey);
      expect(e.locationId, 1);
      expect(e.terminals.map((TerminalEintrag t) => t.tid), <String>[
        '99000001',
        '99000002',
      ]);
      expect(e.terminals.first.nummer, '2');
      expect(e.terminals.first.kinokasse, isTrue);
      expect(e.terminals.last.kinokasse, isFalse);
      expect(e.wechselgeldCent, 140000);
      expect(e.anthropicKey, antKey);
      expect(e.wlanName, 'Kasse Test: 1');
    });

    test('ohne WLAN-Name (Run 541)', () {
      expect(EinrichtungImport.lese(mit('WLAN-Name', null)).wlanName, isNull);
    });

    test('Windows-Zeilenenden, Leerzeilen und Einrückung stören nicht', () {
      final EinrichtungImport e = EinrichtungImport.lese(
        '\n  ${vollerText.join('\r\n\r\n   ')}  \r\n',
      );
      expect(e.apiKey, fcKey);
    });

    test('Wechselgeld ohne Tausenderpunkt', () {
      expect(
        EinrichtungImport.lese(
          mit('Wechselgeld', 'Wechselgeld: 400,00 €'),
        ).wechselgeldCent,
        40000,
      );
    });
  });

  group('wird abgelehnt', () {
    final Map<String, (String, String)> faelle = <String, (String, String)>{
      'leer': ('  \n ', 'kein Text'),
      'fremder Text': ('Hallo', 'kein Einrichtungstext'),
      'abgeschnitten': (mit('ENDE', null), 'unvollständig'),
      'ohne Standort': (mit('Standort', null), '"Standort" fehlt'),
      'unbekannter Standort': (mit('Standort', 'Standort: XY'), 'unbekannt'),
      'ohne System': (mit('System', null), '"System" fehlt'),
      'falsches System': (mit('System', 'System: Test'), '"System" muss'),
      'http statt https': (
        mit('Adresse', 'Adresse: http://fc.example.test'),
        '"Adresse"',
      ),
      'Adresse ohne Server': (mit('Adresse', 'Adresse: https://'), '"Adresse"'),
      'Keys vertauscht (API)': (
        mit('API-Key', 'API-Key: $antKey'),
        'Anthropic-Key statt',
      ),
      'Keys vertauscht (Anthropic)': (
        mit('Anthropic-Key', 'Anthropic-Key: $fcKey'),
        'sk-ant-',
      ),
      'Key mit Leerzeichen': (
        mit('API-Key', 'API-Key: fck_erfunden 0000000000000001'),
        '"API-Key" ist unvollständig',
      ),
      'Key zu kurz': (mit('API-Key', 'API-Key: fck_1'), 'unvollständig'),
      'location_id 0': (mit('location_id', 'location_id: 0'), 'location_id'),
      'location_id Text': (mit('location_id', 'location_id: eins'), 'location'),
      'TID mit 7 Ziffern': (mit('TID: 99000002', 'TID: 9900000'), '8 Ziffern'),
      'TID doppelt': (mit('TID: 99000002', 'TID: 99000001'), 'doppelt'),
      'zwei KK': (mit('TID: 99000002', 'TID: 99000002 KK'), 'Nur ein Terminal'),
      'fünf TIDs': (
        mit(
          'TID: 99000002',
          'TID: 99000002\nTID: 99000003\nTID: 99000004\nTID: 99000005',
        ),
        'mehr als 4',
      ),
      'Wechselgeld ohne Cent': (
        mit('Wechselgeld', 'Wechselgeld: 1400'),
        '"Wechselgeld"',
      ),
      'Wechselgeld zu hoch': (
        mit('Wechselgeld', 'Wechselgeld: 14000,00'),
        '"Wechselgeld"',
      ),
      'Angabe doppelt': (
        mit('location_id', 'location_id: 1\nlocation_id: 2'),
        'steht doppelt',
      ),
      'WLAN-Passwort gehört nicht hinein': (
        mit('WLAN-Name', 'WLAN-Passwort: geheim'),
        'nicht lesbar',
      ),
      'Angabe leer': (mit('Adresse', 'Adresse:'), 'ist leer'),
    };
    faelle.forEach((String name, (String, String) fall) {
      test(name, () {
        expect(() => EinrichtungImport.lese(fall.$1), fehler(fall.$2));
      });
    });

    test('umbrochener Key: Meldung nennt die Zeile, aber nicht den Inhalt', () {
      try {
        EinrichtungImport.lese(mit('API-Key', 'API-Key: $fcKey\ngeheimerRest'));
        fail('hätte abgelehnt werden müssen');
      } on EinrichtungFehler catch (f) {
        expect(f.meldung, contains('Zeile 6'));
        expect(f.meldung, isNot(contains('geheimerRest')));
      }
    });
  });

  group('übernehmen', () {
    test('schreibt alle Werte für den Standort aus dem Text', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await EinrichtungImport.lese(vollerText.join('\n')).uebernehmen();

      final SharedPreferences s = await SharedPreferences.getInstance();
      expect(s.getString('api_upload_url'), 'https://fc.example.test:666');
      expect(s.getString('api_upload_url_live'), isNull);
      expect(s.getString('flurbocash_api_key_kino_01'), fcKey);
      expect(s.getString('anthropic_api_key'), antKey);
      expect(await ApiUploadService.ladeLocationId('kino_01'), 1);
      expect(await ApiUploadService.ladeLiveModus('kino_01'), isFalse);
      expect(
        await LokalerSpeicher.ladeWechselgeldSollwertCent('kino_01'),
        140000,
      );
      expect(
        await TerminalIdsConfigService.ladeKinokasseTid('kino_01'),
        '99000001',
      );
      expect(s.getString(AdminPin.prefKey), isNull);
    });

    test('Live: eigene Adresse und location_id, Sandbox bleibt', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'api_upload_url': 'https://sandbox.example.test',
      });
      await EinrichtungImport.lese(
        mit('System', 'System: Live').replaceFirst(
          'location_id: 1',
          'location_id: 7',
        ),
      ).uebernehmen();

      final SharedPreferences s = await SharedPreferences.getInstance();
      expect(s.getString('api_upload_url'), 'https://sandbox.example.test');
      expect(s.getString('api_upload_url_live'), 'https://fc.example.test:666');
      expect(await ApiUploadService.ladeLiveModus('kino_01'), isTrue);
      expect(await ApiUploadService.ladeLocationId('kino_01'), 7);
      // Run 537: eigener Live-Key, der Sandbox-Key bleibt leer.
      expect(s.getString('flurbocash_api_key_live_kino_01'), fcKey);
      expect(s.getString('flurbocash_api_key_kino_01'), isNull);
    });

    test('Test-App speichert Live-Daten, schaltet aber nicht um (Run 537)',
        () async {
      AppVariante.testUeberschreibung = true;
      addTearDown(() => AppVariante.testUeberschreibung = null);
      SharedPreferences.setMockInitialValues(<String, Object>{});
      await EinrichtungImport.lese(mit('System', 'System: Live'))
          .uebernehmen();

      final SharedPreferences s = await SharedPreferences.getInstance();
      expect(s.getString('flurbocash_api_key_live_kino_01'), fcKey);
      expect(s.getBool(ApiUploadService.liveModusPrefKey('kino_01')), isNull);
    });

    test('location_id wie Standard entfernt einen alten Override', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'flurbocash_location_id_kino_01': '9',
      });
      await EinrichtungImport.lese(vollerText.join('\n')).uebernehmen();
      final SharedPreferences s = await SharedPreferences.getInstance();
      expect(s.getString('flurbocash_location_id_kino_01'), isNull);
      expect(await ApiUploadService.ladeLocationId('kino_01'), 1);
    });

    test('was nicht im Text steht, bleibt unverändert', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'api_upload_url': 'https://alt.example.test',
        'flurbocash_api_key_kino_01': 'alt',
        'anthropic_api_key': 'altAnt',
        'change_target_cents_kino_01': 12345,
        'flurbocash_location_id_kino_01': '9',
        'terminals_kino_01': '[{"tid":"99000009"}]',
      });
      await EinrichtungImport.lese(
        'KASSENABRECHNUNG EINRICHTUNG 1\nStandort: SB\nSystem: Sandbox\nENDE',
      ).uebernehmen();

      final SharedPreferences s = await SharedPreferences.getInstance();
      expect(s.getString('api_upload_url'), 'https://alt.example.test');
      expect(s.getString('flurbocash_api_key_kino_01'), 'alt');
      expect(s.getString('anthropic_api_key'), 'altAnt');
      expect(s.getInt('change_target_cents_kino_01'), 12345);
      expect(s.getString('flurbocash_location_id_kino_01'), '9');
      expect(await TerminalIdsConfigService.ladeTids('kino_01'), <String>[
        '99000009',
      ]);
    });

    test('Nr. und KK vom Gerät bleiben, wenn der Text sie nicht nennt',
        () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'terminals_kino_01':
            '[{"tid":"99000002","nummer":"5","kinokasse":true}]',
      });
      final EinrichtungImport ohneKk = EinrichtungImport.lese(
        mit('TID: 99000001', 'TID: 99000001'),
      );
      final List<TerminalEintrag> neu = await ohneKk.neueTerminals();
      expect(neu.last.nummer, '5');
      expect(neu.last.kinokasse, isTrue);

      // Nennt der Text ein KK-Terminal, gilt nur dieses.
      final List<TerminalEintrag> neuMitKk = await EinrichtungImport.lese(
        vollerText.join('\n'),
      ).neueTerminals();
      expect(neuMitKk.first.kinokasse, isTrue);
      expect(neuMitKk.last.kinokasse, isFalse);
      expect(neuMitKk.last.nummer, '5');
    });
  });
}
