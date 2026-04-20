import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'organization.g.dart';

@JsonSerializable()
class Organization extends Equatable {
  const Organization({
    required this.id,
    required this.ownerId,
    required this.name,
    this.address,
    this.lat,
    this.lng,
    this.isActive = true,
  });

  final String id;
  @JsonKey(name: 'owner_id')
  final String ownerId;
  final String name;
  final String? address;
  final double? lat;
  final double? lng;
  @JsonKey(name: 'is_active')
  final bool isActive;

  factory Organization.fromJson(Map<String, dynamic> json) =>
      _$OrganizationFromJson(json);

  Map<String, dynamic> toJson() => _$OrganizationToJson(this);

  @override
  List<Object?> get props =>
      [id, ownerId, name, address, lat, lng, isActive];
}
