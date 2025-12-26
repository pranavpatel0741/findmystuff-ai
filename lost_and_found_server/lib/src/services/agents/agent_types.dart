/// Shared types for all agents
class VisionAnalysis {
  final String itemType;
  final String brand;
  final String color;
  final String material;
  final List<String> uniqueFeatures;
  final List<String> damageMarks;
  final Map<String, dynamic> hiddenDetails;

  VisionAnalysis({
    required this.itemType,
    required this.brand,
    required this.color,
    required this.material,
    required this.uniqueFeatures,
    required this.damageMarks,
    required this.hiddenDetails,
  });

  Map<String, dynamic> toJson() => {
        'itemType': itemType,
        'brand': brand,
        'color': color,
        'material': material,
        'uniqueFeatures': uniqueFeatures,
        'damageMarks': damageMarks,
        'hiddenDetails': hiddenDetails,
      };

  factory VisionAnalysis.fromJson(Map<String, dynamic> json) => VisionAnalysis(
        itemType: json['itemType'] ?? '',
        brand: json['brand'] ?? '',
        color: json['color'] ?? '',
        material: json['material'] ?? '',
        uniqueFeatures: List<String>.from(json['uniqueFeatures'] ?? []),
        damageMarks: List<String>.from(json['damageMarks'] ?? []),
        hiddenDetails: Map<String, dynamic>.from(json['hiddenDetails'] ?? {}),
      );
}
