import 'package:flutter/material.dart';
import 'package:kino_bar_app/theme/app_farben.dart';

/// Kleines "Test"-Badge für Verlauf-Liste und Verlauf-Detail (Run 539):
/// Das Kino sendet inzwischen ans Livesystem, dieser Eintrag stammt noch
/// aus der Sandbox. Steht statt "Gesendet"/"Noch nicht gesendet", weil
/// beides hier in die Irre führt.
class TestBadge extends StatelessWidget {
  const TestBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppFarben.fokusFarbe,
        borderRadius: BorderRadius.circular(4),
      ),
      child: const Text(
        'Test',
        style: TextStyle(
          color: Colors.black87,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
