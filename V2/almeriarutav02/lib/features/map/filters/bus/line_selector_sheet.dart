import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../shared/services/line_models.dart';
import '../../../../shared/services/line_search_utils.dart';
import '../../../../shared/widgets/app_search_field.dart';
import '../../models/favorite_model.dart';
import '../../models/filter_mode.dart';
import '../../viewmodels/favorites_viewmodel.dart';
import '../../viewmodels/map_viewmodel.dart';

Future<void> showLineSelectorSheet({
  required BuildContext context,
  required MapViewModel mapViewModel,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.white,
    builder: (_) => ChangeNotifierProvider(
      create: (_) => FavoritesViewModel()..load(),
      child: _LineSelectorSheet(mapViewModel: mapViewModel),
    ),
  );
}

class _LineSelectorSheet extends StatefulWidget {
  final MapViewModel mapViewModel;

  const _LineSelectorSheet({required this.mapViewModel});

  @override
  State<_LineSelectorSheet> createState() => _LineSelectorSheetState();
}

class _LineSelectorSheetState extends State<_LineSelectorSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleFavorite(
    FavoritesViewModel favoritesViewModel,
    LineModel line,
  ) async {
    if (favoritesViewModel.isFavorite(line.id, FavoriteType.line)) {
      await favoritesViewModel.remove(line.id, FavoriteType.line);
    } else {
      await favoritesViewModel.add(
        FavoriteModel(id: line.id, name: line.name, type: FavoriteType.line),
      );
    }
    await widget.mapViewModel.refreshFavoriteStops();
  }

  Future<void> _toggleRouteFavorite(
    FavoritesViewModel favoritesViewModel,
    LineModel line,
    int routeIndex,
  ) async {
    final route = line.routes[routeIndex];
    final favoriteId = _routeFavoriteId(line.id, routeIndex);
    if (favoritesViewModel.isFavorite(favoriteId, FavoriteType.route)) {
      await favoritesViewModel.remove(favoriteId, FavoriteType.route);
    } else {
      await favoritesViewModel.add(
        FavoriteModel(
          id: favoriteId,
          name: '${line.name} · ${route.name}',
          type: FavoriteType.route,
          lineId: line.id,
          routeIndex: routeIndex,
        ),
      );
    }
    await widget.mapViewModel.refreshFavoriteStops();
  }

  String _routeFavoriteId(String lineId, int routeIndex) {
    return 'route:$lineId:$routeIndex';
  }

  @override
  Widget build(BuildContext context) {
    final filteredLines = LineSearchUtils.filterLines(
      widget.mapViewModel.lines,
      _query,
      stopMatcher: (lineId, normalizedQuery) => widget.mapViewModel.stops.any(
        (stop) =>
            stop.lineIds.contains(lineId) &&
            LineSearchUtils.normalizeText(stop.name).contains(normalizedQuery),
      ),
    );

    return Consumer<FavoritesViewModel>(
      builder: (context, favoritesViewModel, _) => SafeArea(
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.72,
          child: Column(
            children: [
              const ListTile(
                title: Text(
                  'Filtrar por línea o recorrido',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('Elige toda la línea o uno de sus recorridos'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: AppSearchField(
                  controller: _searchController,
                  autofocus: true,
                  query: _query,
                  hintText: 'Buscar línea, recorrido o parada',
                  onQueryChanged: (value) => setState(() => _query = value),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: filteredLines.isEmpty
                    ? const Center(child: Text('No hay líneas que coincidan'))
                    : ListView.builder(
                        itemCount: filteredLines.length,
                        itemBuilder: (context, index) {
                          final line = filteredLines[index];
                          final isFavorite = favoritesViewModel.isFavorite(
                            line.id,
                            FavoriteType.line,
                          );

                          return ExpansionTile(
                            leading: IconButton(
                              tooltip: isFavorite
                                  ? 'Quitar línea de favoritos'
                                  : 'Añadir línea a favoritos',
                              icon: Icon(
                                isFavorite ? Icons.star : Icons.star_border,
                                color: isFavorite ? Colors.amber : Colors.grey,
                              ),
                              onPressed: () =>
                                  _toggleFavorite(favoritesViewModel, line),
                            ),
                            title: Text('Línea ${line.name}'),
                            subtitle: Text(line.fullName),
                            children: [
                              ListTile(
                                contentPadding: const EdgeInsets.only(
                                  left: 72,
                                  right: 16,
                                ),
                                leading: const Icon(Icons.alt_route),
                                title: const Text('Toda la línea'),
                                selected:
                                    widget.mapViewModel.currentFilter.mode ==
                                        FilterMode.line &&
                                    widget.mapViewModel.currentFilter.lineId ==
                                        line.id &&
                                    widget
                                            .mapViewModel
                                            .currentFilter
                                            .routeIndex ==
                                        null,
                                onTap: () {
                                  widget.mapViewModel.setFilter(
                                    MapFilter.line(line.id),
                                  );
                                  Navigator.pop(context);
                                },
                              ),
                              for (
                                var routeIndex = 0;
                                routeIndex < line.routes.length;
                                routeIndex++
                              )
                                ListTile(
                                  contentPadding: const EdgeInsets.only(
                                    left: 72,
                                    right: 16,
                                  ),
                                  leading: const Icon(Icons.turn_right),
                                  title: Text(line.routes[routeIndex].name),
                                  subtitle: Text(
                                    '${line.routes[routeIndex].stops.length} paradas',
                                  ),
                                  trailing: IconButton(
                                    tooltip: favoritesViewModel.isFavorite(
                                      _routeFavoriteId(line.id, routeIndex),
                                      FavoriteType.route,
                                    )
                                        ? 'Quitar recorrido de favoritos'
                                        : 'Añadir recorrido a favoritos',
                                    icon: Icon(
                                      favoritesViewModel.isFavorite(
                                        _routeFavoriteId(line.id, routeIndex),
                                        FavoriteType.route,
                                      )
                                          ? Icons.star
                                          : Icons.star_border,
                                      color: favoritesViewModel.isFavorite(
                                        _routeFavoriteId(line.id, routeIndex),
                                        FavoriteType.route,
                                      )
                                          ? Colors.amber
                                          : Colors.grey,
                                    ),
                                    onPressed: () => _toggleRouteFavorite(
                                      favoritesViewModel,
                                      line,
                                      routeIndex,
                                    ),
                                  ),
                                  selected:
                                      widget.mapViewModel.currentFilter.mode ==
                                          FilterMode.line &&
                                      widget
                                              .mapViewModel
                                              .currentFilter
                                              .lineId ==
                                          line.id &&
                                      widget
                                              .mapViewModel
                                              .currentFilter
                                              .routeIndex ==
                                          routeIndex,
                                  onTap: () {
                                    widget.mapViewModel.setFilter(
                                      MapFilter.line(
                                        line.id,
                                        routeIndex: routeIndex,
                                      ),
                                    );
                                    Navigator.pop(context);
                                  },
                                ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
