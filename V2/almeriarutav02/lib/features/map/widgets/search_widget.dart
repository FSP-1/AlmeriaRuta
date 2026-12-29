import 'package:material_ui/material_ui.dart';

import '../../../shared/services/line_models.dart';
import '../models/location_model.dart';
import '../models/zone_model.dart';
import '../data/zone_aliases.dart';
import '../../../core/theme/app_theme.dart';

class SearchWidget extends StatefulWidget {
  final List<StopModel> stops;
  final Function(LocationModel) onLocationSelected;

  const SearchWidget({
    super.key,
    required this.stops,
    required this.onLocationSelected,
  });

  @override
  State<SearchWidget> createState() => _SearchWidgetState();
}

class _SearchWidgetState extends State<SearchWidget> {
  final TextEditingController _controller = TextEditingController();
  List<LocationModel> _suggestions = [];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: 'Buscar parada o zona...',
              prefixIcon: const Icon(Icons.search, color: AppTheme.primaryRed),
              suffixIcon: _controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _controller.clear();
                        setState(() => _suggestions = []);
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
            onChanged: _onSearchChanged,
          ),
          if (_suggestions.isNotEmpty)
            Container(
              constraints: const BoxConstraints(maxHeight: 200),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  final suggestion = _suggestions[index];
                  return ListTile(
                    leading: const Icon(
                      Icons.location_on,
                      color: AppTheme.primaryRed,
                    ),
                    title: Text(suggestion.name ?? 'Ubicación'),
                    subtitle: Text(
                      suggestion.address,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () {
                      widget.onLocationSelected(suggestion);
                      _controller.text = suggestion.name ?? suggestion.address;
                      setState(() => _suggestions = []);
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _onSearchChanged(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) {
      setState(() => _suggestions = []);
      return;
    }

    final suggestions = <LocationModel>[];
    for (final stop in widget.stops) {
      if (stop.name.toLowerCase().contains(normalized) ||
          stop.id.toLowerCase() == normalized) {
        final lineIds = stop.lineIds.toList()..sort();
        suggestions.add(
          LocationModel(
            latitude: stop.lat,
            longitude: stop.lon,
            address: lineIds.isEmpty
                ? 'Parada'
                : 'Líneas ${lineIds.join(', ')}',
            name: stop.name,
          ),
        );
      }
    }

    final addedZoneNames = <String>{};
    for (final zone in AlmeriaZones.zones) {
      final name = zone.name.toLowerCase();
      final description = zone.description.toLowerCase();
      final matchesAlias = ZoneAliases.aliases.entries.any(
        (entry) => entry.value == zone.name && entry.key.contains(normalized),
      );
      if ((name.contains(normalized) ||
              description.contains(normalized) ||
              matchesAlias) &&
          addedZoneNames.add(zone.name)) {
        suggestions.add(
          LocationModel(
            latitude: zone.center.latitude,
            longitude: zone.center.longitude,
            address: zone.description,
            name: 'Zona: ${zone.name}',
          ),
        );
      }
    }
    setState(() => _suggestions = suggestions.take(10).toList());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
