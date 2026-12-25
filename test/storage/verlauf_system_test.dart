import 'dart:io';

import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:kino_bar_app/domain/ungesendete_abrechnungen.dart';
import 'package:kino_bar_app/models/tagesabschluss_final.dart';
import 'package:kino_bar_app/services/api_upload_service.dart';
import 'package:kino_bar_app/storage/lokaler_speicher.dart';
import 'package:shared_preferences/shared_preferences.dart';

final DateTime _tag = DateUtils.dateOnly(DateTime.now());

TagesabschlussFinal _abschluss(DateTime createdAt) {
  return TagesabschlussFinal(
    kinoId: 'kino_01',
    kinoName: 'Test-Kino',
    datum: _tag,
    createdAt: createdAt,
    scheineCent: 0,
    loseMuenzenCent: 0,
    rollenCent: 0,
    umschlaegeCent: 0,
    kassenbestandGesamtCent: 0,
    wechselgeldSollwertCent: 0,
    barBestandAbzglWechselgeldCent: 0,
    kinoSollCent: 0,
    bistroSollCent: 0,
    ausgabenCent: 0,
    ecBelegeCent: const <int>[],
    ecUmsatzGesamtCent: 0,
    gesamtSollCent: 0,
    gesamtIstCent: 0,
    differenzGesamtCent: 0,
    differenzAnfangsbestandCent: 0,
  );
}

/// Run 539: Der Verlauf merkt sich je Eintrag Sandbox oder Livesystem, der
/// Sende-Status ist je System getrennt.
void main() {
  const String kino = 'kino_01';
  late Directory tempDir;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    tempDir = Directory.systemTemp.createTempSync('hive_system_');
    Hive.init(tempDir.path);
    await Hive.openBox('box_tagesabschluesse');
  });

  tearDown(() async {
    await Hive.deleteFromDisk();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Future<TagesabschlussFinal> einziger() async =>
      (await LokalerSpeicher.ladeFinaleTagesabschluesse(kino)).single;

  test('Eintrag bleibt nach dem Umschalten ein Test-Eintrag, neu '
      'gespeichert wird er live', () async {
    await LokalerSpeicher.speichereFinalenTagesabschluss(_abschluss(_tag));
    await ApiUploadService.speichereLiveModus(kino, true);
    expect((await einziger()).istTest, isTrue);

    await LokalerSpeicher.ersetzeFinalenTagesabschluss(_abschluss(_tag));
    expect((await einziger()).istTest, isFalse);
  });

  test('live gesendet macht aus dem Test-Eintrag einen echten', () async {
    await LokalerSpeicher.speichereFinalenTagesabschluss(_abschluss(_tag));
    await ApiUploadService.speichereLiveModus(kino, true);
    await LokalerSpeicher.markiereAlsGesendet(kino, _tag, DateTime.now());

    final TagesabschlussFinal eintrag = await einziger();
    expect(eintrag.istTest, isFalse);
    expect(eintrag.gesendetAm, isNotNull);
  });

  test('Haken und Warnung aus der Sandbox gelten live nicht', () async {
    await LokalerSpeicher.speichereSendeBestaetigung(
      kino,
      'sig',
      isoDatum: '2027-01-04',
      zeitpunkt: DateTime(2027, 1, 4, 23),
    );
    await LokalerSpeicher.markiereVersandNichtBestaetigt(
      kino,
      isoDatum: '2027-01-04',
    );
    await ApiUploadService.speichereLiveModus(kino, true);

    expect(await LokalerSpeicher.ladeSendeBestaetigung(kino), isNull);
    expect(await LokalerSpeicher.ladeSendeBestaetigungDatum(kino), isNull);
    expect(await LokalerSpeicher.ladeSendeBestaetigungZeit(kino), isNull);
    expect(await LokalerSpeicher.ladeVersandNichtBestaetigtDatum(kino), isNull);

    await ApiUploadService.speichereLiveModus(kino, false);
    expect(await LokalerSpeicher.ladeSendeBestaetigung(kino), 'sig');
  });

  test('Startmenü-Hinweis: live zählen ungesendete Test-Einträge nicht', () {
    final List<TagesabschlussFinal> verlauf = <TagesabschlussFinal>[
      _abschluss(_tag),
    ];
    final DateTime morgen = _tag.add(const Duration(days: 1, hours: 12));
    expect(
      UngesendeteAbrechnungen.fruehererTage(verlauf, jetzt: morgen),
      hasLength(1),
    );
    expect(
      UngesendeteAbrechnungen.fruehererTage(verlauf, live: true, jetzt: morgen),
      isEmpty,
    );
  });
}
