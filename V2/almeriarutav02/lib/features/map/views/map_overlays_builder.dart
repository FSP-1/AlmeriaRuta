import 'package:material_ui/material_ui.dart';

import '../../../shared/services/line_models.dart';
import '../models/location_model.dart';
import '../viewmodels/map_viewmodel.dart';
import '../tourism/viewmodels/tourism_viewmodel.dart';
import '../widgets/map_filter_bar.dart';
import '../widgets/search_widget.dart';
import '../widgets/map_overlay_banners.dart';

/// Builds overlay UI elements on the map (banners, filter bar, search).
class MapOverlaysBuilder {
  /// Builds the main filter bar for the map.
  static Widget buildFilterBar(
    MapViewModel mapViewModel,
    TourismViewModel tourismViewModel,
    VoidCallback onOpenFiltersMenu,
    VoidCallback onOpenSimpleMenu,
  ) {
    return MapFilterBar(
      mapViewModel: mapViewModel,
      tourismViewModel: tourismViewModel,
      onOpenFiltersMenu: onOpenFiltersMenu,
      onOpenSimpleMenu: onOpenSimpleMenu,
    );
  }

  /// Builds the search widget overlay.
  static Widget buildSearchWidget(
    List<StopModel> stops,
    ValueChanged<LocationModel> onLocationSelected,
  ) {
    return SearchWidget(stops: stops, onLocationSelected: onLocationSelected);
  }

  /// Builds all positioned overlays (banners).
  static List<Widget> buildPositionedOverlays({
    required MapViewModel mapViewModel,
    required bool isFavoritesFilterEmpty,
    required bool isTouristBusRouteOnlyMode,
  }) {
    final overlays = <Widget>[];

    // Favorites empty banner
    if (isFavoritesFilterEmpty && !isTouristBusRouteOnlyMode) {
      overlays.add(
        const Positioned(
          top: 72,
          left: 16,
          right: 16,
          child: FavoritesEmptyBanner(),
        ),
      );
    }

    return overlays;
  }

  /// Builds search widget as positioned overlay.
  static Widget buildSearchOverlay(
    bool showSearch,
    List<StopModel> stops,
    ValueChanged<LocationModel> onLocationSelected,
  ) {
    if (!showSearch) {
      return const SizedBox.shrink();
    }

    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SearchWidget(stops: stops, onLocationSelected: onLocationSelected),
    );
  }
}
