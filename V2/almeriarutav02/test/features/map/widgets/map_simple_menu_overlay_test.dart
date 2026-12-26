import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:almeriarutav02/features/map/widgets/map_simple_menu_overlay.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('menu opens the local bus lines screen', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MapSimpleMenuOverlay(isOpen: true, onClose: _noop),
        ),
      ),
    );

    await tester.tap(find.text('Líneas de autobús'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump();

    expect(find.text('Lineas de Autobus'), findsOneWidget);
    expect(find.text('Frecuencia:'), findsNothing);
  });
}

void _noop() {}
