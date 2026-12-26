#!/usr/bin/env python3
"""Erzeugt die Textblöcke für "Einrichtung einfügen" (Run 533).

Liest secrets/einrichtungsdaten.md und schreibt je Standort und System
eine .txt und einen QR-Code (.png, nur macOS) nach secrets/einrichtung/.
Der Ordner secrets/ ist gitignored; die Ausgabe hier zeigt keine Keys.

Aufruf:  python3 scripts/einrichtungstexte.py
"""

import os
import re
import subprocess
import sys
from pathlib import Path

WURZEL = Path(__file__).resolve().parent.parent
QUELLE = WURZEL / "secrets" / "einrichtungsdaten.md"
ZIEL = WURZEL / "secrets" / "einrichtung"
STANDORTE = ["SB", "AT", "CO", "GO", "BT"]

QR_SWIFT = """
import AppKit
import CoreImage
let a = CommandLine.arguments
let f = CIFilter(name: "CIQRCodeGenerator")!
f.setValue(try! Data(contentsOf: URL(fileURLWithPath: a[1])),
           forKey: "inputMessage")
f.setValue("M", forKey: "inputCorrectionLevel")
// Weisser Rand von 4 Modulen, sonst scheitern Scanner auf dunklem Grund.
let q = f.outputImage!
let i = q.composited(over: CIImage(color: .white)
  .cropped(to: q.extent.insetBy(dx: -4, dy: -4)))
  .transformed(by: CGAffineTransform(scaleX: 10, y: 10))
let r = NSBitmapImageRep(ciImage: i)
try! r.representation(using: .png, properties: [:])!
  .write(to: URL(fileURLWithPath: a[2]))
"""


def tabelle(abschnitt):
    """Alle Zeilen '| Feld | Wert |' als Liste (Felder können doppelt sein)."""
    zeilen = []
    for zeile in abschnitt.splitlines():
        m = re.match(r"^\|\s*(.+?)\s*\|\s*(.*?)\s*\|\s*$", zeile)
        if m and not m.group(1).startswith("-") and m.group(1) != "Feld":
            zeilen.append((m.group(1), m.group(2)))
    return zeilen


def wert(zeilen, feld):
    for name, inhalt in zeilen:
        if name == feld:
            return inhalt
    return ""


def key(text, anfang):
    treffer = re.findall(r"(?m)^\s*(" + anfang + r"[A-Za-z0-9_-]+)\s*$", text)
    if len(treffer) > 1:
        sys.exit(f"Mehrere Keys mit '{anfang}' in einem Abschnitt, Abbruch.")
    return treffer[0] if treffer else ""


def terminals(zeilen):
    """TIDs wie im Einrichtungstext, z. B. '99000001 Nr. 2 KK'.

    Die Nr. (Aufkleber am Gerät) steht in den Daten direkt hinter der TID:
    '| TID neu, Bistro | 99000001 Nr. 2 |'. Fehlt sie, bleibt sie weg.
    """
    ergebnis = []
    for feld, inhalt in zeilen:
        if not feld.startswith("TID neu"):
            continue
        kk = " KK" if re.search(r"\bKK\b", feld) else ""
        for tid, nr in re.findall(
            r"\b(\d{8})\b(?:\s+Nr\.\s*(\d)(?!\d))?", inhalt
        ):
            ergebnis.append(f"{tid}{f' Nr. {nr}' if nr else ''}{kk}")
    return ergebnis


def schreibe(pfad, inhalt):
    """Nur für den eigenen Benutzer lesbar anlegen."""
    if pfad.exists():
        pfad.unlink()
    fd = os.open(pfad, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(fd, "w", encoding="utf-8") as datei:
        datei.write(inhalt)


def qr(txt, png):
    if sys.platform != "darwin":
        return False
    ergebnis = subprocess.run(
        ["swift", "-", str(txt), str(png)],
        input=QR_SWIFT, text=True, capture_output=True,
    )
    if ergebnis.returncode != 0:
        return False
    png.chmod(0o600)
    return True


def main():
    abschnitte = re.split(r"(?m)^## ", QUELLE.read_text(encoding="utf-8"))
    gemeinsam = next(a for a in abschnitte if a.startswith("Gemeinsam"))
    gem_tab = tabelle(gemeinsam)
    anthropic = key(gemeinsam, "sk-ant-")
    ZIEL.mkdir(mode=0o700, exist_ok=True)

    for kuerzel in STANDORTE:
        abschnitt = next(
            a for a in abschnitte if f"({kuerzel})" in a.splitlines()[0]
        )
        tab = tabelle(abschnitt)
        tids = terminals(tab)
        ohne_nr = [t[:8] for t in tids if " Nr. " not in t]
        if ohne_nr:
            print(f"{kuerzel}: Geräte-Nr. fehlt noch bei {', '.join(ohne_nr)}")
        wechselgeld = re.search(
            r"[\d.]+,\d{2}", wert(tab, "Wechselgeld-Soll")
        )

        wlan = wert(tab, "WLAN-Name")
        if not wlan or "fehlt" in wlan.lower():
            wlan = ""
            print(f"{kuerzel}: WLAN-Name fehlt noch, Zeile weggelassen")

        for system in ("Sandbox", "Live"):
            url = re.match(r"https://\S+", wert(gem_tab, f"FC-URL {system}"))
            loc = re.search(
                system + r" (\d+)",
                wert(tab, "FC location_id").split("(")[0],
            )
            if system == "Sandbox":
                fc_key = key(abschnitt, "fck_")
            else:
                m = re.match(r"fck_\S+", wert(tab, "FC API-Key Live"))
                fc_key = m.group(0) if m else ""
            angaben = {
                "Adresse": url and url.group(0),
                "API-Key": fc_key,
                "location_id": loc and loc.group(1),
                "TID": tids,
                "Wechselgeld": wechselgeld and wechselgeld.group(0),
                "Anthropic-Key": anthropic,
            }
            # GO und BT haben kein Wechselgeld ("Wechselgeld | nein").
            if wert(tab, "Wechselgeld") == "nein":
                del angaben["Wechselgeld"]
            fehlt = [feld for feld, inhalt in angaben.items() if not inhalt]
            name = f"{kuerzel}_{system.lower()}"
            # Fehlendes deutlich markieren. Die App lehnt solche Texte ab,
            # deshalb gibt es dafür auch keinen QR-Code.
            for feld in fehlt:
                angaben[feld] = "FEHLT"
            zeilen = [
                "KASSENABRECHNUNG EINRICHTUNG 1",
                f"Standort: {kuerzel}",
                f"System: {system}",
            ]
            for feld, inhalt in angaben.items():
                for eintrag in inhalt if isinstance(inhalt, list) else [inhalt]:
                    zeilen.append(f"{feld}: {eintrag}")
            # Nur Information (Run 541). Fehlt der Name noch, entfällt die
            # Zeile; der Text bleibt trotzdem brauchbar.
            if wlan:
                zeilen.append(f"WLAN-Name: {wlan}")
            zeilen.append("ENDE")
            txt = ZIEL / f"{name}.txt"
            schreibe(txt, "\n".join(zeilen) + "\n")
            png = ZIEL / f"{name}.png"
            if fehlt:
                png.unlink(missing_ok=True)
                print(f"{name}: UNVOLLSTÄNDIG, FEHLT: {', '.join(fehlt)}")
                continue
            qr_ok = qr(txt, png)
            print(
                f"{name}: erzeugt, {len(tids)} TID(s), "
                f"{sum(t.endswith('KK') for t in tids)} mit KK, "
                f"QR-Code {'ja' if qr_ok else 'NEIN'}"
            )


if __name__ == "__main__":
    main()
