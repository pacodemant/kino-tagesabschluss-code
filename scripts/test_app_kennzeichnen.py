#!/usr/bin/env python3
"""Macht aus einem fertigen Web-Build sichtbar die Test-App (Run 536).

Name "Kasse Test", orange App-Symbol (Run 537a) und orange Startbild
statt Rot, damit sie auf dem Handy nicht mit der Live-App verwechselt
wird. Läuft in deploy.yml.

Aufruf:  python3 scripts/test_app_kennzeichnen.py build/web
"""

import json
import shutil
import sys
from pathlib import Path

ORANGE = "#FF9800"
ROT = "#5C0A0A"


def ersetze(text, alt, neu):
    if alt not in text:
        sys.exit(f"Nicht gefunden: {alt}")
    return text.replace(alt, neu)


web = Path(sys.argv[1])
manifest = web / "manifest.json"
daten = json.loads(manifest.read_text(encoding="utf-8"))
daten.update(name="Kasse Test", short_name="Kasse Test",
             background_color=ORANGE, theme_color=ORANGE)
manifest.write_text(json.dumps(daten, ensure_ascii=False, indent=4),
                    encoding="utf-8")

index = web / "index.html"
html = index.read_text(encoding="utf-8")
html = ersetze(html, "<title>Kassenabrechnung</title>",
               "<title>Kasse Test</title>")
html = ersetze(html, 'title" content="Kassenabrechnung"',
               'title" content="Kasse Test"')
html = ersetze(html, f"background: {ROT};", f"background: {ORANGE};")
html = ersetze(html, "background: #FF9800;\n      border-radius",
               f"background: {ROT};\n      border-radius")
index.write_text(html, encoding="utf-8")

# Orange Fassungen der Symbole aus web/ (gleiche Namen und Größen).
symbole = Path(__file__).resolve().parent / "test_app_icons"
for symbol in sorted(symbole.rglob("*.png")):
    ziel = web / symbol.relative_to(symbole)
    if not ziel.exists():
        sys.exit(f"Nicht gefunden: {ziel}")
    shutil.copyfile(symbol, ziel)
print("Test-App gekennzeichnet.")
