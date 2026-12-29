enum FilterMode {
  nearby, // Paradas cercanas (< 800m)
  all, // Todas las paradas de todas las líneas
  favorites, // Paradas y líneas favoritas
  line, // Paradas de una línea o recorrido específico
}

class MapFilter {
  final FilterMode mode;
  final String? lineId;
  final int? routeIndex;

  const MapFilter({required this.mode, this.lineId, this.routeIndex});

  const MapFilter.nearby()
    : mode = FilterMode.nearby,
      lineId = null,
      routeIndex = null;
  const MapFilter.all()
    : mode = FilterMode.all,
      lineId = null,
      routeIndex = null;
  const MapFilter.favorites()
    : mode = FilterMode.favorites,
      lineId = null,
      routeIndex = null;
  MapFilter.line(String id, {this.routeIndex})
    : mode = FilterMode.line,
      lineId = id;

  @override
  String toString() {
    switch (mode) {
      case FilterMode.nearby:
        return 'Cercanas';
      case FilterMode.all:
        return 'Todas';
      case FilterMode.favorites:
        return 'Favoritas';
      case FilterMode.line:
        final id = lineId ?? 'Línea';
        return routeIndex == null ? id : '$id · Ruta ${routeIndex! + 1}';
    }
  }
}
