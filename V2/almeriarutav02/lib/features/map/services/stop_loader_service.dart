import 'dart:convert';

import 'package:csv/csv.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/services/line_models.dart';

class StopLoaderService {
  static const _importedDataKey = 'offline_map_line_data_v2';
  static const _legacyImportedCsvKey = 'offline_map_csv_dataset_v1';
  static const _stopsAsset = 'assets/data/Paradas.csv';
  static const _routesAsset = 'assets/data/todas_las_lineas.json';

  Future<({List<LineModel> lines, List<StopModel> stops})> load() async {
    final prefs = await SharedPreferences.getInstance();
    final imported = prefs.getString(_importedDataKey);
    if (imported != null) {
      final dataset = jsonDecode(imported) as Map<String, dynamic>;
      return parseLocalData(
        dataset['stops'] as String,
        dataset['routes'] as String,
      );
    }

    final legacyImported = prefs.getString(_legacyImportedCsvKey);
    final routesJson = await rootBundle.loadString(_routesAsset);
    if (legacyImported != null) {
      final dataset = jsonDecode(legacyImported) as Map<String, dynamic>;
      return parseLocalData(dataset['stops'] as String, routesJson);
    }

    final stopsCsv = await rootBundle.loadString(_stopsAsset);
    return parseLocalData(stopsCsv, routesJson);
  }

  static ({List<LineModel> lines, List<StopModel> stops}) parseCsvData(
    String firstCsv,
    String secondCsv,
  ) {
    const stopHeaders = {'numero', 'nombre', 'longitud', 'latitud'};
    const lineHeaders = {'linea', 'idparada', 'idsiguiente'};
    late final String stopsCsv;
    late final String lineStopsCsv;
    if (_hasHeaders(firstCsv, stopHeaders) &&
        _hasHeaders(secondCsv, lineHeaders)) {
      stopsCsv = firstCsv;
      lineStopsCsv = secondCsv;
    } else if (_hasHeaders(firstCsv, lineHeaders) &&
        _hasHeaders(secondCsv, stopHeaders)) {
      stopsCsv = secondCsv;
      lineStopsCsv = firstCsv;
    } else {
      throw const FormatException(
        'Selecciona un CSV de paradas y otro de recorridos.',
      );
    }

    final stopsById = _parseStops(stopsCsv);
    final lineRows = _parseTable(lineStopsCsv, const {
      'linea',
      'idparada',
      'idsiguiente',
    });

    final edgesByLine = <String, List<({String from, String to})>>{};
    final lineIdsByStopId = <String, Set<String>>{};
    for (final row in lineRows) {
      final lineId = row['linea']!;
      final from = row['idparada']!;
      final to = row['idsiguiente']!;
      if (lineId.isEmpty && from.isEmpty && to.isEmpty) continue;
      if (lineId.isEmpty || from.isEmpty || to.isEmpty) {
        throw const FormatException(
          'El CSV de recorridos contiene una fila incompleta.',
        );
      }
      edgesByLine.putIfAbsent(lineId, () => []).add((from: from, to: to));
      if (stopsById.containsKey(from)) {
        lineIdsByStopId.putIfAbsent(from, () => <String>{}).add(lineId);
      }
      if (stopsById.containsKey(to)) {
        lineIdsByStopId.putIfAbsent(to, () => <String>{}).add(lineId);
      }
    }
    if (edgesByLine.isEmpty) {
      throw const FormatException('El CSV de recorridos no contiene datos.');
    }

    final lines = <LineModel>[];
    for (final entry in edgesByLine.entries) {
      final edges = entry.value;
      final outgoing = <String, List<int>>{};
      final incoming = <String>{};
      for (var index = 0; index < edges.length; index++) {
        final edge = edges[index];
        outgoing.putIfAbsent(edge.from, () => []).add(index);
        incoming.add(edge.to);
      }
      for (final from in outgoing.keys) {
        if (outgoing[from]!.length > 1) {
          throw FormatException(
            'La línea ${entry.key} tiene más de un siguiente para la parada $from.',
          );
        }
      }

      final consumedEdges = <int>{};
      List<StopModel> walk(String start) {
        final route = <StopModel>[];
        final visitedStops = <String>{};
        var current = start;
        while (visitedStops.add(current)) {
          final stop = stopsById[current];
          if (stop != null) route.add(stop);

          final edgeIndex = outgoing[current]?.firstOrNull;
          if (edgeIndex == null || !consumedEdges.add(edgeIndex)) break;
          current = edges[edgeIndex].to;
        }
        return route;
      }

      final routeStops = <List<StopModel>>[];
      for (final start in outgoing.keys.where((id) => !incoming.contains(id))) {
        final route = walk(start);
        if (route.length > 1) routeStops.add(route);
      }
      for (var index = 0; index < edges.length; index++) {
        if (consumedEdges.contains(index)) continue;
        final route = walk(edges[index].from);
        if (route.length > 1) routeStops.add(route);
      }
      if (routeStops.isEmpty) {
        throw FormatException(
          'No hay recorridos válidos para la línea ${entry.key}.',
        );
      }

      final routes = [
        for (var index = 0; index < routeStops.length; index++)
          LineRouteModel(
            name: 'Recorrido ${index + 1}',
            stops: [
              for (final stop in routeStops[index])
                stop.copyWith(
                  lineIds: lineIdsByStopId[stop.id] ?? const <String>{},
                ),
            ],
          ),
      ];
      final allLineStops = routes.expand((route) => route.stops).toList();
      lines.add(
        LineModel(
          id: entry.key,
          name: 'Línea ${entry.key}',
          fullName: 'Línea ${entry.key}',
          description: 'Datos locales del mapa',
          frequency: 'No disponible',
          firstService: '--:--',
          lastService: '--:--',
          totalStops: allLineStops.map((stop) => stop.id).toSet().length,
          routes: routes,
          stops: allLineStops,
        ),
      );
    }

    final stops = stopsById.values
        .map(
          (stop) => stop.copyWith(
            lineIds: lineIdsByStopId[stop.id] ?? const <String>{},
          ),
        )
        .toList();
    return (lines: lines, stops: stops);
  }

  static ({List<LineModel> lines, List<StopModel> stops}) parseLocalData(
    String stopsCsv,
    String routesJson,
  ) {
    final stopsById = _parseStops(stopsCsv);
    final decoded = jsonDecode(routesJson);
    if (decoded is! Map<String, dynamic> || decoded['lineas'] is! List) {
      throw const FormatException(
        'El JSON de líneas debe contener la lista "lineas".',
      );
    }

    final lineIdsByStopId = <String, Set<String>>{};
    final lineDefinitions = <_LineDefinition>[];
    final usedLineIds = <String>{};

    for (final rawLine in decoded['lineas'] as List) {
      if (rawLine is! Map<String, dynamic>) {
        throw const FormatException('El JSON contiene una línea no válida.');
      }

      final sourceId = _cleanId(rawLine['linea']);
      final lineId = _normalizeLineId(sourceId);
      if (sourceId.isEmpty || lineId.isEmpty || !usedLineIds.add(lineId)) {
        throw FormatException('Identificador de línea no válido: "$sourceId".');
      }

      final rawRoutes = rawLine['rutas'];
      if (rawRoutes is! List) {
        throw FormatException(
          'La línea "$sourceId" no contiene rutas válidas.',
        );
      }

      final routeDefinitions = <_RouteDefinition>[];
      for (var routeIndex = 0; routeIndex < rawRoutes.length; routeIndex++) {
        final rawRoute = rawRoutes[routeIndex];
        if (rawRoute is! Map<String, dynamic>) {
          throw FormatException(
            'La línea "$sourceId" contiene una ruta no válida.',
          );
        }

        final sourceRouteName = rawRoute['ruta']?.toString().trim() ?? '';
        final routeName = sourceRouteName.isEmpty
            ? 'Ruta ${routeIndex + 1}'
            : _titleCase(sourceRouteName);
        final rawStops = rawRoute['paradas'];
        if (rawStops is! List) {
          throw FormatException(
            'La ruta "$routeName" de la línea "$sourceId" no contiene paradas.',
          );
        }

        final routeStopIds = <String>[];
        for (final rawStop in rawStops) {
          if (rawStop is! Map<String, dynamic>) {
            throw FormatException(
              'La ruta "$routeName" contiene una parada no válida.',
            );
          }
          final stopId = _cleanId(rawStop['id']);
          if (stopsById.containsKey(stopId)) {
            routeStopIds.add(stopId);
            lineIdsByStopId.putIfAbsent(stopId, () => <String>{}).add(lineId);
          }
        }

        if (routeStopIds.isNotEmpty) {
          routeDefinitions.add(
            _RouteDefinition(name: routeName, stopIds: routeStopIds),
          );
        }
      }

      if (routeDefinitions.isNotEmpty) {
        lineDefinitions.add(
          _LineDefinition(
            id: lineId,
            name: sourceId,
            fullName: routeDefinitions.first.name,
            routes: routeDefinitions,
          ),
        );
      }
    }

    if (lineDefinitions.isEmpty) {
      throw const FormatException(
        'El JSON no contiene rutas que coincidan con las paradas del CSV.',
      );
    }

    final lines = [
      for (final definition in lineDefinitions)
        LineModel(
          id: definition.id,
          name: definition.name,
          fullName: definition.fullName,
          description: 'Servicio urbano Almería',
          frequency: 'No disponible',
          firstService: '--:--',
          lastService: '--:--',
          totalStops: definition.routes
              .expand((route) => route.stopIds)
              .toSet()
              .length,
          routes: [
            for (final route in definition.routes)
              LineRouteModel(
                name: route.name,
                stops: [
                  for (final stopId in route.stopIds)
                    stopsById[stopId]!.copyWith(
                      lineIds: lineIdsByStopId[stopId] ?? const <String>{},
                    ),
                ],
              ),
          ],
          stops: [
            for (final stopId in definition.routes.expand(
              (route) => route.stopIds,
            ))
              stopsById[stopId]!.copyWith(
                lineIds: lineIdsByStopId[stopId] ?? const <String>{},
              ),
          ],
        ),
    ];

    final stops = stopsById.values
        .map(
          (stop) => stop.copyWith(
            lineIds: lineIdsByStopId[stop.id] ?? const <String>{},
          ),
        )
        .toList();
    return (lines: lines, stops: stops);
  }

  static Map<String, StopModel> _parseStops(String stopsCsv) {
    final rows = _parseTable(stopsCsv, const {
      'numero',
      'nombre',
      'longitud',
      'latitud',
    });
    final stopsById = <String, StopModel>{};
    for (final row in rows) {
      final id = _cleanId(row['numero']);
      final name = row['nombre']!;
      final longitude = double.tryParse(row['longitud']!);
      final latitude = double.tryParse(row['latitud']!);
      if (id.isEmpty ||
          name.isEmpty ||
          longitude == null ||
          latitude == null ||
          !longitude.isFinite ||
          !latitude.isFinite ||
          longitude < -180 ||
          longitude > 180 ||
          latitude < -90 ||
          latitude > 90) {
        throw FormatException('Datos de parada no válidos para el id "$id".');
      }
      if (stopsById.containsKey(id)) {
        throw FormatException(
          'El CSV contiene el id de parada duplicado "$id".',
        );
      }
      stopsById[id] = StopModel(
        id: id,
        name: name,
        lat: latitude,
        lon: longitude,
        zone: 'A',
      );
    }

    if (stopsById.isEmpty) {
      throw const FormatException('El CSV de paradas no contiene datos.');
    }
    return stopsById;
  }

  static String _cleanId(dynamic value) {
    final text = value?.toString().trim() ?? '';
    final numeric = double.tryParse(text);
    if (numeric != null &&
        numeric.isFinite &&
        numeric == numeric.truncateToDouble()) {
      return numeric.toInt().toString();
    }
    return text;
  }

  static String _normalizeLineId(String value) {
    return _cleanId(value)
        .replaceFirst(RegExp(r'^L', caseSensitive: false), '');
  }

  static String _titleCase(String value) {
    return value
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join(' ');
  }

  static bool _hasHeaders(String csv, Set<String> requiredHeaders) {
    final rows = Csv(fieldDelimiter: ';', autoDetect: false).decode(csv);
    if (rows.isEmpty) return false;
    final headers = rows.first.map(_normalizeHeader).toSet();
    return requiredHeaders.every(headers.contains);
  }

  static List<Map<String, String>> _parseTable(
    String csv,
    Set<String> requiredHeaders,
  ) {
    final rows = Csv(fieldDelimiter: ';', autoDetect: false).decode(csv);
    if (rows.isEmpty) throw const FormatException('El CSV está vacío.');

    final headers = rows.first.map((value) {
      return _normalizeHeader(value);
    }).toList();
    if (!requiredHeaders.every(headers.contains)) {
      throw FormatException(
        'Cabeceras CSV no válidas. Se esperaban: ${requiredHeaders.join(', ')}.',
      );
    }

    return [
      for (final row in rows.skip(1))
        if (row.any((value) => value.toString().trim().isNotEmpty))
          {
            for (final header in requiredHeaders)
              header: row.length > headers.indexOf(header)
                  ? row[headers.indexOf(header)].toString().trim()
                  : '',
          },
    ];
  }

  static String _normalizeHeader(dynamic value) {
    return value.toString().trim().replaceFirst('\uFEFF', '').toLowerCase();
  }
}

class _LineDefinition {
  final String id;
  final String name;
  final String fullName;
  final List<_RouteDefinition> routes;

  const _LineDefinition({
    required this.id,
    required this.name,
    required this.fullName,
    required this.routes,
  });
}

class _RouteDefinition {
  final String name;
  final List<String> stopIds;

  const _RouteDefinition({required this.name, required this.stopIds});
}
