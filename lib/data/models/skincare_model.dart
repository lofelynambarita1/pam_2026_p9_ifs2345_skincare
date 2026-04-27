class RoutineStep {
  final int step;
  final String name;
  final String productType;
  final String instruction;
  final String why;

  RoutineStep({
    required this.step,
    required this.name,
    required this.productType,
    required this.instruction,
    required this.why,
  });

  factory RoutineStep.fromJson(Map<String, dynamic> json) {
    return RoutineStep(
      step: (json['step'] ?? 1) is int ? json['step'] : int.tryParse(json['step'].toString()) ?? 1,
      name: json['name'] ?? '',
      productType: json['product_type'] ?? '',
      instruction: json['instruction'] ?? '',
      why: json['why'] ?? '',
    );
  }
}

class ProductRecommendation {
  final String category;
  final String productName;
  final String brand;
  final String priceRange;
  final String whyRecommended;

  ProductRecommendation({
    required this.category,
    required this.productName,
    required this.brand,
    required this.priceRange,
    required this.whyRecommended,
  });

  factory ProductRecommendation.fromJson(Map<String, dynamic> json) {
    return ProductRecommendation(
      category: json['category'] ?? '',
      productName: json['product_name'] ?? '',
      brand: json['brand'] ?? '',
      priceRange: json['price_range'] ?? '',
      whyRecommended: json['why_recommended'] ?? '',
    );
  }
}

class SkincareRoutineModel {
  final int id;
  final String skinType;
  final String skinConcerns;
  final String budget;
  final String routineTitle;
  final List<RoutineStep> morningRoutine;
  final List<RoutineStep> eveningRoutine;
  final List<ProductRecommendation> productRecommendations;
  final List<String> tips;
  final String summary;
  final String createdAt;

  SkincareRoutineModel({
    required this.id,
    required this.skinType,
    required this.skinConcerns,
    required this.budget,
    required this.routineTitle,
    required this.morningRoutine,
    required this.eveningRoutine,
    required this.productRecommendations,
    required this.tips,
    required this.summary,
    required this.createdAt,
  });

  factory SkincareRoutineModel.fromJson(Map<String, dynamic> json) {
    return SkincareRoutineModel(
      id: json['id'],
      skinType: json['skin_type'] ?? '',
      skinConcerns: json['skin_concerns'] ?? '',
      budget: json['budget'] ?? '',
      routineTitle: json['routine_title'] ?? '',
      morningRoutine: (json['morning_routine'] as List<dynamic>? ?? [])
          .map((e) => RoutineStep.fromJson(e as Map<String, dynamic>))
          .toList(),
      eveningRoutine: (json['evening_routine'] as List<dynamic>? ?? [])
          .map((e) => RoutineStep.fromJson(e as Map<String, dynamic>))
          .toList(),
      productRecommendations: (json['product_recommendations'] as List<dynamic>? ?? [])
          .map((e) => ProductRecommendation.fromJson(e as Map<String, dynamic>))
          .toList(),
      tips: (json['tips'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList(),
      summary: json['summary'] ?? '',
      createdAt: json['created_at'] ?? '',
    );
  }

  String get skinTypeLabel {
    const map = {
      'oily': 'Berminyak',
      'dry': 'Kering',
      'combination': 'Kombinasi',
      'normal': 'Normal',
      'sensitive': 'Sensitif',
    };
    return map[skinType] ?? skinType;
  }

  String get budgetLabel {
    const map = {
      'low': 'Hemat',
      'medium': 'Menengah',
      'high': 'Premium',
    };
    return map[budget] ?? budget;
  }
}
