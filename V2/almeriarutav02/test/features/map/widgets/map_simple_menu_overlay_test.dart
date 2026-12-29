import 'package:material_ui/material_ui.dart';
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

  testWidgets('shows the shared FSP copyright footer at the menu bottom', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: MapSimpleMenuOverlay(isOpen: true, onClose: _noop),
        ),
      ),
    );

    final footer = find.text('© 2026–2027 Franco Sergio Pereyra · FSP.org');
    expect(footer, findsOneWidget);
    expect(
      tester.getTopLeft(footer).dy,
      greaterThan(tester.getTopLeft(find.byType(ListTile)).dy),
    );
    expect(
      tester.getBottomRight(footer).dy,
      greaterThan(tester.getSize(find.byType(Scaffold)).height - 80),
    );
  });
}

void _noop() {}
