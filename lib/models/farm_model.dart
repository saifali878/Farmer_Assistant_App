class FarmModel {
  final String id;
  final String name;
  final double area;
  final String areaUnit;
  final String soilType;
  final String location;
  final String notes;

  const FarmModel({
    this.id = '',
    required this.name,
    required this.area,
    required this.areaUnit,
    required this.soilType,
    required this.location,
    this.notes = '',
  });

  Map<String, dynamic> toMap() => {
        'name': name,
        'area': area,
        'areaUnit': areaUnit,
        'soilType': soilType,
        'location': location,
        'notes': notes,
        'updatedAt': DateTime.now().toIso8601String(),
      };

  factory FarmModel.fromMap(Map<String, dynamic> map, String id) {
    return FarmModel(
      id: id,
      name: map['name'] ?? '',
      area: (map['area'] as num?)?.toDouble() ?? 0,
      areaUnit: map['areaUnit'] ?? 'Acre',
      soilType: map['soilType'] ?? 'Other',
      location: map['location'] ?? '',
      notes: map['notes'] ?? '',
    );
  }
}
