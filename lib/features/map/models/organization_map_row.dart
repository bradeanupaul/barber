import 'package:equatable/equatable.dart';

/// Organization with fields needed for map markers and filters.
class OrganizationMapRow extends Equatable {
  const OrganizationMapRow({
    required this.id,
    required this.name,
    this.address,
    required this.lat,
    required this.lng,
    required this.isActive,
    this.avgBarberRating,
    this.minServicePrice,
  });

  final String id;
  final String name;
  final String? address;
  final double lat;
  final double lng;
  final bool isActive;

  /// Average of barber ratings when present.
  final double? avgBarberRating;

  /// Lowest default service price at this org, when services exist.
  final double? minServicePrice;

  factory OrganizationMapRow.fromSupabase(Map<String, dynamic> json) {
    final barbers = json['barbers'];
    final services = json['services'];

    return OrganizationMapRow(
      id: json['id'] as String,
      name: json['name'] as String,
      address: json['address'] as String?,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      isActive: json['is_active'] as bool? ?? true,
      avgBarberRating: _avgRating(barbers),
      minServicePrice: _minPrice(services),
    );
  }

  static double? _avgRating(dynamic barbersJson) {
    if (barbersJson is! List || barbersJson.isEmpty) return null;
    final values = <double>[];
    for (final b in barbersJson) {
      if (b is Map<String, dynamic>) {
        final r = b['rating'];
        if (r is num) values.add(r.toDouble());
      }
    }
    if (values.isEmpty) return null;
    return values.reduce((a, b) => a + b) / values.length;
  }

  static double? _minPrice(dynamic servicesJson) {
    if (servicesJson is! List || servicesJson.isEmpty) return null;
    double? min;
    for (final s in servicesJson) {
      if (s is Map<String, dynamic>) {
        final p = s['default_price'];
        if (p is num) {
          final v = p.toDouble();
          min = min == null ? v : (v < min ? v : min);
        }
      }
    }
    return min;
  }

  @override
  List<Object?> get props =>
      [id, name, address, lat, lng, isActive, avgBarberRating, minServicePrice];
}
