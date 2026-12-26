import 'package:flutter/foundation.dart';
import 'package:latlong2/latlong.dart';

import '../../../shared/services/line_models.dart';
import '../../map/models/zone_model.dart';
import '../../map/services/stop_loader_service.dart';
import '../models/stop_popup_model.dart';

class LinesViewModel extends ChangeNotifier {
  final StopLoaderService _dataLoader;

  LinesViewModel({StopLoaderService? dataLoader})
    : _dataLoader = dataLoader ?? StopLoaderService();

  List<LineModel> _lines = [];
  List<StopModel> _allStops = [];
  final Map<String, Set<String>> _stopToLineIds = {};
  bool _isLoading = false;
  String? _error;

  List<LineModel> get lines => _lines;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadLines({bool forceRefresh = false}) async {
    if (_isLoading || (!forceRefresh && _lines.isNotEmpty)) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _dataLoader.load();
      _lines = data.lines;
      _allStops = data.stops;
      _stopToLineIds.clear();
      for (final stop in _allStops) {
        _stopToLineIds[stop.id] = stop.lineIds;
      }
    } catch (error) {
      _error = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<StopModel>> getLineStops(String lineId) async {
    for (final line in _lines) {
      if (line.id == lineId) return line.stops;
    }
    throw StateError('No se encontró la línea "$lineId".');
  }

  Future<List<LineModel>> getLinesPassingStop(
    StopModel stop,
    LineModel currentLine,
  ) async {
    final lineIds = <String>{...?_stopToLineIds[stop.id], currentLine.id};
    final matches = _lines.where((line) => lineIds.contains(line.id)).toList();
    if (matches.isNotEmpty) return matches;

    const distance = Distance();
    final nearbyLineIds = <String>{currentLine.id};
    for (final candidate in _allStops) {
      if (candidate.name.trim().toLowerCase() !=
          stop.name.trim().toLowerCase()) {
        continue;
      }
      final meters = distance.as(
        LengthUnit.Meter,
        LatLng(candidate.lat, candidate.lon),
        LatLng(stop.lat, stop.lon),
      );
      if (meters <= 60) nearbyLineIds.addAll(candidate.lineIds);
    }
    final nearbyMatches = _lines
        .where((line) => nearbyLineIds.contains(line.id))
        .toList();
    return nearbyMatches.isEmpty ? [currentLine] : nearbyMatches;
  }

  Future<StopPopupModel> buildStopPopupData(
    StopModel stop,
    LineModel currentLine, {
    List<StopModel>? aggregatedStops,
  }) async {
    final passingLines = aggregatedStops != null && aggregatedStops.isNotEmpty
        ? resolveLinesPassingStopUsingMapData(
            stop,
            currentLine,
            aggregatedStops,
          )
        : await getLinesPassingStop(stop, currentLine);
    final zone = AlmeriaZones.findZoneByLatLng(LatLng(stop.lat, stop.lon));

    return StopPopupModel(
      stop: stop,
      zoneName: zone?.name ?? 'Sin zona definida',
      passingLines: passingLines,
    );
  }

  List<LineModel> resolveLinesPassingStopUsingMapData(
    StopModel stop,
    LineModel currentLine,
    List<StopModel> aggregatedStops,
  ) {
    final byId = aggregatedStops.where((item) => item.id == stop.id).toList();
    StopModel? matched = byId.isNotEmpty ? byId.first : null;

    if (matched == null) {
      const distance = Distance();
      final nearbyName = aggregatedStops.where((candidate) {
        if (candidate.name.trim().toLowerCase() !=
            stop.name.trim().toLowerCase()) {
          return false;
        }
        final meters = distance.as(
          LengthUnit.Meter,
          LatLng(candidate.lat, candidate.lon),
          LatLng(stop.lat, stop.lon),
        );
        return meters <= 60;
      }).toList();
      if (nearbyName.isNotEmpty) matched = nearbyName.first;
    }

    if (matched == null || matched.lineIds.isEmpty) return [currentLine];

    final ids = <String>{...matched.lineIds, currentLine.id};
    final matchingLines = _lines
        .where((line) => ids.contains(line.id))
        .toList();
    return matchingLines.isEmpty ? [currentLine] : matchingLines;
  }
}
