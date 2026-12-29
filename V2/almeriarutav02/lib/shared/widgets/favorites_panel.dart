import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../features/map/models/favorite_model.dart';
import '../../features/map/viewmodels/favorites_viewmodel.dart';

class FavoritesPanel extends StatelessWidget {
  final Future<void> Function(String lineId) onLineSelected;
  final Future<void> Function(String stopId) onStopSelected;
  final Future<void> Function(String lineId, int routeIndex)? onRouteSelected;
  final VoidCallback? onFavoritesChanged;
  final bool showTitle;
  final bool closeOnSelect;

  const FavoritesPanel({
    super.key,
    required this.onLineSelected,
    required this.onStopSelected,
    this.onRouteSelected,
    this.onFavoritesChanged,
    this.showTitle = true,
    this.closeOnSelect = false,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => FavoritesViewModel()..load(),
      child: Consumer<FavoritesViewModel>(
        builder: (context, vm, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (showTitle)
                const Text(
                  'Favoritos',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
              if (showTitle) const SizedBox(height: 12),
              Expanded(
                child: DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      const TabBar(
                        labelColor: AppTheme.primaryRed,
                        tabs: [
                          Tab(text: 'Paradas'),
                          Tab(text: 'Líneas y rutas'),
                        ],
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            _buildList(context, vm.stops),
                            _buildList(context, [...vm.lines, ...vm.routes]),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildList(BuildContext context, List<FavoriteModel> items) {
    if (items.isEmpty) {
      return const Center(child: Text('No hay favoritos'));
    }

    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, i) {
        final fav = items[i];
        return ListTile(
          leading: Icon(switch (fav.type) {
            FavoriteType.stop => Icons.location_on,
            FavoriteType.line => Icons.directions_bus,
            FavoriteType.route => Icons.alt_route,
          }, color: AppTheme.primaryRed),
          title: Text(switch (fav.type) {
            FavoriteType.stop => fav.name,
            FavoriteType.line => '${fav.id} - ${fav.name}',
            FavoriteType.route => fav.name,
          }),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.grey),
            tooltip: 'Eliminar de favoritos',
            onPressed: () async {
              await context.read<FavoritesViewModel>().remove(fav.id, fav.type);
              onFavoritesChanged?.call();
            },
          ),
          onTap: () async {
            if (closeOnSelect && Navigator.of(context).canPop()) {
              Navigator.pop(context);
            }

            if (fav.type == FavoriteType.stop) {
              await onStopSelected(fav.id);
            } else if (fav.type == FavoriteType.line) {
              await onLineSelected(fav.id);
            } else if (onRouteSelected != null &&
                fav.lineId != null &&
                fav.routeIndex != null) {
              await onRouteSelected!(fav.lineId!, fav.routeIndex!);
            } else if (fav.lineId != null) {
              await onLineSelected(fav.lineId!);
            }
          },
        );
      },
    );
  }
}
