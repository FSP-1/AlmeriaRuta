import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:almeriarutav02/features/map/services/stop_loader_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('StopLoaderService.parseCsvData', () {
    test('parses semicolon CSV and links stops to ordered line routes', () {
      const stopsCsv = '''
numero;nombre;longitud;latitud
1;Primera;-2.46;36.84
2;Segunda;-2.45;36.85
3;Tercera;-2.44;36.86
''';
      const lineStopsCsv = '''
linea;idParada;idSiguiente
1;1;2
1;2;3
''';

      final result = StopLoaderService.parseCsvData(stopsCsv, lineStopsCsv);

      expect(result.stops, hasLength(3));
      expect(result.stops.first.lineIds, {'1'});
      expect(result.lines, hasLength(1));
      expect(result.lines.single.name, 'Línea 1');
      expect(result.lines.single.routes.single.stops.map((stop) => stop.id), [
        '1',
        '2',
        '3',
      ]);
    });

    test(
      'keeps a closed route ordered without duplicating its starting stop',
      () {
        const stopsCsv = '''
numero;nombre;longitud;latitud
1;Primera;-2.46;36.84
2;Segunda;-2.45;36.85
''';
        const lineStopsCsv = '''
linea;idParada;idSiguiente
1;1;2
1;2;1
''';

        final result = StopLoaderService.parseCsvData(stopsCsv, lineStopsCsv);

        expect(result.lines.single.routes.single.stops.map((stop) => stop.id), [
          '1',
          '2',
        ]);
      },
    );

    test('accepts the route CSV before the stop CSV', () {
      const stopsCsv = '''
numero;nombre;longitud;latitud
1;Primera;-2.46;36.84
2;Segunda;-2.45;36.85
''';
      const lineStopsCsv = '''
linea;idParada;idSiguiente
1;1;2
''';

      final result = StopLoaderService.parseCsvData(lineStopsCsv, stopsCsv);

      expect(result.lines.single.id, '1');
      expect(result.stops, hasLength(2));
    });

    test('loads bundled stops and named routes as local map data', () async {
      SharedPreferences.setMockInitialValues({});
      final result = await StopLoaderService().load();

      expect(result.stops, hasLength(388));
      expect(result.lines, hasLength(16));
      expect(result.lines.every((line) => line.stops.isNotEmpty), isTrue);
      expect(result.lines.first.name, 'L1');
      expect(
        result.lines.first.fullName,
        'Rambla, Celia Viñas - Rambla, Celia Viñas',
      );
      expect(result.lines.first.routes.first.stops.first.id, '478');
    });

    test('rejects invalid coordinates instead of creating bad map markers', () {
      const stopsCsv = '''
numero;nombre;longitud;latitud
1;Parada;200;36.84
''';
      const lineStopsCsv = '''
linea;idParada;idSiguiente
1;1;1
''';

      expect(
        () => StopLoaderService.parseCsvData(stopsCsv, lineStopsCsv),
        throwsFormatException,
      );
    });
  });
}
