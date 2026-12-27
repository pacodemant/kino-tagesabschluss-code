import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kino_bar_app/widgets/betrag_cent_eingabefeld.dart';
import 'package:kino_bar_app/widgets/ganzzahl_eingabefeld.dart';

void main() {
  final Map<String, Widget Function(TextEditingController, FocusNode)> felder =
      <String, Widget Function(TextEditingController, FocusNode)>{
        'GanzzahlEingabefeld': (TextEditingController c, FocusNode f) =>
            GanzzahlEingabefeld(
              textController: c,
              focusNode: f,
              onChanged: (_) {},
            ),
        'BetragCentEingabefeld': (TextEditingController c, FocusNode f) =>
            BetragCentEingabefeld(
              textController: c,
              focusNode: f,
              hinweisText: '0,00',
              onChanged: (_) {},
            ),
      };

  felder.forEach((
    String name,
    Widget Function(TextEditingController, FocusNode) baue,
  ) {
    group(name, () {
      late TextEditingController text;
      late FocusNode fokus;

      setUp(() {
        text = TextEditingController(text: '2,35');
        fokus = FocusNode();
      });
      tearDown(() {
        text.dispose();
        fokus.dispose();
      });

      Future<void> starte(WidgetTester tester) => tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(width: 172, child: baue(text, fokus)),
            ),
          ),
        ),
      );

      Future<void> drueckeLange(WidgetTester tester) async {
        final TestGesture finger = await tester.startGesture(
          tester.getCenter(find.byType(EditableText)),
        );
        for (int i = 0; i < 16; i++) {
          await tester.pump(const Duration(milliseconds: 50));
        }
        final EditableTextState eingabe = tester.state<EditableTextState>(
          find.byType(EditableText),
        );
        expect(find.byType(RawMagnifier), findsNothing);
        expect(eingabe.renderEditable.floatingCursorOn, isFalse);
        await finger.up();
        await tester.pump(const Duration(milliseconds: 400));
      }

      testWidgets(
        'langes Drücken: keine Lupe, Feld geht trotzdem auf',
        (WidgetTester tester) async {
          await starte(tester);
          // Erst ohne Fokus, dann im schon aktiven Feld.
          await drueckeLange(tester);
          expect(fokus.hasFocus, isTrue);
          expect(tester.testTextInput.isVisible, isTrue);
          await drueckeLange(tester);
          expect(fokus.hasFocus, isTrue);
          expect(text.text, '2,35');
          expect(text.selection.isCollapsed, isTrue);
        },
        variant: const TargetPlatformVariant(<TargetPlatform>{
          TargetPlatform.iOS,
          TargetPlatform.android,
        }),
      );

      // Flutter markiert beim Sprung per Code im Browser und am Desktop.
      // Im Test steht macOS stellvertretend für den Browser.
      testWidgets('Sprung per "Weiter" markiert den alten Wert', (
        WidgetTester tester,
      ) async {
        await starte(tester);
        fokus.requestFocus();
        await tester.pump();
        expect(
          text.selection,
          const TextSelection(baseOffset: 0, extentOffset: 4),
        );
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    });
  });
}
