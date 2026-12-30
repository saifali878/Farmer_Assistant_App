class CropModel {
  final String id;
  final String farmId;
  final String name;
  final double area;
  final String areaUnit;
  final DateTime sowingDate;
  final DateTime harvestDate;
  final String status;
  final String notes;

  const CropModel({
    this.id = '',
    required this.farmId,
    required this.name,
    required this.area,
    required this.areaUnit,
    required this.sowingDate,
    required this.harvestDate,
    required this.status,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'farmId': farmId,
      'name': name,
      'area': area,
      'areaUnit': areaUnit,
      'sowingDate': sowingDate.toIso8601String(),
      'harvestDate': harvestDate.toIso8601String(),
      'status': status,
      'notes': notes,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  factory CropModel.fromMap(Map<String, dynamic> map, String id) {
    return CropModel(
      id: id,
      farmId: map['farmId'] ?? '',
      name: map['name'] ?? '',
      area: (map['area'] as num?)?.toDouble() ?? 0,
      areaUnit: map['areaUnit'] ?? 'Acre',
      sowingDate: DateTime.tryParse(map['sowingDate'] ?? '') ?? DateTime.now(),
      harvestDate:
          DateTime.tryParse(map['harvestDate'] ?? '') ?? DateTime.now(),
      status: map['status'] ?? 'Growing',
      notes: map['notes'] ?? '',
    );
  }
}
