import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:almeriarutav02/features/lines/viewmodels/lines_viewmodel.dart';
import 'package:almeriarutav02/features/map/models/zone_model.dart';
import 'package:almeriarutav02/features/map/services/stop_loader_service.dart';
import 'package:almeriarutav02/shared/services/line_models.dart';

void main() {
  group('LinesViewModel', () {
    test(
      'loads line routes and stop membership from the local data service',
      () async {
        final stop = StopModel(
          id: '101',
          name: 'Parada Centro',
          lat: 36.84,
          lon: -2.46,
          zone: 'A',
          lineIds: const {'1'},
        );
        final line = _line('1', 'L1', stops: [stop]);
        final vm = LinesViewModel(
          dataLoader: _MemoryStopLoaderService(lines: [line], stops: [stop]),
        );

        await vm.loadLines();

        expect(vm.error, isNull);
        expect(vm.lines.single.name, 'L1');
        expect(await vm.getLineStops('1'), [stop]);
        expect(await vm.getLinesPassingStop(stop, line), [line]);
      },
    );

    test('resolveLinesPassingStopUsingMapData falls back to current line when no lineIds', () {
      final vm = LinesViewModel();
      final currentLine = _line('L1', 'L1');
      final stop = StopModel(
        id: '100',
        name: 'Parada Centro',
        lat: 36.84,
        lon: -2.46,
        zone: 'A',
      );

      final result = vm.resolveLinesPassingStopUsingMapData(stop, currentLine, [
        stop,
      ]);

      expect(result, hasLength(1));
      expect(result.first.id, 'L1');
    });

    test('buildStopPopupData with aggregated stops populates zone and includes current line fallback', () async {
      final vm = LinesViewModel();
      final currentLine = _line('L1', 'L1');
      final stop = StopModel(
        id: '100',
        name: 'Parada Centro',
        lat: 36.8385,
        lon: -2.4630,
        zone: 'A',
      );

      final popup = await vm.buildStopPopupData(
        stop,
        currentLine,
        aggregatedStops: [
          stop.copyWith(lineIds: {'L1'}),
        ],
      );

      expect(popup.stop.id, '100');
      expect(popup.passingLines, isNotEmpty);
      expect(popup.passingLines.first.id, 'L1');
      expect(popup.zoneName, isNot('Sin zona definida'));
      expect(
        AlmeriaZones.findZoneByLatLng(const LatLng(36.8385, -2.4630)),
        isNotNull,
      );
    });

    test('resolveLinesPassingStopUsingMapData supports nearby-name matching branch', () {
      final vm = LinesViewModel();
      final currentLine = _line('L1', 'L1');
      final stop = StopModel(
        id: '100',
        name: 'Parada Centro',
        lat: 36.8400,
        lon: -2.4600,
        zone: 'A',
      );

      final result = vm.resolveLinesPassingStopUsingMapData(stop, currentLine, [
        StopModel(
          id: '200',
          name: 'Parada Centro',
          lat: 36.8402,
          lon: -2.4602,
          zone: 'A',
          lineIds: const {},
        ),
      ]);

      expect(result, hasLength(1));
      expect(result.first.id, 'L1');
    });

    test('resolveLinesPassingStopUsingMapData falls back when no id or nearby-name match', () {
      final vm = LinesViewModel();
      final currentLine = _line('L1', 'L1');
      final stop = StopModel(
        id: '100',
        name: 'Parada Centro',
        lat: 36.84,
        lon: -2.46,
        zone: 'A',
      );

      final result = vm.resolveLinesPassingStopUsingMapData(stop, currentLine, [
        StopModel(
          id: '999',
          name: 'Otra parada',
          lat: 36.90,
          lon: -2.50,
          zone: 'A',
          lineIds: const {'L2'},
        ),
      ]);

      expect(result, hasLength(1));
      expect(result.first.id, 'L1');
    });
  });
}

class _MemoryStopLoaderService extends StopLoaderService {
  final List<LineModel> lines;
  final List<StopModel> stops;

  _MemoryStopLoaderService({required this.lines, required this.stops});

  @override
  Future<({List<LineModel> lines, List<StopModel> stops})> load() async {
    return (lines: lines, stops: stops);
  }
}

LineModel _line(String id, String name, {List<StopModel> stops = const []}) {
  return LineModel(
    id: id,
    name: name,
    fullName: name,
    description: 'Linea $name',
    frequency: '15 min',
    firstService: '06:30',
    lastService: '22:30',
    totalStops: 1,
    stops: stops,
  );
}
