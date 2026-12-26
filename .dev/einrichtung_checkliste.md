# Einrichtung Kassen-Handy (Go-Live)

Stand: Run 539 · 25.12.2026 · für SB, AT, CO (je ein Handy pro Standort)

Zum Abhaken vor Ort. Was mit **(Yannick)** markiert ist, kommt von
Yannick, bevor es losgeht. Dauer: ca. 15 Minuten pro Handy.

---

## A. Vorher (nur wenn das Handy die App schon hatte)

- [ ] In der alten App unter **Verlauf** nachsehen: Steht bei allen
      Abrechnungen das grüne **Gesendet**? Wenn nicht: öffnen und
      **Erneut senden**. Die neue App-Adresse hat einen eigenen,
      leeren Speicher, der alte Verlauf ist dort nicht mehr sichtbar.

## B. App installieren

- [ ] Handy im WLAN **Schauburg-AP** (nicht Gäste-WLAN, das sperrt
      Flurbocash).
- [ ] In **Chrome** die neue Adresse öffnen:
      `https://kassenabrechnung.c137-prime.de` **(Yannick)**
- [ ] Chrome-Menü (⋮) → **App installieren** bzw. **Zum
      Startbildschirm hinzufügen**. Ab jetzt nur noch über das neue
      Symbol starten.

## C. Einstellungen → Admin (PIN)

Startmenü → **Einstellungen** → **Admin** antippen, PIN eingeben.
Auf jedem Handy beim ersten Mal: Start-PIN 1234 eingeben, dann die
eigene PIN festlegen (steht in secrets/einrichtungsdaten.md).

- [ ] **Einrichtung einfügen** (seit Run 533): Am Mac
      `python3 scripts/einrichtungstexte.py` starten und den QR-Code des
      Standorts aus `secrets/einrichtung/` am Bildschirm öffnen. In der
      App **QR-Code fotografieren** (seit Run 535, nur Android-Chrome),
      Werte kontrollieren, **Übernehmen**. Ohne den Knopf (iPhone,
      native App): QR mit der Kamera-App scannen, nur **Kopieren**
      antippen, nie die Websuche (sonst gehen die Keys an die
      Suchmaschine), dann in das Feld einfügen.
      Füllt System (Test/Live), Upload-URL, location_id, API-Key, Anthropic-Key,
      TIDs und Wechselgeldbestand. Der WLAN-Name wird nur angezeigt,
      verbinden muss man von Hand. Diese Punkte unten dann nur noch
      nachsehen. Nicht per WhatsApp oder Mail verschicken (Zugangsdaten).
- [ ] **Standort**: fest auf den Standort stellen (nicht "Alle").
- [ ] **Flurbocash-Anbindung**: an.
- [ ] **Umschalter "… sendet an"**: auf **Live**. Darunter muss stehen:
      "Abrechnungen gehen an das echte Flurbocash", die Kopfzeile wird
      rot (orange = Test oder Dev-Modus an). Seit Run 537 stehen Test- und Live-Daten
      untereinander, die nächsten drei Punkte gehören zu "Live-Daten".
- [ ] **Upload-URL**: eintragen **(Yannick, fehlt noch)**.
- [ ] **location_id**: leer lassen, der Standard ist seit Run 541
      hinterlegt. Darunter muss stehen: SB "Standard: 1", AT
      "Standard: 3", CO "Standard: 5".
- [ ] **API-Key**: Live-Key dieses Standorts eintragen (ebenda).
      Das Feld zeigt nur Punkte, deshalb am besten einfügen statt tippen.
- [ ] **Belegscan → Anthropic API-Key**: eintragen (von Paco, ein Key
      für alle Standorte). Einfügen statt tippen.
- [ ] **TIDs**: alle Kartenterminals des Standorts (SB 3, AT 1, CO 1),
      jeweils **Nr.** wie auf dem Gerät (kommt mit dem QR-Code, sobald
      sie in secrets/einrichtungsdaten.md steht), **KK** anhaken, wenn das Gerät
      an der Kinokasse hängt.
- [ ] **Wechselgeldbestand**: Sollwert des Standorts eintragen.
- [ ] **Dev-Modus (Auto-Fill)**: aus.
- [ ] **Admin-Status halten**: aus.

## D. Außerhalb von Admin

- [ ] **Getränkeliste**: prüfen und an die Regal-Reihenfolge anpassen.

## E. Prüfen

- [ ] Zurück zum Startmenü: Es steht **kein** roter Hinweis
      "Handy nicht fertig eingerichtet" oben. Falls doch: antippen, die
      Liste sagt, was noch fehlt.
- [ ] Versionsnummer unten auf dem Startmenü notieren: __________
- [ ] Die **erste echte Abrechnung** wird normal gesendet. Danach mit
      Yannick in Flurbocash nachsehen, ob sie vollständig angekommen ist:
      Bargeld, EC-Beträge je Terminal, Belegfotos, Kommentar.
      Bis dahin zusätzlich wie bisher auf Papier abrechnen.

---

Probleme? Paco anrufen. Die Abrechnung ist auf dem Handy gespeichert und
geht nicht verloren; senden lässt sie sich auch später noch (Verlauf →
Abrechnung öffnen → Erneut senden).
