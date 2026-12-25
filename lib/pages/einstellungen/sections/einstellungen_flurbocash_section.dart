import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kino_bar_app/theme/app_farben.dart';
import 'package:kino_bar_app/widgets/key_eingabefeld.dart';

/// Eingabefelder der Zugangsdaten eines Systems (Test oder Live, Run 537).
class FlurbocashFelder {
  final TextEditingController url = TextEditingController();
  final TextEditingController locationId = TextEditingController();
  final KeyController apiKey = KeyController();

  void dispose() {
    url.dispose();
    locationId.dispose();
    apiKey.dispose();
  }
}

class EinstellungenFlurbocashSection extends StatelessWidget {
  const EinstellungenFlurbocashSection({
    super.key,
    required this.apiUploadAktiv,
    required this.onApiUploadGeaendert,
    required this.kinoKuerzel,
    required this.flurbocashLive,
    required this.liveGesperrt,
    required this.onFlurbocashLiveGeaendert,
    required this.testFelder,
    required this.liveFelder,
    required this.locationIdStandardTest,
    required this.locationIdStandardLive,
    required this.onFelderGeaendert,
  });

  final bool apiUploadAktiv;
  final ValueChanged<bool> onApiUploadGeaendert;

  final String kinoKuerzel;

  /// Wohin dieses Kino sendet: Sandbox (false) oder Livesystem (true), seit
  /// Run 493b je Kino.
  final bool flurbocashLive;

  /// In der Test-App nicht umschaltbar (Yannick 23.12.: keine Tests im
  /// Livesystem).
  final bool liveGesperrt;
  final ValueChanged<bool> onFlurbocashLiveGeaendert;

  /// Beide Datensätze sind immer sichtbar (Run 537); umgeschaltet wird nur,
  /// welcher benutzt wird.
  final FlurbocashFelder testFelder;
  final FlurbocashFelder liveFelder;

  /// Standard-location_id des aktiven Kinos je System (null = keine im Code
  /// hinterlegt, dann ist das Feld Pflicht).
  final int? locationIdStandardTest;
  final int? locationIdStandardLive;

  /// Ein Feld des genannten Systems (live ja/nein) wurde geändert.
  final ValueChanged<bool> onFelderGeaendert;

  static void _tastaturZu() => FocusManager.instance.primaryFocus?.unfocus();

  Widget _datensatz({required bool live}) {
    final FlurbocashFelder felder = live ? liveFelder : testFelder;
    final int? standard =
        live ? locationIdStandardLive : locationIdStandardTest;
    final bool aktiv = live == flurbocashLive;
    return Padding(
      key: ValueKey<String>(live ? 'flurbocash_live' : 'flurbocash_test'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '${live ? 'Live-Daten' : 'Test-Daten (Sandbox)'}'
            '${aktiv ? ' · aktiv' : ''}',
            style: TextStyle(
              fontWeight: aktiv ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          TextField(
            controller: felder.url,
            keyboardType: TextInputType.url,
            autocorrect: false,
            decoration: const InputDecoration(
              labelText: 'Upload-URL',
              hintText: 'https://...',
              isDense: true,
            ),
            onChanged: (_) => onFelderGeaendert(live),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: felder.locationId,
            keyboardType: TextInputType.number,
            inputFormatters: <TextInputFormatter>[
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: InputDecoration(
              labelText: 'location_id',
              hintText: standard != null
                  ? 'leer = Standard $standard'
                  : 'kein Standard hinterlegt – bitte eintragen',
              helperText: standard != null ? 'Standard: $standard' : null,
              isDense: true,
            ),
            onChanged: (_) => onFelderGeaendert(live),
            onEditingComplete: _tastaturZu,
          ),
          const SizedBox(height: 12),
          KeyEingabefeld(
            controller: felder.apiKey,
            labelText: 'API-Key',
            isDense: true,
            onChanged: () => onFelderGeaendert(live),
            onEditingComplete: _tastaturZu,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Run 522: ohne eigene Hintergrundfarbe und Trennlinie oben (die
    // Gruppen-Überschrift "Flurbocash" trennt jetzt).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SwitchListTile(
          title: const Text('Flurbocash-Anbindung'),
          value: apiUploadAktiv,
          onChanged: onApiUploadGeaendert,
          activeThumbColor: AppFarben.appBarRot,
        ),
        if (apiUploadAktiv) ...<Widget>[
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('$kinoKuerzel sendet an:'),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<bool>(
                    segments: <ButtonSegment<bool>>[
                      const ButtonSegment<bool>(
                        value: false,
                        label: Text('Test'),
                      ),
                      ButtonSegment<bool>(
                        value: true,
                        label: const Text('Live'),
                        enabled: !liveGesperrt,
                      ),
                    ],
                    selected: <bool>{flurbocashLive},
                    onSelectionChanged: (Set<bool> auswahl) =>
                        onFlurbocashLiveGeaendert(auswahl.first),
                    style: SegmentedButton.styleFrom(
                      selectedBackgroundColor: flurbocashLive
                          ? AppFarben.appBarRot
                          : AppFarben.fokusFarbe,
                      selectedForegroundColor: flurbocashLive
                          ? Colors.white
                          : AppFarben.appBarRot,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  liveGesperrt
                      ? 'Das ist die Test-App, sie sendet immer an die '
                            'Sandbox.'
                      : flurbocashLive
                      ? 'Abrechnungen gehen an das echte Flurbocash.'
                      : 'Abrechnungen gehen an die Sandbox (Testsystem).',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppFarben.subtilerText,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _datensatz(live: false),
          const Divider(height: 1),
          _datensatz(live: true),
        ],
      ],
    );
  }
}
