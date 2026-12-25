import 'package:flutter/material.dart';

/// Eingabefeld für geheime Schlüssel (API-Keys) in den Einstellungen
/// (seit Run 517). Standardmäßig verdeckt wie ein Passwort; das
/// Augen-Symbol rechts schaltet zwischen verdeckt und lesbar um.
/// Beim Verlassen der Einstellungen ist der Key wieder verdeckt, weil
/// der Zustand nur im Controller der Seite lebt.
///
/// Run 532: Bewusst OHNE obscureText (wie PinEingabefeld): Sonst ist es für
/// den Browser ein Passwortfeld, in das er ein gespeichertes Passwort
/// eintragen kann. Der Key wäre dann sofort überschrieben. Verdeckt wird
/// nur die Anzeige, siehe [KeyController].
class KeyEingabefeld extends StatefulWidget {
  const KeyEingabefeld({
    super.key,
    required this.controller,
    required this.labelText,
    required this.onChanged,
    this.focusNode,
    this.helperText,
    this.isDense = false,
    this.onEditingComplete,
  });

  final KeyController controller;
  final String labelText;
  final VoidCallback onChanged;
  final FocusNode? focusNode;
  final String? helperText;
  final bool isDense;
  final VoidCallback? onEditingComplete;

  @override
  State<KeyEingabefeld> createState() => _KeyEingabefeldState();
}

class _KeyEingabefeldState extends State<KeyEingabefeld> {
  @override
  Widget build(BuildContext context) {
    final bool lesbar = widget.controller.lesbar;
    return TextField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      // null = im Browser autocomplete="off".
      autofillHints: null,
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: widget.labelText,
        helperText: widget.helperText,
        isDense: widget.isDense,
        suffixIcon: IconButton(
          tooltip: lesbar ? 'Key verdecken' : 'Key anzeigen',
          icon: Icon(lesbar ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(
            () => widget.controller.lesbar = !lesbar,
          ),
        ),
      ),
      onChanged: (_) => widget.onChanged(),
      onEditingComplete: widget.onEditingComplete,
    );
  }
}

/// Zeigt statt des Keys Punkte an, solange [lesbar] false ist; [text]
/// bleibt immer die echte Eingabe.
class KeyController extends TextEditingController {
  KeyController({super.text});

  bool _lesbar = false;
  bool get lesbar => _lesbar;
  set lesbar(bool wert) {
    if (wert == _lesbar) return;
    _lesbar = wert;
    notifyListeners();
  }

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) => _lesbar
      ? super.buildTextSpan(
          context: context,
          style: style,
          withComposing: withComposing,
        )
      : TextSpan(style: style, text: '•' * text.length);
}
