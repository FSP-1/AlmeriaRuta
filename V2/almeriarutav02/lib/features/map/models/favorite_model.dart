enum FavoriteType { stop, line, route }

class FavoriteModel {
  final String id;
  final String name;
  final FavoriteType type;
  final String? lineId;
  final int? routeIndex;

  FavoriteModel({
    required this.id,
    required this.name,
    required this.type,
    this.lineId,
    this.routeIndex,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.name,
    if (lineId != null) 'lineId': lineId,
    if (routeIndex != null) 'routeIndex': routeIndex,
  };

  factory FavoriteModel.fromJson(Map<String, dynamic> json) {
    return FavoriteModel(
      id: json['id'],
      name: json['name'],
      type: FavoriteType.values.firstWhere((e) => e.name == json['type']),
      lineId: json['lineId']?.toString(),
      routeIndex: (json['routeIndex'] as num?)?.toInt(),
    );
  }
}
