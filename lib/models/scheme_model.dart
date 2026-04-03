/// Data model for Government Scheme
/// Contains all information about a government scheme including eligibility,
/// benefits, and application requirements
class SchemeModel {
  final String schemeName;
  final bool eligible;
  final String matchType;
  final double confidenceScore;
  final String matchReason;
  final String benefits;
  final String applicationLink;
  final List<String> documentsRequired;
  final List<String> category;

  /// Constructor for SchemeModel
  SchemeModel({
    required this.schemeName,
    required this.eligible,
    required this.matchType,
    required this.confidenceScore,
    required this.matchReason,
    required this.benefits,
    required this.applicationLink,
    required this.documentsRequired,
    required this.category,
  });

  /// Factory constructor to create SchemeModel from JSON
  /// Handles type conversion and null safety
  factory SchemeModel.fromJson(Map<String, dynamic> json) {
    // Determine category (backend uses scheme_category in discovery mode)
    final categoryData = json['category'] ?? json['scheme_category'];

    // Handle benefits (can be a String or a Map object)
    String benefitsText = '';
    final rawBenefits = json['benefits'] ?? json['benefits_summary'] ?? json['benefit_details'];
    if (rawBenefits is String) {
      benefitsText = rawBenefits;
    } else if (rawBenefits is Map) {
      benefitsText = rawBenefits['description'] ?? rawBenefits['amount'] ?? '';
    }

    // Handle application link (can be direct or nested in discovery mode)
    String appLink = json['application_link'] as String? ?? json['official_link'] as String? ?? (json['links'] is Map ? json['links']['official'] : '');
    if (appLink.isEmpty && json['application'] is Map) {
      appLink = json['application']['link'] as String? ?? '';
    }

    // Handle eligibility (can be bool or String from PDF analysis)
    bool isEligible = true;
    final rawEligible = json['eligible'] ?? json['eligibility'] ?? json['is_eligible'];
    if (rawEligible is bool) {
      isEligible = rawEligible;
    } else if (rawEligible is String) {
      final e = rawEligible.toLowerCase();
      isEligible = e.contains('yes') || e.contains('eligible') || e.contains('true') || e.contains('applicant must');
    }

    return SchemeModel(
      schemeName: (json['scheme_name'] ?? json['name'] ?? json['title']) as String? ?? '',
      eligible: isEligible,
      matchType: json['match_type'] as String? ?? (json['scheme_id'] != null ? 'ecosystem' : 'partial'),
      confidenceScore: _parseDouble(json['confidence_score'] ?? (json['scheme_id'] != null ? 0.85 : 0.0)),
      matchReason: (json['match_reason'] ?? json['eligibility_criteria'] ?? json['reason'] ?? '') as String? ?? (json['scheme_id'] != null ? 'Startup Opportunity: This scheme is open for discovery.' : ''),
      benefits: benefitsText,
      applicationLink: appLink,
      documentsRequired: _parseStringList(json['documents_required'] ?? json['required_documents'] ?? json['documents']),
      category: _parseStringList(categoryData),
    );
  }

  /// Convert SchemeModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'scheme_name': schemeName,
      'eligible': eligible,
      'match_type': matchType,
      'confidence_score': confidenceScore,
      'match_reason': matchReason,
      'benefits': benefits,
      'application_link': applicationLink,
      'documents_required': documentsRequired,
      'category': category,
    };
  }

  /// Helper method to parse confidence_score as double
  /// Handles String, int, double, and null values
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  /// Helper method to parse List<String>
  /// Handles dynamic list, single strings, and null values
  static List<String> _parseStringList(dynamic value) {
    if (value == null) return [];
    if (value is List<String>) return value;
    if (value is String) return [value];
    if (value is List) {
      return value
          .map((item) => item.toString())
          .toList();
    }
    return [];
  }

  /// Create a copy of SchemeModel with modified fields
  SchemeModel copyWith({
    String? schemeName,
    bool? eligible,
    String? matchType,
    double? confidenceScore,
    String? matchReason,
    String? benefits,
    String? applicationLink,
    List<String>? documentsRequired,
    List<String>? category,
  }) {
    return SchemeModel(
      schemeName: schemeName ?? this.schemeName,
      eligible: eligible ?? this.eligible,
      matchType: matchType ?? this.matchType,
      confidenceScore: confidenceScore ?? this.confidenceScore,
      matchReason: matchReason ?? this.matchReason,
      benefits: benefits ?? this.benefits,
      applicationLink: applicationLink ?? this.applicationLink,
      documentsRequired: documentsRequired ?? this.documentsRequired,
      category: category ?? this.category,
    );
  }

  @override
  String toString() {
    return 'SchemeModel('
        'schemeName: $schemeName, '
        'eligible: $eligible, '
        'matchType: $matchType, '
        'confidenceScore: $confidenceScore, '
        'matchReason: $matchReason, '
        'benefits: $benefits, '
        'applicationLink: $applicationLink, '
        'documentsRequired: $documentsRequired, '
        'category: $category)';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SchemeModel &&
          runtimeType == other.runtimeType &&
          schemeName == other.schemeName &&
          eligible == other.eligible &&
          matchType == other.matchType &&
          confidenceScore == other.confidenceScore &&
          matchReason == other.matchReason &&
          benefits == other.benefits &&
          applicationLink == other.applicationLink &&
          documentsRequired == other.documentsRequired &&
          category == other.category;

  @override
  int get hashCode =>
      schemeName.hashCode ^
      eligible.hashCode ^
      matchType.hashCode ^
      confidenceScore.hashCode ^
      matchReason.hashCode ^
      benefits.hashCode ^
      applicationLink.hashCode ^
      documentsRequired.hashCode ^
      category.hashCode;
}
