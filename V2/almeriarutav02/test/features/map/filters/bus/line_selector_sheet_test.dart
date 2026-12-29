import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:almeriarutav02/features/map/filters/bus/line_selector_sheet.dart';
import 'package:almeriarutav02/features/map/models/filter_mode.dart';
import 'package:almeriarutav02/features/map/services/stop_loader_service.dart';
import 'package:almeriarutav02/features/map/viewmodels/map_viewmodel.dart';
import 'package:almeriarutav02/shared/services/line_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('selects the whole line', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mapViewModel = await _createMapViewModel();

    await tester.pumpWidget(_app(mapViewModel));
    await tester.tap(find.text('Abrir filtro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Línea L1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Toda la línea'));
    await tester.pumpAndSettle();

    expect(mapViewModel.currentFilter.lineId, 'L1');
    expect(mapViewModel.currentFilter.routeIndex, isNull);
  });

  testWidgets('selects one route from a line', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mapViewModel = await _createMapViewModel();

    await tester.pumpWidget(_app(mapViewModel));
    await tester.tap(find.text('Abrir filtro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Línea L1'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hospital - Centro'));
    await tester.pumpAndSettle();

    expect(mapViewModel.currentFilter.mode, FilterMode.line);
    expect(mapViewModel.currentFilter.lineId, 'L1');
    expect(mapViewModel.currentFilter.routeIndex, 1);
  });

  testWidgets('can favorite a line from the selector', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final mapViewModel = await _createMapViewModel();

    await tester.pumpWidget(_app(mapViewModel));
    await tester.tap(find.text('Abrir filtro'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Añadir línea a favoritos'));
    await tester.pumpAndSettle();

    final favorites = (await SharedPreferences.getInstance()).getStringList(
      'favorites',
    )!;
    expect(favorites.map((item) => jsonDecode(item)['id']), contains('L1'));
  });

  testWidgets('can favorite an individual route from the selector', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final mapViewModel = await _createMapViewModel();

    await tester.pumpWidget(_app(mapViewModel));
    await tester.tap(find.text('Abrir filtro'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Línea L1'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byTooltip('Añadir recorrido a favoritos').first,
    );
    await tester.pumpAndSettle();

    final favorites = (await SharedPreferences.getInstance())
        .getStringList('favorites')!
        .map((item) => jsonDecode(item) as Map<String, dynamic>);
    final favorite = favorites.singleWhere((item) => item['type'] == 'route');

    expect(favorite['lineId'], 'L1');
    expect(favorite['routeIndex'], 0);
    expect(favorite['name'], 'L1 · Centro - Universidad');
  });
}

Widget _app(MapViewModel mapViewModel) {
  return MaterialApp(
    home: Scaffold(
      body: Builder(
        builder: (context) => TextButton(
          onPressed: () => showLineSelectorSheet(
            context: context,
            mapViewModel: mapViewModel,
          ),
          child: const Text('Abrir filtro'),
        ),
      ),
    ),
  );
}

Future<MapViewModel> _createMapViewModel() async {
  final firstStop = _stop('101');
  final secondStop = _stop('102');
  final line = LineModel(
    id: 'L1',
    name: 'L1',
    fullName: 'Centro',
    description: 'Línea local',
    frequency: 'No disponible',
    firstService: '--:--',
    lastService: '--:--',
    totalStops: 2,
    routes: [
      LineRouteModel(name: 'Centro - Universidad', stops: [firstStop]),
      LineRouteModel(name: 'Hospital - Centro', stops: [secondStop]),
    ],
    stops: [firstStop, secondStop],
  );
  final viewModel = MapViewModel(
    stopLoader: _MemoryStopLoaderService(
      lines: [line],
      stops: [firstStop, secondStop],
    ),
  );
  await viewModel.loadStops();
  return viewModel;
}

StopModel _stop(String id) {
  return StopModel(
    id: id,
    name: 'Parada $id',
    lat: 36.84,
    lon: -2.46,
    zone: 'A',
    lineIds: const {'L1'},
  );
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
