# Ablauf: Zwei GitHub-Repos

Stand: 26.12.2026. Schritt 1 läuft, Punkte 1 und 4 sind erledigt
(Run 542). Als Nächstes: Punkte 2 und 3 (Paco). Umgeschaltet ist noch
nichts, Schritt 2 braucht ein eigenes "go".

## Ziel

| Repo                       | Sichtbar   | Inhalt                          |
| -------------------------- | ---------- | ------------------------------- |
| `kino-tagesabschluss-code` | privat     | alles von heute: Code, Verlauf, .dev |
| `kino-tagesabschluss`      | öffentlich | nur fertige App + ZIP-Releases  |

Das Code-Repo ist das heutige Repo unter neuem Namen. Das öffentliche
wird neu angelegt und bekommt den alten Namen.

**Bleibt gleich:**
- Live-Link: pacodemant.github.io/kino-tagesabschluss/
- Test-Link: pacodemant.github.io/kino-tagesabschluss/test/
- Release-Link, den Yannick am 26.12. bekommen hat
- Daten und Einstellungen auf den Handys (gleiche Adresse)
- Arbeitsweise: Push auf master = Test-App, Branch `live` = Live-App

**Entfällt:** GitHub Pro und der Leseschlüssel für Yannick.

## Wann

Vor dem ersten Release für Yannicks Server. An einem Vormittag vor
Schichtbeginn, denn in Schritt 2 sind Live- und Test-App kurz offline.
Eine halbe Stunde freihalten.

## Schritt 1: Vorbereiten (nichts geht offline)

1. **Claude:** öffentliches Repo `kino-tagesabschluss-neu` anlegen,
   nur mit einer kurzen README. Der Name ist vorläufig.
2. **Paco:** Zugriffsschlüssel anlegen, damit das Code-Repo dorthin
   veröffentlichen darf:
   - GitHub > Profilbild > Settings > Developer settings >
     Personal access tokens > Fine-grained tokens > Generate new token
   - Name: `kassenabrechnung-veroeffentlichen`
   - Laufzeit: 1 Jahr, Ablaufdatum in den Kalender eintragen
   - Repository access: Only select repositories >
     `kino-tagesabschluss-neu`
   - Permissions > Contents: Read and write, sonst nichts
3. **Paco:** Schlüssel im heutigen Repo hinterlegen, nicht in den Chat
   kopieren: `kino-tagesabschluss` > Settings > Secrets and variables >
   Actions > New repository secret, Name `VEROEFFENTLICHEN_TOKEN`.
4. **Claude:** Bauabläufe anpassen (eigener Run):
   - `deploy.yml` legt die fertige App zusätzlich im neuen Repo ab
     (Branch `gh-pages`, immer nur der letzte Stand).
   - `release.yml` legt Releases im neuen Repo an.
5. **Claude:** GitHub Pages im neuen Repo einschalten und prüfen, ob
   alle Dateien ankommen. Richtig starten kann die App dort noch
   nicht, weil sie für die endgültige Adresse gebaut ist.

Klappt etwas nicht, läuft die alte Seite unverändert weiter.

## Schritt 2: Umschalten (kurz offline)

Vorher sagt Paco, dass gerade niemand abrechnet.

1. **Claude:** heutiges Repo umbenennen in `kino-tagesabschluss-code`.
   Ab jetzt sind beide Links offline.
2. **Claude:** `kino-tagesabschluss-neu` umbenennen in
   `kino-tagesabschluss`.
3. **Claude:** `deploy.yml` auf nur noch das neue Repo umstellen, das
   Projekt auf Pacos Mac mit dem Code-Repo verbinden, Bau starten
   (dauert rund 4 Minuten).
4. **Claude:** beide Links und die Versionsnummern prüfen.
5. **Paco:** am Handy Live- und Test-App öffnen. Einstellungen und
   Verlauf müssen noch da sein.

Lehnt GitHub den Schlüssel nach dem Umbenennen ab, legt Paco einen
neuen an (wie Schritt 1, Punkte 2 und 3).

**Zurück geht es so:** neues Repo wieder in `-neu` umbenennen, altes
zurück in `kino-tagesabschluss`, alten Bauablauf wiederherstellen und
neu bauen.

## Schritt 3: Code privat schalten

Erst wenn Schritt 2 komplett geprüft ist.

1. **Claude:** `kino-tagesabschluss-code` auf privat stellen.
2. **Claude:** prüfen, dass das Repo ohne Anmeldung nicht mehr
   erreichbar ist, beide Links laufen und ein Push noch baut.
3. **Claude:** Probelauf von `release.yml`, ohne Veröffentlichung.
4. **Claude:** AGENTS.md, stand.md und Checkliste anpassen.

Das erste echte Release kommt später, wenn Yannicks Server steht, und
braucht ein eigenes "go".

## Gut zu wissen

- **Kosten:** 0 €. Private Repos haben im Gratis-Tarif ein
  Monatsguthaben von 12 $ für Bauläufe, das sind rund 2.000 Minuten.
  Ein Bau braucht rund 4 Minuten, im Dezember waren es bis zum 26.
  47 Läufe.
- **Weiter öffentlich:** die fertige App. Was fest im Code steht, lässt
  sich dort auslesen. Schlüssel gehören deshalb weiter nur aufs Gerät.
- **Nicht rückholbar:** Kopien, die andere vom öffentlichen Repo schon
  gemacht haben. Sie bleiben öffentlich, auch wenn unseres privat ist.

Quellen: GitHub-Doku zu "Renaming a repository", "Setting repository
visibility" und "Product usage included with each plan" (26.12.2026).
