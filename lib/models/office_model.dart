/// Data model for Government Offices / Help Centers
class OfficeModel {
  final String name;
  final String type;
  final double lat;
  final double lng;
  final String address;
  final double distance;

  OfficeModel({
    required this.name,
    required this.type,
    required this.lat,
    required this.lng,
    required this.address,
    required this.distance,
  });

  /// Factory constructor to create OfficeModel from JSON
  factory OfficeModel.fromJson(Map<String, dynamic> json) {
    return OfficeModel(
      name: (json['name'] ?? json['office_name']) as String? ?? 'Unknown Office',
      type: (json['type'] ?? json['office_type']) as String? ?? 'N/A',
      lat: (json['lat'] ?? json['latitude'] as num?)?.toDouble() ?? 0.0,
      lng: (json['lng'] ?? json['longitude'] as num?)?.toDouble() ?? 0.0,
      address: json['address'] as String? ?? 'No Address Provided',
      distance: (json['distance'] as num?)?.toDouble() ?? 0.0,
    );
  }

  /// Convert OfficeModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'lat': lat,
      'lng': lng,
      'address': address,
      'distance': distance,
    };
  }
}
