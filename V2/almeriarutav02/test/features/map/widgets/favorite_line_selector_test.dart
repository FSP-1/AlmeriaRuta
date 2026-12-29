import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:almeriarutav02/features/map/widgets/favorite_line_selector.dart';
import 'package:almeriarutav02/shared/services/line_models.dart';

LineModel _line() => LineModel(
  id: 'L1',
  name: 'Línea 1',
  fullName: 'Línea 1',
  description: 'Centro',
  frequency: 'Cada 20 minutos',
  firstService: '06:30',
  lastService: '22:30',
  totalStops: 1,
  stops: const [],
);

void main() {
  testWidgets('onboarding line choices do not show service frequency', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FavoriteLineSelector(lines: [_line()], onLineSelected: (_) {}),
        ),
      ),
    );

    expect(find.text('Cada 20 minutos'), findsNothing);
  });
}
