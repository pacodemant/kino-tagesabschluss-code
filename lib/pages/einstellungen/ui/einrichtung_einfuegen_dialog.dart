import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:kino_bar_app/config/app_variante.dart';
import 'package:kino_bar_app/domain/tagesabschluss_berechnung.dart';
import 'package:kino_bar_app/models/terminal_eintrag.dart';
import 'package:kino_bar_app/services/api_upload_service.dart';
import 'package:kino_bar_app/services/einrichtung_import.dart';
import 'package:kino_bar_app/services/qr_leser_service.dart';
import 'package:kino_bar_app/theme/app_farben.dart';

/// Ergebnis eines QR-Fotos: [aufgenommen] false = Kamera abgebrochen,
/// [text] null = kein QR-Code erkannt.
typedef QrFoto = ({bool aufgenommen, String? text});

/// Für Tests: ersetzt Kamera und QR-Erkennung (Run 535). Gesetzt zeigt
/// der Dialog den QR-Knopf auch dort, wo es keinen QR-Leser gibt.
@visibleForTesting
Future<QrFoto> Function()? qrFotoUeberschreibung;

/// Öffnet "Einrichtung einfügen" (Run 533). Liefert die geprüften Angaben
/// erst, wenn sie in der Kontrollansicht bestätigt wurden, sonst null.
/// Gespeichert wird hier nichts.
Future<EinrichtungImport?> zeigeEinrichtungEinfuegenDialog(
  BuildContext context, {
  required String aktiveKinoId,
  required String aktiveKinoName,
}) {
  return showDialog<EinrichtungImport>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _EinrichtungEinfuegenDialog(
      aktiveKinoId: aktiveKinoId,
      aktiveKinoName: aktiveKinoName,
    ),
  );
}

class _EinrichtungEinfuegenDialog extends StatefulWidget {
  const _EinrichtungEinfuegenDialog({
    required this.aktiveKinoId,
    required this.aktiveKinoName,
  });

  final String aktiveKinoId;
  final String aktiveKinoName;

  @override
  State<_EinrichtungEinfuegenDialog> createState() =>
      _EinrichtungEinfuegenDialogState();
}

class _EinrichtungEinfuegenDialogState
    extends State<_EinrichtungEinfuegenDialog> {
  final TextEditingController _textCtrl = TextEditingController();
  String? _fehler;

  // Gesetzt = Kontrollansicht statt Eingabefeld.
  EinrichtungImport? _gelesen;
  List<TerminalEintrag> _neueTerminals = const <TerminalEintrag>[];

  // Ob der Standort aus dem Text bisher ans Livesystem sendet (Run 534):
  // Ein Sandbox-Text stellt ihn sonst unbemerkt zurück auf Test.
  bool _bisherLive = false;

  // QR-Knopf nur, wenn das Gerät QR-Codes lesen kann (Run 535).
  bool _qrMoeglich = false;
  bool _qrLaeuft = false;

  @override
  void initState() {
    super.initState();
    _pruefeQrMoeglich();
  }

  Future<void> _pruefeQrMoeglich() async {
    final bool moeglich =
        qrFotoUeberschreibung != null || await QrLeserService.verfuegbar();
    if (mounted && moeglich) setState(() => _qrMoeglich = true);
  }

  static Future<QrFoto> _qrFotoEcht() async {
    final XFile? foto = await ImagePicker().pickImage(
      source: ImageSource.camera,
      maxWidth: 2000,
      maxHeight: 2000,
    );
    if (foto == null) return (aufgenommen: false, text: null);
    final Uint8List bild = await foto.readAsBytes();
    return (aufgenommen: true, text: await QrLeserService.lese(bild));
  }

  /// Der gelesene Text läuft durch dieselbe Prüfung wie eingefügter.
  Future<void> _qrFotografieren() async {
    setState(() {
      _qrLaeuft = true;
      _fehler = null;
    });
    QrFoto ergebnis;
    try {
      ergebnis = await (qrFotoUeberschreibung ?? _qrFotoEcht)();
    } catch (_) {
      ergebnis = (aufgenommen: true, text: null);
    }
    if (!mounted) return;
    setState(() => _qrLaeuft = false);
    if (!ergebnis.aufgenommen) return;
    final String? text = ergebnis.text;
    if (text == null) {
      setState(
        () => _fehler = 'Kein QR-Code erkannt. Noch einmal näher und '
            'gerade fotografieren oder den Text einfügen.',
      );
      return;
    }
    _textCtrl.text = text;
    await _pruefen();
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<void> _pruefen() async {
    final EinrichtungImport gelesen;
    try {
      gelesen = EinrichtungImport.lese(_textCtrl.text);
    } on EinrichtungFehler catch (fehler) {
      setState(() => _fehler = fehler.meldung);
      return;
    }
    final List<TerminalEintrag> terminals = await gelesen.neueTerminals();
    final bool bisherLive = await ApiUploadService.ladeLiveModus(
      gelesen.kino.id,
    );
    if (!mounted) return;
    setState(() {
      _fehler = null;
      _gelesen = gelesen;
      _neueTerminals = terminals;
      _bisherLive = bisherLive;
    });
  }

  /// Anfang und Ende reichen zum Vergleichen; der ganze Key muss nicht auf
  /// dem Bildschirm stehen.
  static String _gekuerzt(String key) =>
      '${key.substring(0, 7)}…${key.substring(key.length - 4)}';

  Widget _hinweisRot(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: const TextStyle(
          color: AppFarben.differenzNegativ,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _zeile(String label, String? wert) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
          ),
          Text(
            wert ?? 'nicht im Text, bleibt wie bisher',
            style: wert == null
                ? TextStyle(
                    color: Colors.grey.shade700,
                    fontStyle: FontStyle.italic,
                  )
                : const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  static String _terminalText(TerminalEintrag t) => <String>[
    t.tid,
    if (t.nummer.isNotEmpty) 'Nr. ${t.nummer}',
    if (t.kinokasse) 'KK',
  ].join(' · ');

  Widget _kontrolle(EinrichtungImport e) {
    final bool ohneKk =
        _neueTerminals.isNotEmpty &&
        !_neueTerminals.any((TerminalEintrag t) => t.kinokasse);
    return Column(
      key: const ValueKey<String>('einrichtung_kontrolle'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (e.kino.id != widget.aktiveKinoId)
          _hinweisRot(
            'Achtung: Der Text gilt für ${e.kino.name}, in der App ist '
            'gerade ${widget.aktiveKinoName} gewählt.',
          ),
        if (e.live)
          _hinweisRot(
            AppVariante.istTestApp
                ? 'Live-Daten: Sie werden nur gespeichert. Diese Test-App '
                      'sendet weiter an die Sandbox.'
                : 'Livesystem: Abrechnungen gehen danach an das echte '
                      'Flurbocash.',
          ),
        if (!e.live && _bisherLive)
          _hinweisRot(
            'Achtung: ${e.kino.name} sendet bisher ans Livesystem. Danach '
            'gehen Abrechnungen nur noch an die Sandbox (Test), nicht mehr '
            'an das echte Flurbocash.',
          ),
        _zeile('Standort', '${e.kino.name} (${e.kino.kuerzel})'),
        _zeile('Flurbocash-System', e.live ? 'Livesystem' : 'Sandbox'),
        _zeile('Flurbocash-Adresse', e.url),
        _zeile(
          'Flurbocash API-Key',
          e.apiKey == null ? null : _gekuerzt(e.apiKey!),
        ),
        _zeile('location_id', e.locationId?.toString()),
        _zeile(
          'TIDs',
          _neueTerminals.isEmpty
              ? null
              : _neueTerminals.map(_terminalText).join('\n'),
        ),
        if (ohneKk)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(
              'Kein Terminal hat den KK-Haken. Hängt eins an der '
              'Kinokasse, danach bei "TIDs" anhaken.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
          ),
        _zeile(
          'Wechselgeldbestand',
          e.wechselgeldCent == null
              ? null
              : TagesabschlussFormatierung.formatiereEuro(e.wechselgeldCent!),
        ),
        _zeile(
          'Belegscan Anthropic API-Key',
          e.anthropicKey == null ? null : _gekuerzt(e.anthropicKey!),
        ),
        // Nur zur Information, die App kann das WLAN nicht einstellen.
        if (e.wlanName != null)
          _zeile('WLAN der Kasse (am Handy von Hand verbinden)', e.wlanName),
      ],
    );
  }

  Widget _eingabe() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          _qrMoeglich
              ? 'QR-Code des Standorts fotografieren oder den '
                    'Einrichtungstext hier einfügen. Gespeichert wird erst '
                    'nach der Kontrolle im nächsten Schritt.'
              : 'Einrichtungstext des Standorts hier einfügen. Gespeichert '
                    'wird erst nach der Kontrolle im nächsten Schritt.',
        ),
        const SizedBox(height: 12),
        if (_qrMoeglich) ...<Widget>[
          OutlinedButton.icon(
            onPressed: _qrLaeuft ? null : _qrFotografieren,
            icon: const Icon(Icons.qr_code_scanner),
            label: Text(
              _qrLaeuft ? 'QR-Code wird gelesen …' : 'QR-Code fotografieren',
            ),
          ),
          const SizedBox(height: 12),
        ],
        TextField(
          controller: _textCtrl,
          minLines: 4,
          maxLines: 8,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: null,
          smartDashesType: SmartDashesType.disabled,
          smartQuotesType: SmartQuotesType.disabled,
          style: const TextStyle(fontSize: 12),
          decoration: InputDecoration(
            border: const OutlineInputBorder(),
            hintText: EinrichtungImport.kopfzeile,
            errorText: _fehler,
            errorMaxLines: 4,
          ),
          onChanged: (_) {
            if (_fehler != null) setState(() => _fehler = null);
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final EinrichtungImport? gelesen = _gelesen;
    return AlertDialog(
      title: Text(
        gelesen == null ? 'Einrichtung einfügen' : 'Werte kontrollieren',
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: gelesen == null ? _eingabe() : _kontrolle(gelesen),
        ),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Abbrechen'),
        ),
        if (gelesen == null)
          ElevatedButton(onPressed: _pruefen, child: const Text('Prüfen'))
        else
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(gelesen),
            child: const Text('Übernehmen'),
          ),
      ],
    );
  }
}
