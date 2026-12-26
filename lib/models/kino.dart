class Kino {
  const Kino({
    required this.id,
    required this.name,
    required this.kuerzel,
    this.hatGetraenke = false,
    this.hatWechselgeld = false,
    this.hatBistro = false,
    this.maxAbrechnungenProTag = 1,
    this.anzahlTerminals = 4,
    this.fcLocationIdSandbox,
    this.fcLocationIdLive,
  });

  final String id;
  final String name;
  final String kuerzel;
  final bool hatGetraenke;
  final bool hatWechselgeld;
  /// Ob dieses Kino ein eigenes Bistro-SOLL in Schritt 2 der
  /// Tagesabrechnung hat (seit Run 424 zentral hier, vorher als
  /// `kinoId != 'kino_04'`-Vergleich an mehreren Stellen dupliziert).
  final bool hatBistro;
  final int maxAbrechnungenProTag;

  /// Anzahl Kartenterminals am Standort = Zeilen der Einstellungs-Kachel
  /// "TIDs" (Run 490, Stand Paco 2026-10-16). GO noch unklar -> 4. BT hat
  /// zwei (Paco 26.12.), die freien Zeilen bleiben als Reserve.
  /// Die TIDs selbst stehen nur in den Geräte-Einstellungen.
  final int anzahlTerminals;

  /// Flurbocash-location_id dieses Kinos in der Sandbox bzw. im
  /// Livesystem (Run 493). Die IDs sind in beiden Systemen verschieden
  /// und unabhängig von der App-internen [id]. Quelle: Yannick-Mails
  /// 16.06.2026 (Sandbox SB/AT/BT), 08.10.2026 (Sandbox GO/CO) und
  /// 23.12.2026 (Live, alle fünf; von Paco am 26.12. bestätigt, GO ist
  /// live 2, nicht 3). null = nicht bekannt -> nur per Override in den
  /// Einstellungen nutzbar.
  final int? fcLocationIdSandbox;
  final int? fcLocationIdLive;
}

class KinoRepository {
  static const List<Kino> kinos = <Kino>[
    Kino(id: 'kino_03', name: 'Atlantis',         kuerzel: 'AT', hatGetraenke: true, hatWechselgeld: true, hatBistro: true, anzahlTerminals: 1, fcLocationIdSandbox: 3, fcLocationIdLive: 3),
    Kino(id: 'kino_01', name: 'Schauburg',        kuerzel: 'SB', hatGetraenke: true, hatWechselgeld: true, hatBistro: true, anzahlTerminals: 3, fcLocationIdSandbox: 1, fcLocationIdLive: 1),
    Kino(id: 'kino_04', name: 'Cinema Ostertor',  kuerzel: 'CO', hatGetraenke: true, hatWechselgeld: true, anzahlTerminals: 1, fcLocationIdSandbox: 6, fcLocationIdLive: 5),
    Kino(id: 'kino_02', name: 'Gondel',           kuerzel: 'GO', hatBistro: true, fcLocationIdSandbox: 5, fcLocationIdLive: 2),
    Kino(id: 'kino_05', name: 'Bar Tabak',        kuerzel: 'BT', hatBistro: true, maxAbrechnungenProTag: 2, fcLocationIdSandbox: 4, fcLocationIdLive: 4),
  ];

  static Kino? nachId(String id) {
    for (final Kino kino in kinos) {
      if (kino.id == id) {
        return kino;
      }
    }
    return null;
  }
}
