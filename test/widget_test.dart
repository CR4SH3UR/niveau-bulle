// Test de démarrage du niveau à bulle.

import 'package:flutter_test/flutter_test.dart';

import 'package:niveau_bulle/main.dart';

void main() {
  testWidgets('L\'application démarre et affiche le niveau', (tester) async {
    await tester.pumpWidget(const NiveauBulleApp());
    await tester.pump();

    // Le titre et les commandes principales sont présents (locale par défaut : en).
    expect(find.text('Bubble Level'), findsOneWidget);
    expect(find.text('Calibrate'), findsOneWidget);
    expect(find.text('Freeze'), findsOneWidget);
  });
}
