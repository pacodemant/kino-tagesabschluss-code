# Projektstand Kassenabrechnung

Stand: 28.12.2026 · Run 547a · gepflegt von Claude Code

Einstieg für jede Session. Oben die Lage auf einen Blick, darunter
die Details. Claude hält diese Datei nach jedem Schritt aktuell.

---

## ▶ Lage

- **Ziel:** Go-Live SB, AT, CO am **Montag, 4.1.2027** (mit Yannick
  vereinbart, siehe .dev/flurbocash stuff/fragen_yannick_nov3mi.md).
- **App:** für den Go-Live fertig (Phase 1, Runs 508–514). Es fehlen
  nur Dinge von außen: Live-Zugangsdaten + Server von Yannick, Handys
  für AT/CO.
- **Test-App:** pacodemant.github.io/kino-tagesabschluss/test/
  Jeder Push auf master baut nur sie (eigener Speicher, orange, immer
  Sandbox).
- **Live-App vorerst:** pacodemant.github.io/kino-tagesabschluss/
  Aus Branch "live" (Start: Run 524f2). Freigeben nur
  nach AGENTS.md „Live-Freigabe" (erst Pacos Testergebnis, dann „live
  freigeben NNN"; ein "go" reicht nie): live auf den getesteten Commit
  vorrücken, pushen, dann
  `gh workflow run deploy.yml --ref master`.

## ▶ Fahrplan bis zum Go-Live (mit Paco 10.12.)

Kritischer Pfad: Yannicks Live-Daten + Server -> Release auf seinem
Server (Ziel 28.12.) -> Handys umstellen. Ohne AT/CO-Handys startet
am 4.1. nur SB, AT/CO bleiben auf Papier, bis die Handys da sind
(Entscheidung bis ca. 30.12.; die Test-App kann nur in die Sandbox).

- **bis 13.12.:** Paco testet Runs 525–533 (möglichst auch auf dem
  SB-Android), dann "push". Paco fragt Schulungstermine AT/CO an.
  Claude: Entwurf Bedienungsanleitung (.dev/bedienungsanleitung.md).
- **14.–20.12.:** Anleitung fertig (Screenshots per Playwright, A4,
  gleicher Text in die In-App-Hilfe = Code-Run, braucht "go").
  18.12. Frist Yannick; ohne Antwort am Mo 21.12. anrufen und
  zusätzlich klären: (a) A2 "erst archivieren, dann speichern"
  umgesetzt? (b) Wer prüft in der 1. Woche jeden Morgen in FC, ob
  je Standort genau eine Abrechnung für den Vortag da ist? (c) 7.3
  Ansprechpartner vor Ort, Rundmail, Mello abgestimmt? (d) 2.9
  Trinkgeld per Karte: Regel für die MA (CO weist es anders aus als
  AT). Erste Schulungen möglich.
- **21.–27.12.:** Release-Build neue Adresse + QR-Code (V3, "go"),
  Browser-Test CORS von der neuen Adresse (D1 erledigt, Run 539).
- **28.12.–3.1.:** SB-Handy umstellen (tagsüber, Checkliste), AT/CO
  einrichten sobald da (vor Ort: TID, KK-Haken, Wechselgeld-Soll,
  Getränkeliste). Anleitung ausgedruckt an alle drei Kassen.
  Letzte Schulungen spätestens 3.1.
- **Mo 4.1.:** erste echte Abrechnung, Papier parallel. Paco vor
  Ort in AT oder CO, sonst telefonisch erreichbar.
  **Di 5.1.:** mit Yannick in FC prüfen. 1. Woche täglich
  Morgenkontrolle, Papier bis eine Woche fehlerfrei.
- **Januar:** Pro -> Leseschlüssel -> Release geholt -> Repo privat;
  Kino-eigener Anthropic-Key.

**Persönliche Einweisung** (Paco macht die Schulung, 7.3):
3 Personen CO · 3 Personen AT (Namen und Termine nur lokal:
secrets/einweisung_namen.md). SB läuft
über Weitergabe, Mello nicht nötig. Am besten während einer echten
Abendschicht: MA rechnet selbst mit der App ab, Papier wie gewohnt,
auf Pacos Testhandy mit Test-App, Standort AT bzw. CO, Versand in
die Sandbox (Sandbox-IDs AT 3, CO 6 vorhanden). 30–45 Min: eine
Abrechnung komplett, einmal bewusst "manuell eingeben", danach
"was tun, wenn" (Senden klappt nicht, WLAN, vergessen, wen
anrufen). Anleitung dalassen. Die sechs sind danach Ansprechpersonen
für neue MA. Termine: Dienstpläne AT/CO nötig, Zeitraum ca. 15.12.
bis 3.1.

| Wer     | Standort | Termin | erledigt |
| ------- | -------- | ------ | -------- |
| CO 1    | CO       |        |          |
| CO 2    | CO       |        |          |
| CO 3    | CO       |        |          |
| AT 1    | AT       |        |          |
| AT 2    | AT       |        |          |
| AT 3    | AT       |        |          |

## ▶ Was ich von dir brauche

- **Test Run 546** (neu 27.12.): In der Test-App bei "Getränke
  auffüllen" ein gefülltes Feld antippen und ohne Eingabe weiter:
  Kommt der Wert zurück? Lupe weg?
- **Test Run 546a** (neu 27.12.): Lange auf ein Betragsfeld drücken:
  keine Lupe? "Weiter" auf ein gefülltes Feld: ersetzt die Eingabe den
  alten Betrag?
- **Bildschirmfoto Weiter-Leiste** (neu 27.12., iPhone, Test-App):
  Leiste fehlt bei offener Tastatur. Dazu: Safari oder Home-Bildschirm,
  welches Feld, passiert es auch in der Live-App?
- **Test Run 543** (neu 27.12.): In der Test-App abends "Übertrag auf
  Umschlag" offen lassen, am nächsten Tag öffnen: Startmenü da?
- **Android-Test Tastatur** (neu 17.12.): Auf dem SB-Handy in der
  GitHub-Version ein Feld einmal antippen und "Weiter" tippen.
  Geht die Tastatur jeweils sofort auf? (Hintergrund: Verlauf
  17.12., iPhone-Fehler.)
- **Bedienungsanleitung gegenlesen** (offen seit 10.12.):
  .dev/bedienungsanleitung.md. Ton, Inhalt, Lücken; dazu die
  offenen Fragen am Ende der Datei.
- **Schulungstermine AT/CO** (offen seit 10.12.): Dienstpläne
  besorgen, Termine in die Tabelle oben.
- **KK-Haken am SB-Handy prüfen** (offen seit 1.11.): Einstellungen
  > Admin > TIDs, der Haken muss bei der TID mit Endziffer VIER
  sitzen (nicht sieben).

1. **GitHub Pro abschließen** (entschieden 2.12.; entfällt, wenn die
   zwei Repos kommen, siehe unten).
   Spätestens bevor das Repo privat wird (Phase 3, Januar); vorher
   kostet es nur Geld. Danach in den Repo-Einstellungen prüfen, dass
   Pages weiterläuft (Claude prüft mit).
2. **Streichkandidaten** (siehe Pakete, unten): "streichen ok" oder
   sagen, welche bleiben sollen. Nicht eilig.
3. **Audit-Fixes auf dem iPhone testen** (Runs ab 525, lokal, nicht
   gepusht). Testschritte stehen im jeweiligen Bericht. Danach sagst
   du "push", und ich lade alles auf einmal hoch.

## ▶ Was ich als Nächstes mache

- **Version bei der Live-Stellung (Paco 26.12.):** springt auf 1.0.0,
  Run-Nummer in Klammern, z. B. "1.0.0(r540)". Dabei anpassen:
  AppVersion.text, AGENTS.md (Format), release.yml ("Version lesen"
  erwartet "Web App X · rNNN").
- **Zwei Repos (Paco hat am 26.12. zugestimmt):** Ablauf steht in
  .dev/zwei_repos_ablauf.md. Schritt 1 (26.12.) und Schritt 2 (Umschalten,
  27.12., Run 545) sind ausgeführt: Code in kino-tagesabschluss-code,
  fertige App + Releases in kino-tagesabschluss. Schlüssel gilt bis
  26.12.2027 (Erinnerung 12.12.2027 im Apple-Kalender). Offen: Paco
  prüft beide Apps am Handy, dann Schritt 3 (Code privat, eigenes "go").
  Umstellen vor dem ersten Release für Yannicks Server.
  Code in ein privates Repo, zweites öffentliches Repo nur
  mit fertiger App (Pages) und ZIP-Releases, unter dem alten Namen
  kino-tagesabschluss, damit alle Links bleiben. Kein Pro, kein
  Leseschlüssel für Yannick nötig. Vorher Ablauf mit Paco durchgehen
  und "go" holen: Test- und Live-Link sind beim Umstellen kurz offline,
  nicht während einer Schicht. deploy.yml/release.yml müssen dann ins
  andere Repo veröffentlichen (Zugriffsschlüssel, Paco legt ihn an).
- Fahrplan oben abarbeiten; jetzt: Anleitung nach deinem
  Gegenlesen fertig machen (Screenshots).
- Paket V4: A3, A6, A1, B1 fertig (lokal). Wartet auf Pacos
  iPhone-Test, dann Push. Danach die übrigen Funde; D1 kurz vor dem
  Go-Live.
- Bei jedem Session-Start: Yannick-Mail und Build prüfen.

## ▶ Wir warten auf

- Yannick, Antwort auf Pacos Mail vom 26.12. (Wortlaut:
  .dev/flurbocash stuff/mail_yannick_2026-12-26.md):
  - Live-URL von Flurbocash
  - CORS für kassenabrechnung.c137-prime.de. Die Mail nennt nicht
    ausdrücklich Sandbox UND live; bei der Antwort nachsehen, für den
    Testversand vor dem Start brauchen wir auch die Sandbox.
  - WLAN-Namen + Passwörter AT, CO, GO, BT und ob Server und FC (live)
    von dort erreichbar sind
  - Server kassenabrechnung.c137-prime.de, no-cache, Updates sofort?
  - Termin der neuen Smartphones (AT, CO, evtl. SB)
  - Start 11.1. statt 4.1.? (bis zur Antwort gilt der 4.1.)
  - Gab es Fragen/Probleme mit den Sandbox-Daten?
- Noch nicht gefragt: gemeinsame Prüfung in FC am Tag nach dem Start
  (5.1. bzw. 12.1.).

## ▶ Weitere offene Fäden (nicht App-Code)

- **Angebot ans Kino** (Vergütung/Lizenz): offen seit 3.11. Grundlagen
  in .dev/verkauf/ und fragen_yannick.md 6.x, teils widersprüchlich.
  Braucht eine eigene Sitzung mit dir; kein Termin.

## ▶ Pakete (nächste Runs nach dem Go-Live)

TODO.md ist am 1.12. gegen Code und Git geprüft worden (Run 515b):
19 Punkte waren erledigt oder überholt und stehen jetzt in
TODO_ERLEDIGT.md, 64 sind offen. Die offenen sind hier zu Paketen
gebündelt (1 Paket = meist 1 Run). Titel in "…" = Punkt in TODO.md.

### Vor dem Go-Live

- **V1 Sendestatus-Lücken** – ERLEDIGT Run 523 (Details: CHANGELOG).
- **V2 Belegscan-Key + Admin-PIN aufs Handy** – ERLEDIGT Runs 516–524
  (Details: CHANGELOG).
- **V3 Umzug** (= Phase 3 unten): Release für die neue Adresse.
  Der QR-Code in der App ist seit Run 537b ganz entfernt.

- **V4 Audit-Fixes ohne Yannick** (Audit 4./5.12., Liste in
  .dev/audit_2026-12.md; Reihenfolge mit Paco 10.12. festgelegt):
  A3 ERLEDIGT Run 525 (Startmenü meldet ungesendete Vortage) · A6
  ERLEDIGT Run 526 (Verlauf-Senden nur mit Schalter, älter als 7
  Tage nur Admin) · A1 ERLEDIGT Run 527 (Zeitlimit bricht Upload
  wirklich ab, PUT 180 s) · B1 ERLEDIGT Run 528 (Kartenart-Abgleich,
  Summe schon bei "Weiter") · D1 ERLEDIGT Run 539 (Sandbox als
  Mangel). Danach die
  übrigen Funde (Paco 10.12.: "die verbleibenden danach"). C1 als
  Regel in die Kurzanleitung, Code-Fix vorher mit Paco besprechen.
  A2 wartet auf Yannick.

### Nach dem Go-Live (Vorschlag Reihenfolge)

- **N1 Sendestatus & Kommentar:** Vermerke im Kommentar bei
  Verbindungsabbruch, Offline-Hinweis Belegscan "manuell eingeben",
  Datumsprüfung im Scan-Popup, Audit B4 + C3.
- **N2 Robustheit Speicher:** Audit B1/B2/B3/B5, globale
  Fehlerbehandlung, toter Hive-Code Getränkeliste, try/catch
  Zahlungsarten.
- **N3 Verlauf:** JSON-Knopf, Unterkategorien klappbar, Kartenarten
  pro Beleg, Verlauf löschen (Dev), "Kommentar nach Öffnen von
  Schritt 3 im Verlauf?" (Fund Run 512). Dazu Audit C4 Aufbewahrung
  (braucht deine Entscheidung: wie lange bleiben Einträge?).
- **N4 Bar Tabak + Gondel:** zwei Startseiten-Buttons, 2-Settlement-
  Logik, Hinweis "2. Abrechnung Soll niedriger", Gondel-Abrechnung.
- **N5 Kino SOLL:** Getränke am Kino-Terminal, MA-Hinweis Schritt 2
  (Klärung mit Mello nötig).
- **N6 Technik:** Flutter-Version im GitHub-Build anheben, Tests für
  Seiten ohne Test (Audit G2), später Architektur (EC-Beleg-Klasse,
  Schritt-2-Logik auslagern).
- **Irgendwann:** Hilfe (Videos, Sprachen), Roadmap-Ideen, kleine
  Text-/Optik-Punkte.

### Streichkandidaten (deine Entscheidung, nicht eilig)

- "Duplikat-Button" – Zweck ist auch dir unklar.
- "Remote-Konfigurationsdashboard" + "Admin-Dashboard Kino-IT" –
  gegen die Linie "Konfiguration von Hand am Handy".
- "Abschluss-Export PDF/Teilen" – Daten gehen ohnehin an Flurbocash.
- "Echte TIDs in Kommentar und Tests" – erledigt sich durch das
  private Repo.
- "Android-Build: AGP zu alt" + "CocoaPods entfernen" – betreffen nur
  native Testbuilds, nicht die PWA.

## ▶ Verlauf (neueste oben)

- 28.12. Run 547a: "(KK)" im Kacheltitel des KK-Terminals (Umsätze),
  Pacos Test steht aus.
- 28.12. Einrichtung per QR-Code am iPhone von Paco getestet (SB,
  Test-App): klappt, danach drei EC-Belege. Vorher fehlten dort die TIDs.
- 28.12. Paco: unerklärliches Minus bei echter Abrechnung. Rechenweg in
  Live und Test gleich und korrekt (20.000 Fälle nachgerechnet). Ursache
  offen, Zahlen von Paco stehen aus.
- 27.12. Run 547 von Paco getestet: keine Vergrößerung mehr. Neu
  gemeldet: Weiter-Leiste verschwindet, wenn die Tastatur aufgeht.
  Im Simulator (iOS 27.2, Safari) nicht nachstellbar, auch nicht mit
  Tastatur erst beim zweiten Tippen. Ursache offen.
- 27.12. Pacos Fund (Test-App, iPhone): Ansicht bleibt vergrößert bis
  zum Neustart. Wahrscheinlich Flutter #196959: Seit 3.47 zoomt Safari
  bei Feldern unter 16 px Schrift (unsere Betragsfelder: 15), wenn man
  ein schon aktives Feld antippt; zurückzoomen sperrt Flutter. Behoben
  auf master (198272), nicht in 3.50.4. Live-App (3.44.0) hat die alte
  Zoom-Sperre noch. Run 547: Sperre in web/index.html (Pacos go),
  Pacos Test steht aus. Muss vor der Umstellung der Live-App auf
  3.50.x mit in den Branch live.
- 27.12. Run 546a: Lupe auch in den Zahlenfeldern der Abrechnung aus.
- 27.12. Diagnose Getränke auffüllen (Pacos Fund, iPhone, Test-App):
  Wert weg = unser Code (Seite leert das Feld bei jedem Fokus, ohne den
  alten Wert zurückzuholen), im Widget-Test auch im Android-Modus
  nachgestellt. Lupe + versetzter Cursor = Flutters Verhalten beim langen
  Drücken auf iOS. Behoben mit Run 546, Pacos Test steht aus. Flutter
  #197795 weiter offen (Korrektur 199149 in Prüfung).
- 27.12. Run 545: Zwei Repos, Schritt 2: umgeschaltet (Pacos go). Die
  Live-App bleibt auf Run 524f2, nur der Speicherort ist neu.
- 27.12. Run 544: Neue Regel „Live-Freigabe" in AGENTS.md. Anlass: Die
  iOS-App bot nach Run 543 einen Button „Go, Run 543 auf die Live-App
  freigeben" an, noch vor dem Test.
- 27.12. Run 543 (Pacos Fund in der Schauburg): Blieb die App auf einer
  Abrechnungsseite offen, geht sie am nächsten Tag ins Startmenü. In der
  Test-App, Pacos Test steht aus.
- 26.12. Run 542: Zwei Repos, Schritt 1: öffentliches Repo
  kino-tagesabschluss-neu angelegt, Bauabläufe angepasst. Schlüssel
  hinterlegt, Bau erfolgreich, Hauptdateien auf beiden Seiten gleich.
- 26.12. Run 541d: Ablauf für die zwei GitHub-Repos aufgeschrieben
  (.dev/zwei_repos_ablauf.md). Noch nichts umgestellt.
- 26.12. Paco hat die neue Mail an Yannick geschickt (14:43).
- 26.12. Run 541b: Paco: Geräte-Nr. vorerst egal, außer Yannick sagt
  etwas anderes. "Schauburg-AP" ist nur für die SB sicher, die anderen
  WLAN-Namen kennt Paco nicht -> Frage in der neuen Mail an Yannick.
  Dort auch Start 11.1. statt 4.1. (Pacos Wunsch vom 4.12.), bis zur
  Antwort gilt der Fahrplan mit dem 4.1.
- 26.12. Run 541a: Einrichtungstexte können die Geräte-Nr. enthalten
  (Paco: soll automatisch kommen). Die Nummern selbst fehlen noch. BT
  hat zwei Terminals (Paco), vier Zeilen in der App bleiben.
- 26.12. Run 541 ("go 541 mit WLAN-Name"): Live-IDs aller Standorte in
  der App, orange auch bei Dev-Modus, Zeile "WLAN-Name" in den
  Einrichtungstexten (nur Anzeige). Geprüft: Test- und Live-Daten sind
  in beiden Apps eintragbar, Live bleibt in der Test-App gesperrt.
  Offen: Pacos Test. WLAN-Name steht erst bei SB in
  secrets/einrichtungsdaten.md, bei AT/CO/GO/BT "fehlt noch"; am 17.12.
  hieß es, "Schauburg-AP" gelte überall (überholt, siehe 541b).
- 26.12. Einrichtungsdaten zusammengeführt, Texte + QR-Codes für alle
  fünf Standorte (Sandbox) neu erzeugt. Live-IDs bestätigt (Paco):
  SB 1, GO 2, AT 3, BT 4, CO 5; kino.dart hat für GO noch 3 und für
  SB/AT/BT keine (Vorschlag Run 541). WLAN-Frage an Yannick erledigt.
  Kino-Anthropic-Key von Paco im AT ausprobiert. Achtung beim
  Privatmachen des Repos: GitHub nimmt die Pages-Seite dabei offline,
  sie muss danach (mit Pro) neu veröffentlicht werden.
- 26.12. Run 540: Test-App mit Flutter 3.50.1. Paco meldete (r524f2,
  iPhone): nach einer Weile reagiert nichts mehr, Lupe bleibt stehen =
  Flutter-Fehler #188781 (nur iOS 27). Offen: Pacos iPhone-Test, dazu
  eine komplette Abrechnung auf Android vor der Live-Freigabe. Bei der
  Freigabe auch deploy.yml für die Live-App auf 3.50.1 stellen.
  fragen_yannick*.md aus dem Repo genommen (Persönliches), liegen nur
  noch lokal; alte Fassungen bleiben in der Historie, bis das Repo
  privat ist.
- 25.12. spät: Run 538 (release.yml, Probelauf auf GitHub erfolgreich,
  NICHTS veröffentlicht) und Run 539 (Verlauf trennt Test/Live, Warnung
  bei Testbetrieb in der Live-App, Audit D1 erledigt). Nur in der
  Test-App. Nächste Schritte nach Pacos Test und "live freigeben":
  Branch live vorrücken, deploy.yml starten, dann Release mit
  `gh workflow run release.yml -f quelle=live -f veroeffentlichen=true`.
- 25.12. abends: Runs 537a (oranges App-Symbol der Test-App) und 537b
  (QR-Code aus der App entfernt). Einrichtungstexte + QR-Codes
  SB/AT/CO Sandbox mit dem Kino-Anthropic-Key neu erzeugt (vorher noch
  Pacos Key); Live-Texte erst möglich, wenn die Live-URL da ist.
  Funde: (1) Sandbox gibt kassenabrechnung.c137-prime.de per CORS noch
  nicht frei (geprüft per OPTIONS), Port 443 dort antwortet nicht.
  (2) Verlaufseinträge merken sich nicht, ob sie in der Sandbox oder
  live entstanden sind: Test-Einträge der letzten 7 Tage lassen sich
  nach dem Umschalten live senden. Behoben in Run 539.
- 25.12. Runs 536, 532, 537 ("go"): eigener Test-Link, Key-Felder keine
  Passwortfelder, Umschalter Test/Live mit getrennten Daten, orange im
  Testbetrieb. 467 Tests grün, in Chrome geprüft. Gepusht (mit 525-535),
  Live-Link bleibt auf Run 524f2. Offen: Pacos Test am Smartphone,
  danach Live freigeben und Run 538 (Release für Yannick). Bekannt:
  Eine in der Sandbox gesendete Abrechnung steht nach dem Umschalten
  auf Live weiter als "gesendet" im Verlauf.
- 25.12. Mail von Yannick (23.12.): Live-API-Keys und Live-IDs für alle
  fünf Standorte + Anthropic-Key des Kinos, eingetragen in
  secrets/einrichtungsdaten.md. Keine Tests im Livesystem, nur echte
  Abrechnungen. Widerspruch: am 8.10. nannte er GO = Live 3, jetzt
  AT = 3 und GO = 2; kino.dart hat für GO noch 3. Er bittet um die
  letzte Mail (4.12.), hat sie verlegt. Live-URL fehlt weiter.
- 25.12. Paco: Pushes gehen künftig zuerst in eine Test-Version mit
  eigenem Link, der bisherige Link bleibt vorerst Live. Orange
  AppBar im Testbetrieb gewünscht. Umgesetzt in Runs 536/537.
- 25.12. Paco fragt nach Test/Live-Trennung. Empfehlung Claude
  (Entscheidung offen): keine Ordner. Bis Go-Live Arbeitsversion lokal
  (Mac-Server/Chrome, native iPhone nur Zusatz), master erst nach
  Test pushen, weil die Standorte die GitHub-Pages-App nutzen. Ab
  Go-Live: master -> GitHub Pages = Test (Sandbox), GitHub-Release ->
  Yannicks Server = Live (wie 25.11. entschieden). backup-dez wird
  nicht mehr aktualisiert: Paco macht regelmäßige Mac-Backups (25.12.),
  löschen, sobald master wieder gepusht ist.
- 25.12. Run 535: Admin > "Einrichtung einfügen" > "QR-Code
  fotografieren" (BarcodeDetector, nur wo der Browser es kann: Chrome
  Android/Mac; iPhone + native App weiter nur Einfügen). Im echten
  Chrome mit erfundenem QR getestet (gerade, schief, ohne QR, fremder
  QR). Offen: Test auf echtem Android-Handy. 457 Tests grün.
- 25.12. Run 534 (Paco: "mach die Runs, ohne Hochzuladen"): A, B, C und
  http ^1.5.0 aus dem Review umgesetzt (Details unten beim 24.12.),
  453 Tests grün. Paco will die App künftig in Live- und Arbeitsversion
  teilen; bis das geklärt ist, nichts hochladen, auch nicht backup-dez.
- 24.12. Run 533a: native App als "Kasse native" (0.9.185, r533a) auf
  Pacos iPhone installiert (über die alte, Daten bleiben). Code-Review
  21.–23.12.: keine harten Verstöße; Fix-Run 534 vorgeschlagen
  (Warnung Live->Sandbox, grüner Haken, Speicherfehler, http-Angabe),
  QR in der App lesen als Run 535 vorgeschlagen. Push weiter offen.
  Details für Run 534 (A, B, C, http erledigt am 25.12.):
  A grüner Haken: _erfolgreichGescannt
    (schritt2_ec_beleg_sub_kacheln.dart:188) kommt, obwohl eine
    unbekannte Kartenart noch nicht ausgewählt ist (ohneName-Sperre
    vs. _kartenSummePasst, tagesabschluss_schritt2_seite.dart
    ~1239–1298). Haken erst, wenn alle Kartenarten gewählt sind.
  B Einrichtungstext stellt das System immer um, rot gewarnt wird nur
    bei Live -> auch beim Wechsel Live->Sandbox warnen
    (einrichtung_einfuegen_dialog.dart).
  C uebernehmen() in _fuegeEinrichtungEin (einstellungen_seite.dart)
    ohne try/catch -> Fehlermeldung statt stillem Abbruch.
  http in pubspec.yaml ^1.2.0 -> ^1.5.0 (Abbruch erst ab 1.5.0).
  Später: D _preFillZahlungsartenFromScan (~2497) nimmt je Zeile nur
    den ersten Scan-Treffer. Pacos ausführlicher CO-Beleg ist laut
    KI-Prompt (beleg_scan_service.dart:78) kein Fall D, aber noch
    nicht mit echtem Scan getestet. Aufräumen: Summenlogik dreifach,
    Meldungstext doppelt.
  Run 535: QR-Foto in Einstellungen lesen per BarcodeDetector (kein
    neues Paket); Unterstützung Android-Chrome/iOS-Safari erst prüfen.
  Ungepusht: 22 Commits (Runs 525–533a). Branch backup-dez steht auf
  Run 528b7, die letzten 10 Commits sind nur lokal gesichert.
- 20.12. Run 533 ("go 533"): Admin > "Einrichtung einfügen". Textblock
  je Standort, erzeugt von scripts/einrichtungstexte.py nach
  secrets/einrichtung/ (Text + QR-Code, gitignored). Sandbox SB/AT/CO
  erzeugt; Live folgt, sobald Yannicks Werte in
  secrets/einrichtungsdaten.md stehen (Skript neu starten). In Chrome
  mit erfundenen Daten durchgespielt. Offen: QR-Weg auf einem echten
  Android, KK-Haken AT/CO (steht nicht in den Daten). Run 532 bleibt
  reserviert (Key-Felder keine Browser-Passwortfelder, wartet auf
  "go 532"). Lokaler Testserver zeigt jetzt r533.
- 20.12. Paco (iOS-Safari, lokaler Server): Handschrift Caveat in
  Schritt 3 fehlt evtl. In WebKit 26.6 und Chrome mit demselben Build
  da. Laut Server-Log hat das iPhone die Caveat-Dateien nie
  angefragt, wohl weil es zeitweise in einem anderen WLAN war (Paco). Nach
  WLAN-Wechsel und Neuladen war sie da, keine Code-Änderung.
- 20.12. Lokaler Web-Build (Run 531) von Claude in Chrome am Mac
  durchgespielt, mit nachgemachter KI-Antwort und vorgestellter Uhr im
  Testbrowser: 530 (Summe weicht ab), 528/529 (Amex auswählen), 525
  (Hinweis am Folgetag -> Verlaufsseite) und 526 (Sperre nach 8 Tagen)
  in Ordnung. Offen: echter Scan durch Paco am Abend (iOS-Safari),
  danach "push".
- 20.12. Übergabe an neue Session. Paco: native App (Run 531) auf dem
  iPhone lief offenbar perfekt; das ungewöhnliche Ergebnis vom 19.12.
  ist geklärt. Offen: Pacos "push" (Runs 525–531 nur lokal), "go 532"
  (Key-Felder keine Passwortfelder mehr), Commit der ios-Dateien
  (iOS 13 -> 15), Anruf Yannick Mo 21.12.
- 19.12. Native Release-App (Run 531) auf Pacos iPhone installiert,
  dafür "Schrauben" gelöscht (Paco-OK; Gratis-Konto: max. 3 Apps).
  Mit devicectl, nicht "flutter install" (das löscht die alte App
  samt Daten). Der Build hat ios/ geändert (Podfile, Podfile.lock,
  project.pbxproj: iOS 13 -> 15), nicht committet.
- 19.12. Run 530 ("go 530"): Scan-Popup rechnet die Kartenarten selbst
  nach, grüner Haken nur bei stimmender Summe. Lokal, nicht gepusht.
- 19.12. Admin-PIN in Chrome am Mac (Paco): Chrome trägt ein
  gespeichertes Passwort ins PIN-Feld ein; ab 4 Zeichen bestätigt der
  Dialog sofort, Korrigieren unmöglich. Umgehung: Passwort in Chrome
  löschen. Behoben in Run 531 ("go 531"), lokal, nicht gepusht; in
  Chrome durchgespielt (Start-PIN, eigene PIN, Admin offen). Offen:
  Die Key-Felder sind weiter Passwortfelder, gleiche Gefahr möglich.
- 19.12. Diagnose iPhone, Striche im 10-€-Feld (Screenshot Paco, kein
  Code geändert): Flutters "schwebender Cursor" nach langem Drücken,
  nur iOS (auch nativ). Im Test nachgestellt: kommt die Ziffer während
  oder direkt nach dem langen Drücken, springt der Cursor an den
  Anfang, aus 23 wird 32. Android-Modus im selben Test: 23. Offen:
  warum die Striche stehen bleiben; Pacos ungewöhnliches Ergebnis
  vom 19.12. (am 20.12. geklärt). Vorschlag: keine Code-Änderung.
- 19.12. Diagnose Belegscan-Summenprüfung (Paco-Frage, kein Code
  geändert): Das Scan-Popup rechnet nicht selbst nach, nur die KI
  meldet Abweichungen; grüner Haken der Unterkachel prüft die Summe
  nicht. Behoben in Run 530. Yannick: keine neue Mail
  seit 2.12., Frist 18.12. verstrichen -> Anruf Mo 21.12.
- 17.12. Run 529d ("go 529d"): Aufgeräumt: .tmp/MD.md, run_template,
  CONTRIBUTING.md, projektstruktur (Mai), audit_auftrag,
  claudeai_startprompt, README.md, Snapshot-Skripte + lokale
  Snapshot-Dateien gelöscht. Nicht angefasst: linux/windows/macos
  (nach dem Go-Live), Belegfotos (erledigt sich mit privatem Repo).
  Lokaler Test-Server: nach flutter clean neu bauen (Run 529c-Build).
- 17.12. Run 529c: Zugangsdaten-Datei heißt jetzt
  secrets/einrichtungsdaten.md (Paco). Admin-PIN 1929 bleibt, bis das
  Repo privat ist (Yannick & Co. kennen sie, Paco).
- 17.12. Run 529b ("go Doku-Run"): WLAN "Schauburg-AP" fest in
  fragen_yannick.md + Einrichtungs-Checkliste, PIN-Ablauf (Start-PIN,
  dann eigene) in der Checkliste, Verweise auf die neue
  Parameterdatei, config/kartenzahlungsanbieter.txt gelöscht (las die
  App nicht), .gitignore-Altzeile raus. Admin-PIN 1929 NICHT aus
  stand.md entfernt: steht ohnehin in CHANGELOG, PROJECT_CONTEXT,
  TODO_ERLEDIGT, Code-Kommentar und Test (alter Code-PIN seit Run
  287). Entfernen nur hier wäre wirkungslos.
- 17.12. Parameterliste geprüft (Fehler im BT-Key in Pacos Notiz:
  ein "b" zu viel). Alle Zugangsdaten und Parameter jetzt nur noch in
  secrets/einrichtungsdaten.md (lokal, gitignored);
  secrets/api_keys.txt und secrets/flurbocash_anbindung.json darin
  aufgegangen und gelöscht. WLAN an allen Standorten "Schauburg-AP"
  (Paco). Keine neue Yannick-Mail, Build 4.12. grün.

- 17.12. Run 529a: iPhone öffnet die Tastatur erst beim zweiten
  Tippen (auch nach "Weiter"); das Feld wird orange, die Tastatur
  kommt aber nicht. Ursache ist nicht unser Code, sondern der
  offene Flutter-Fehler flutter/flutter#197795 mit iOS 27 (Pacos
  iPhone: iOS 27.3, Safari-Tab, Update vor einigen Wochen). Belegt:
  Der Fehler tritt im GitHub-Build (Flutter 3.44.0), lokal (3.50.1)
  und in einer nackten Flutter-Mini-App auf. Auch Flutter master
  (10.12.) hat ihn noch, ein Upgrade hilft also nicht. Die Umgehung
  ensureSemantics() hilft nur ab 3.50 und nur beim ersten Tippen,
  daher verworfen. Zielsystem ist Android, deshalb Entscheidung:
  keine Code-Änderung, nur Android-Test durch Paco (offen). Beim
  nächsten Flutter-Upgrade prüfen, ob #197795 geschlossen ist.
- 14.12. Run 529 ("go 529"): Auswahlliste bei unbekannter Kartenart war
  nach der Meldung aus Run 528 leer, behoben (mit Test). Lokal, nicht
  gepusht. Webserver für den iPhone-Test läuft mit Run 529.
  Testweg für "älter als 7 Tage" (526) und den Hinweis auf Vortage
  (525): Datum am iPhone vorstellen, danach wieder automatisch.
- 14.12. KK-Terminal der SB festgelegt (Paco): TID mit Endziffer VIER.
  Belege vom 29.10. passen dazu: nur glatte Beträge, anderes
  Belegformat als die beiden Bistro-Terminals.
- 14.12. Run 528b8: Übergabe an neue Session.
  - Lokaler master auf die Historie ohne Namen umgestellt (gleich
    backup-dez bis Run 528b7). Push auf master weiter erst nach
    Pacos iPhone-Test und "push".
  - iPhone-Test lokal: `flutter build web --release
    --no-web-resources-cdn --base-href /`, dann in build/web
    `/usr/bin/python3 -m http.server 8080 --bind 0.0.0.0`. Adresse
    http://MacBook-Pro-von-Paco.local:8080 (Handy im selben Netz).
    `flutter clean` löscht build/web, danach neu bauen und starten.
  - Grenzen dort: Sandbox lässt nur pacodemant.github.io zu (CORS,
    am 14.12. geprüft), Senden schlägt also immer fehl. Daten je
    Adresse getrennt: PIN (Start-PIN 1234), Key, TIDs neu eintragen.
  - Testbar: 528 ganz, 526 nur die Sperre, 525 erst am Folgetag mit
    ungesendeter Abrechnung, 527 nicht.
  - Anleitung: Paco gestaltet Fassung A in Canva weiter (Ordner
    "Kassenapp"), Text-Quelle bleibt scripts/anleitung/.

- 14.12. Run 528b7: Lokale Commits auf Branch backup-dez gesichert,
  Namen der Einzuweisenden aus dieser Datei entfernt (Repo ist
  öffentlich). Fassung A liegt jetzt auch als Canva-Design (Ordner
  "Kassenapp"), Importfehler dort korrigiert.

- 11.12. Run 528b5/b6: Word-Datei probiert, in Pages leer -> wieder
  entfernt. Paco nutzt Affinity; Design-Weg wird geklärt.

- 11.12. Run 528b3: Fassung B auch als PDF ("Anleitung Kassenapp KURZ
  (Fassung B).pdf" in .dev/anleitung/). Grauschleier auf den Screenshots
  (Schatten, nur in der Mac-Vorschau sichtbar) entfernt, Fassung A neu
  gerendert. Paco vergleicht A und B.

- 11.12. Run 528b: Pacos Anleitung (PDF vom September) als Fassung A
  nachgebaut, aktualisiert, neue Screenshots (scripts/anleitung/, PDF
  jetzt in .dev/anleitung/), 3 Seiten. Fassung B (.dev/bedienungsanleitung.md)
  mit Pacos Antworten aktualisiert. Paco vergleicht A und B.

- 10.12. Run 528a: Fahrplan bis zum Go-Live + Plan Einweisung AT/CO
  in diese Datei, Entwurf der neuen Bedienungsanleitung
  (.dev/bedienungsanleitung.md). Lage: keine neue Yannick-Mail.

- 10.12. Run 528: Audit B1 umgesetzt (Kartenart-Abgleich ohne
  Leerzeichen, unbekannte Kartenart bleibt erhalten, Summe bei
  "Weiter"). Lokal, nicht gepusht.
- 10.12. Run 527: Audit A1 umgesetzt (Zeitlimit bricht FC-Anfrage
  wirklich ab, PUT 180 s). Lokal, nicht gepusht.
- 10.12. Run 526: Audit A6 umgesetzt (Verlauf-Senden: Schalter,
  7-Tage-Fenster, älter nur Admin). Lokal, nicht gepusht.
- 10.12. Run 525: Audit A3 umgesetzt (Startmenü meldet ungesendete
  Abrechnungen der letzten 7 Tage). Paco "go" für den Plan V4, nicht
  pushen bis zum iPhone-Test. Audit-Datei mitcommittet.
- 4./5.12. Fehler-Audit (nur lesen): 23 Funde, Top 10 oben in
  .dev/audit_2026-12.md. flutter test 387 grün.
- 4.12. Run 524f: Doku-Run stand.md/TODO.md entdoppelt (Paco "go").
  Mail-Entwurf nach .dev/flurbocash stuff/mail_yannick_2026-12-04.md,
  Abschnitt "Nach dem Go-Live (bewusst zurückgestellt)" aufgelöst
  (Fund Run 512 jetzt in TODO.md + Paket N3), V1/V2 gekürzt,
  erledigte Paco-Aufgaben raus. TODO.md: Wartet-Block nur noch
  Verweis hierher, Kopf ohne Run-Nummer (AGENTS.md angepasst), A1
  Worker nach TODO_ERLEDIGT.md. Verlauf blieb, ist komplett jünger
  als 2 Wochen.
- 4.12. Run 524e: Mail an Yannick gesendet (Paco). Ab jetzt bei jedem
  Session-Start auf Antwort prüfen; erbeten bis ca. 18.12.
- 4.12. Run 524d: Mail-Entwurf: Grund für github.io in der Sandbox,
  WLAN-Frage gekürzt (Paco). Klargestellt per Yannick-Mail 15.7.: Das
  öffentliche WLAN "Bremer Filmkunsttheater" kam nicht an die Sandbox
  (Hotspot ging), Kasse muss ins "Schauburg-AP".
- 4.12. Run 524c: PIN auf beiden Handys (SB + Paco). Key-Rotation:
  Paco verzichtet vorerst. Mail-Fragen (github.io, WLAN, no-cache,
  CORS) erklärt.
- 3.12. Run 524b: Paco-Test: eigene PIN 1929 auf einem Handy
  festgelegt, funktioniert.
- 3.12. Run 524a: Start-PIN 1234, damit Paco 1929 als eigene PIN
  festlegen kann.
- 3.12. Run 524 ("go PIN"): Admin-PIN je Gerät (Start-PIN nur zum
  Festlegen, "PIN vergessen?" löscht PIN + Keys). Paket V2 damit
  komplett. Key-Feld heißt "Belegscan Anthropic API-Key" (Paco).
- 3.12. Run 523 ("go V1"): Paket V1 Sendestatus-Lücken erledigt (Haken
  nach Rückkehr aus Hintergrund, "Erneut senden" im Verlauf, testdaten-
  Kommentar bei Dev-Modus aus). Paco hat den Worker bei Cloudflare
  gelöscht, Belegscan danach getestet: läuft. Als Nächstes: "go PIN".
- 3.12. Run 522a: Mail-Entwurf: Absatz Kino-Anthropic-Konto ohne
  Anleitung und ohne Hilfe-Angebot (Paco: Yannick ist ITler).
- 3.12. Run 522: Einstellungen übersichtlicher (Paco-Nebenprompt):
  Admin-Bereich in Gruppen Einrichtung / Flurbocash / Test & Diagnose,
  Reset-Knopf mit Abstand ganz unten. Nur Layout, keine Funktion.
- 3.12. Run 521: Belegscan meldet erreichtes Monatslimit verständlich.
  Anthropic kennt nur Monatslimits, kein Tageslimit (Doku 3.12.);
  Einrichtung des Kino-Kontos überlässt Paco Yannick.
- 3.12. Run 520 ("go URL"): Feld "Service-URL" und Worker-Weg aus der
  App entfernt; Belegscan nur noch mit Anthropic-Key. Mitgefunden und
  behoben: Seit Run 516 zeigte Schritt 2 bei Key ungültig/Guthaben
  leer/nicht eingerichtet/Zeitlimit fälschlich "Scan nicht lesbar".
- 3.12. Run 519b: Ein Anthropic-Key für alle Standorte (Paco); Mail
  und Checkliste angepasst. Service-URL-Feld entfernen = Rest von V2,
  wartet auf "go URL".
- 3.12. Run 519a: Mail-Entwurf: Absatz Kino-Konto Anthropic (3 Keys,
  ohne Eile). Live-Keys kommen per Mail (Paco, wie bisher).
- 3.12. Run 519 ("go Build"): deploy.yml in zwei Jobs (bauen, dann
  veröffentlichen). Ursache des Artefakt-Fehlers geklärt: Paket war
  hochgeladen, Paketliste < 1 s später noch nicht aktuell; erst seit
  25.11. (9 Fehler, vorher seit 1.9. keiner). Bei jedem Session-Start
  beobachten, ob der Fehler wiederkommt.
- 3.12. Run 518c: Build von 518b scheiterte wieder am Artefakt-Fehler
  (2. Mal nach 517). Neuer Commit als Abhilfe. Dauerhafte Lösung
  (Bauen/Veröffentlichen in zwei Jobs) wartet weiter auf Pacos OK.
- 3.12. Run 518b: Hinweis "maschinell übersetzt" aus dem "Bald
  verfügbar"-Dialog genommen, gehört erst in die übersetzte Hilfe
  (klein, grau, kursiv; in TODO "Hilfe-Übersetzung" notiert). Test:
  Menü scrollt auf kleinem Bildschirm. Mail Punkt 1 gestrafft.
- 3.12. Run 518a: Hilfe-Sprachmenü: 10 Sprachen (de en fr tr it uk ru
  es pt pl), Flaggen aus eigener Schrift in der App, Hinweis
  "maschinell übersetzt", Menü scrollbar (letzte Sprache war
  abgeschnitten). Jetzt lädt die App nirgends mehr etwas von Google.
  Mail-Entwurf gekürzt. Stash-Kopie gelöscht (Paco).
- 3.12. Run 518 ("go Google"): App lädt nichts mehr von Google
  (CanvasKit im Build, Roboto + Caveat in der App). Getestet: Browser
  mit gesperrtem Internet, E2E-Szenario grün, 369 Tests grün.
  Google-Zeile aus dem Mail-Entwurf entfernt. Rest: Hindi/Flaggen auf
  der Kurzeinstieg-Seite laden ihre Schrift weiter bei Bedarf von
  Google (selten, App läuft auch ohne).
- 3.12. Run 517c: Mail-Entwurf an Yannick geprüft und überarbeitet
  (Repo-Adresse fehlte, Holen/Ausliefern getrennt, CORS Test-App,
  WLAN-Adressen, Live-Test nur nach Absprache, Prüftermin 5.1.).
  Fund: App lädt CanvasKit + Schrift Caveat von Google (gstatic);
  Vorschlag lokal einbauen, wartet auf Paco. Offen intern: Release
  lokal (Flutter 3.50.1) oder per GitHub-Build (3.44.0) bauen.
- 3.12. Run 517b: Ablauf Umzug auf Yannicks Server mit Zeitpunkten in
  Phase 3 (nächtliches Holen, Umstellen nur tagsüber, kein Live-
  Testversand vor 4.1., Reihenfolge Pro/Schlüssel/privat). Lage
  3.12.: keine neue Yannick-Mail, Mail an ihn noch nicht raus.
- 2.12. Run 517a: Build von 517 scheiterte wieder ("No artifacts named
  github-pages", obwohl hochgeladen; Neustart scheitert dann an "2
  Artefakte"). Fix 515 also unvollständig. Abhilfe: neuer Commit statt
  Neustart. Dauerhafte Lösung wäre Bauen/Veröffentlichen in zwei
  getrennten Jobs (GitHub-Standardvorlage), braucht Pacos OK.
- 2.12. Run 517: Augen-Symbol an den Key-Feldern (Paco-Wunsch).
- 2.12. Run 516c: SB-Handy scannt direkt mit Anthropic-Key (Paco
  bestätigt). Key-Übertragung per icloud.com + Gboard-Textbearbeitung.
- 2.12. Run 516b: Schreibweise überall "Yannick" (Paco). Mail-Entwurf:
  Frage nach Live-location_ids SB/AT/BT, Bitte um no-cache. Mail ist
  aus Claudes Sicht fertig zum Senden.
- 2.12. Run 516a: Postfach-Prüfung korrigiert (Yannick mit ck; die
  Prüfung vom 1.12. hatte falsch gefiltert). Live-location_ids SB/AT
  weder in Notizen noch in Yannicks Mails, nur GO 3 und CO 5.
- 2.12. Run 516: Belegscan direkt vom Handy an Anthropic (Key in den
  Einstellungen), Worker nur noch Übergang. Paco richtet SB-Handy ein.
- 2.12. Run 515d: Entscheidung GitHub Pro (Test-App bleibt, Repo
  bleibt bei Paco, kein Umzug zu Yannick: Eigentum gehört ins Angebot).
- 2.12. Run 515c: Ablauf Variante (a) für Paco erklärt; Mail-Entwurf
  nennt das Release-Format; Frage Testumgebung nach Privatschaltung.
- 1.12. Run 515b: TODO.md geprüft und aufgeräumt (83 -> 64 offene
  Punkte), Pakete und Streichkandidaten oben.
- 1.12. Run 515: GitHub-Build-Fix (upload-pages-artifact v5). Datei
  zu stand.md umbenannt (vorher golive_plan.md), Projektleitung.
- 26.11. Runs 514a/b: Stichtag 4.1.2027 eingetragen, Anthropic-Limit
  erledigt. Paco richtet alle Handys selbst ein.
- 25.–26.11. Runs 508–514: Phase 1 (siehe Tabelle unten).

---

## Arbeitsvereinbarung

Go-Live (Paco, 25.11.2026):

- "go Plan, Variante a": Ein go gilt für alle Runs aus Phase 1 unten.
  Claude führt sie nacheinander aus, testet selbst (Unit-/Widget-Tests,
  E2E im Browser) und berichtet kurz.
- Was nur auf einem echten Handy prüfbar ist, sammelt Claude in der
  Liste "Handy-Test-Termin" unten, statt nach jedem Run zu fragen.
- Alles außerhalb dieses Plans fragt Claude weiterhin vorher
  (Standard-Lock aus AGENTS.md gilt sonst unverändert).
- Rückkehrpunkt vor dem Plan: Git-Tag `v0.9.161-r507`.

Projektleitung (Paco, 1.12.2026, "go Projekt"):

- Claude führt das ganze Projekt, nicht nur den Go-Live. Diese Datei
  ist der einzige Einstieg; oben steht immer die Lage auf einen Blick.
- Session-Start: Claude liest diese Datei, schaut nach Yannick-Mails
  und Build-Status und gibt Paco ZUERST die Lage in max. 10 Zeilen.
- Nach jedem Schritt: Kopf dieser Datei aktualisieren (Lage, Paco-
  Aufgaben mit "offen seit", nächster Schritt, Verlauf).
- Rollen (Run 524f): TODO.md = WAS es gibt (alle offenen Punkte mit
  Details). stand.md = WANN, WER, WORAUF wir warten (Lage, Pakete,
  Paco-Aufgaben). Wartet-auf-Yannick steht nur hier, nicht in
  TODO.md. Neue Funde kommen nach TODO.md, hier nur als Verweis in
  einem Paket.
- Verlauf unten: Einträge älter als 2 Wochen beim Session-Start
  löschen (stehen im CHANGELOG). Erledigte Pakete auf eine Zeile
  kürzen.

## Technische Leitplanken für diesen Plan

- **pubspec.lock und analysis_options.yaml NICHT committen.** Lokal
  läuft Flutter 3.50.1, der GitHub-Build (deploy.yml) nutzt 3.44.0.
  `flutter pub get` hebt die Lock-Datei lokal auf Pakete, die Dart
  ≥ 3.13 verlangen; committet würde der GitHub-Build vermutlich
  brechen. Bleiben lokal geändert, bis die Flutter-Version in
  deploy.yml bewusst angehoben wird (eigener Run, nicht vor Go-Live).
- Bis zum Umzug auf den Kino-Server läuft die App weiter über GitHub
  Pages, nur für Tests (Sandbox).

---

# Go-Live SB / AT / CO (Details)

## Phase 1 – Claude allein (Status)


| Run | Inhalt                                                                                                                                                                                                                             | Status                                    |
| --- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------- |
| 508 | Diese Plan-Datei, veraltete Doku korrigiert                                                                                                                                                                                        | erledigt                                  |
| 509 | App-Start ohne Internet: Abruf von Getränkeliste/Wechselgeld aus dem Repo entfällt (Werte werden live vor Ort von Hand eingetragen, mitgelieferte Liste bleibt Startwert). Behebt Audit D2.                                      | erledigt                                  |
| 510 | Sendeablauf an Flurbocash mit Tests absichern (Erstversand, Korrektur, Fehlerfälle), Audit G1 + Zeitlimit 90 s                                                                                                                    | erledigt (18 Tests, kein Fehler gefunden) |
| 511 | Online-Versand aus → App meldet NIE "gesendet" (Paco-Vorgabe 25.11.); dazu Hinweis, wenn ein Handy unvollständig eingerichtet ist                                                                                                | erledigt                                  |
| 512 | Sendestatus: kein rotes Icon während des Sendens; geänderter Kommentar nach dem Senden geht als Korrektur raus                                                                                                                   | erledigt                                  |
| 513 | API-Key-Feld in den Einstellungen verdeckt (wie Passwort); Zeitlimit beim Belegscan (hängt sonst endlos);~~echte Belegfotos aus .dev/ entfernen~~ entfällt (wirkungslos bei öffentlicher Historie, gelöst durch privates Repo) | erledigt                                  |
| 514 | Einrichtungs-Checkliste für die Handys (eine Seite, zum Abhaken vor Ort)                                                                                                                                                          | erledigt:`.dev/einrichtung_checkliste.md` |

## Hinweise für den Wiedereinstieg

- Browser-Test: `flutter build web --release --no-web-resources-cdn`,
  dann
  `cd scripts/e2e && npm test` (ca. 1,5 Min.). Seit Run 511 wieder
  vollständig grün. Achtung: einmal war build/web direkt nach dem Bauen
  verschwunden (Ursache unklar, evtl. VS Code); dann einfach neu bauen.
- flutter analyze: 114 Infos "material.dart deprecated" kommen nur von
  Flutter 3.50.1 lokal, nicht von uns. Ignorieren bis Flutter-Upgrade.

## Phase 2 – Paco (siehe oben "Was gerade gebraucht wird")

- [x]  Mail an Yannick gesendet (4.12.)
- [X]  Ausgabenlimit Anthropic gesetzt (Prepaid je 5 €, 26.11.)
- [X]  Hosting-Variante entschieden: (a) GitHub-Release, Yannicks Server
  holt die Releases mit Leseschlüssel (Paco, 25.11.)

## Phase 3 – nach Yannicks Antwort

Reihenfolge und Zeitpunkte (mit Paco besprochen 3.12.):

- [ ]  Live-Zugangsdaten da (kommen per Mail, Paco 3.12.): Live-URL,
  API-Keys SB/AT/CO,
  Live-location_id SB + AT (CO = 5 bekannt)
- [ ]  Yannick hat Server eingerichtet (kassenabrechnung.c137-prime.de)
  und die Adresse für Uploads freigegeben (CORS, Sandbox + Live)
- [ ]  Claude: Release-Build für die neue Adresse (neuer base-href),
  QR-Code im Footer auf neue Adresse, erstes GitHub-Release
  (braucht Pacos "go", geht nach außen)
- [ ]  Yannicks Server holt das Release (laut Vorschlag nachts): App
  ist frühestens am nächsten Morgen erreichbar. Gilt für jedes
  Update, jeder Fehler im Release kostet also einen Tag.
  Zielmarke: erstes Release läuft bis ca. 28.12. (Puffer
  Weihnachten).
- [ ]  Browser-Test ohne Handy: neue Adresse öffnen, Versand an die
  Sandbox -> prüft CORS. Erst danach Handys anfassen.
- [ ]  SB: KK-Haken bei der TID mit Endziffer VIER setzen (Beleg mit
  der Überschrift "Kassenschnitt", die anderen: "Tagesabschluss")
- [ ]  SB: Handy nach Checkliste umstellen, tagsüber vor Schichtbeginn,
  nie mitten in einer Abrechnung (neue Adresse = leerer Speicher;
  Entwurf, Verlauf, Keys, TIDs, Getränke, Wechselgeld bleiben in
  der alten App). Vorher alte Abrechnungen bestätigt gesendet.
- [ ]  KEIN Testversand ins Livesystem vor dem 4.1. ohne Absprache mit
  Yannick: jeder Versand legt eine echte Abrechnung an, Nr. 1
  eines Tages ist nicht löschbar (zumindest Sandbox). Der Test ist
  die erste echte Abrechnung am 4.1., parallel auf Papier, danach
  mit Yannick in Flurbocash prüfen.
- [ ]  AT, CO: sobald die Handys da sind, gleiche Checkliste
- [ ]  Zum Schluss, genau in dieser Reihenfolge: GitHub Pro aktiv ->
  Leseschlüssel für Yannick (Claude sagt Paco, wo klicken) ->
  Yannicks Server hat damit erfolgreich ein Release geholt -> erst
  dann Repo auf privat. Andersherum ist die Test-App (GitHub Pages)
  weg oder sein Server findet nichts mehr.

Unkritisch: Updates im Betrieb. Handy prüft höchstens 1x/Tag (Start
oder Rückkehr) und lädt nur im Startmenü/Kinoauswahl neu.

## Handy-Test-Termin (wird gesammelt)

- Run 518: App startet, Handschrift in Schritt 3 da (Paco, 3.12.). OK.
- Run 518a/b: Hilfe -> Weltkugel: 10 Flaggen sichtbar, Polski
  erreichbar, Dialog ohne Übersetzungs-Hinweis?
- Run 520: Einstellungen -> Belegscan: nur noch das Key-Feld? Ein
  Beleg-Scan funktioniert wie bisher?
- Run 524/524a: PIN 1929 auf beiden Handys festgelegt (Paco, 3./4.12.).
  OK.
  Auf JEDEM Handy einmal Einstellungen -> Admin: Start-PIN
  1234 eingeben, eigene PIN festlegen (gut merken!). Danach öffnet nur
  noch die eigene PIN. Nicht "PIN vergessen?" antippen, das löscht
  die Keys.
- Run 523: Startmenü mit grünem Haken, App in den Hintergrund, am
  nächsten Morgen (nach 5 Uhr) zurückholen: Haken weg?
- Run 522: Einstellungen -> Admin: drei Gruppen (Einrichtung,
  Flurbocash, Test & Diagnose) gut lesbar? Werte (Wechselgeld, TIDs,
  Keys, Schalter) noch alle wie vorher?
- Startmenü: Zeigt das SB-Handy "Handy nicht fertig eingerichtet"?
  Antippen, Liste notieren (sagt, was dort noch fehlt). (Run 511)
- Android: Schritt 3 senden mit schlechtem Netz – kommt nach spätestens
  90 s die Meldung statt endlosem Ladekreis? (Run 510)
