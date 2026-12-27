import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// Fängt langes Drücken auf ein Eingabefeld ab, bevor Flutter es tut
/// (dort nach 500 ms). Sonst zeigt das iPhone eine Lupe und einen Cursor,
/// der dem Finger folgt und Ziffern vertauschen kann.
///
/// Bewusst nicht über enableInteractiveSelection: false gelöst: Das
/// schaltet im Browser auch das Markieren beim Sprung per "Weiter" ab,
/// eine neue Eingabe hinge sich dann an den alten Betrag an.
class OhneLangesDruecken extends StatelessWidget {
  const OhneLangesDruecken({super.key, required this.child});

  static const Duration _dauer = Duration(milliseconds: 400);

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      gestures: <Type, GestureRecognizerFactory>{
        LongPressGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
              () => LongPressGestureRecognizer(duration: _dauer),
              (LongPressGestureRecognizer erkenner) {
                // Langsames Tippen soll das Feld trotzdem öffnen.
                erkenner.onLongPressUp = () => _oeffneTastatur(context);
              },
            ),
      },
      child: child,
    );
  }

  static void _oeffneTastatur(BuildContext context) {
    if (!context.mounted) return;
    void suche(Element element) {
      if (element is StatefulElement && element.state is EditableTextState) {
        (element.state as EditableTextState).requestKeyboard();
        return;
      }
      element.visitChildElements(suche);
    }

    context.visitChildElements(suche);
  }
}
