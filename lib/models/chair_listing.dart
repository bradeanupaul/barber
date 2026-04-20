import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'chair_listing.g.dart';

@JsonSerializable()
class ChairListing extends Equatable {
  const ChairListing({
    required this.id,
    required this.orgId,
    required this.title,
    required this.hourlyRate,
    required this.dailyRate,
    this.isActive = true,
    this.createdAt,
  });

  final String id;
  @JsonKey(name: 'org_id')
  final String orgId;
  final String title;
  @JsonKey(name: 'hourly_rate')
  final double hourlyRate;
  @JsonKey(name: 'daily_rate')
  final double dailyRate;
  @JsonKey(name: 'is_active')
  final bool isActive;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  factory ChairListing.fromJson(Map<String, dynamic> json) =>
      _$ChairListingFromJson(json);

  Map<String, dynamic> toJson() => _$ChairListingToJson(this);

  @override
  List<Object?> get props =>
      [id, orgId, title, hourlyRate, dailyRate, isActive, createdAt];
}
