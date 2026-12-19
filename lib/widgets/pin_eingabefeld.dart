import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kino_bar_app/services/admin_pin.dart';

/// Verdecktes Feld für die Admin-PIN (Run 531).
///
/// Bewusst OHNE obscureText: Das macht im Browser ein Passwortfeld daraus,
/// in das Chrome & Co. gespeicherte Passwörter eintragen. Weil der Dialog
/// bei voller Länge sofort bestätigt, war dann kein Korrigieren möglich.
/// Verdeckt wird stattdessen nur die Anzeige (siehe [PinController]).
class PinEingabefeld extends StatefulWidget {
  const PinEingabefeld({
    super.key,
    required this.controller,
    required this.onFertig,
  });

  final PinController controller;

  /// Letzte Ziffer getippt oder Enter gedrückt.
  final ValueChanged<String> onFertig;

  @override
  State<PinEingabefeld> createState() => _PinEingabefeldState();
}

class _PinEingabefeldState extends State<PinEingabefeld> {
  int _vorherigeLaenge = 0;

  void _geaendert(String wert) {
    // Nur einzeln getippte Ziffern bestätigen automatisch. Trägt ein
    // Passwortmanager doch alles auf einmal ein, bleibt der Dialog offen
    // und der Inhalt lässt sich löschen.
    final bool einzelnGetippt = wert.length == _vorherigeLaenge + 1;
    _vorherigeLaenge = wert.length;
    if (einzelnGetippt && wert.length == AdminPin.laenge) {
      widget.onFertig(wert);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: widget.controller,
      keyboardType: TextInputType.number,
      inputFormatters: <TextInputFormatter>[
        FilteringTextInputFormatter.digitsOnly,
      ],
      maxLength: AdminPin.laenge,
      autofocus: true,
      // null = im Browser autocomplete="off".
      autofillHints: null,
      autocorrect: false,
      enableSuggestions: false,
      // Sonst ließe sich die verdeckte PIN markieren und kopieren.
      enableInteractiveSelection: false,
      decoration: const InputDecoration(hintText: 'PIN', counterText: ''),
      onChanged: _geaendert,
      onSubmitted: widget.onFertig,
    );
  }
}

/// Zeigt statt der Ziffern Punkte an; [text] bleibt die echte Eingabe.
class PinController extends TextEditingController {
  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) =>
      TextSpan(style: style, text: '•' * text.length);
}
