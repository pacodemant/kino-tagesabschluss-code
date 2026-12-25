import 'package:flutter_test/flutter_test.dart';
import 'package:kino_bar_app/config/app_variante.dart';
import 'package:kino_bar_app/config/app_version.dart';

/// Run 536: Test-App und Live-App teilen sich eine Domain und damit den
/// Browser-Speicher.
void main() {
  tearDown(() => AppVariante.testUeberschreibung = null);

  test('Ohne Angabe beim Bauen: Live-App mit den alten Speichernamen', () {
    expect(AppVariante.istTestApp, isFalse);
    expect(AppVariante.box('box_einstellungen'), 'box_einstellungen');
    expect(AppVersion.anzeige, AppVersion.text);
  });

  test('Test-App: eigene Speichernamen und eigene Bezeichnung', () {
    AppVariante.testUeberschreibung = true;
    expect(AppVariante.box('box_einstellungen'), 'test_box_einstellungen');
    expect(AppVersion.anzeige, startsWith('Test-App'));
  });
}
