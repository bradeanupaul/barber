import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'service.g.dart';

@JsonSerializable()
class Service extends Equatable {
  const Service({
    required this.id,
    required this.orgId,
    required this.name,
    required this.durationMinutes,
    required this.defaultPrice,
  });

  final String id;
  @JsonKey(name: 'org_id')
  final String orgId;
  final String name;
  @JsonKey(name: 'duration_minutes')
  final int durationMinutes;
  @JsonKey(name: 'default_price')
  final double defaultPrice;

  factory Service.fromJson(Map<String, dynamic> json) =>
      _$ServiceFromJson(json);

  Map<String, dynamic> toJson() => _$ServiceToJson(this);

  @override
  List<Object?> get props =>
      [id, orgId, name, durationMinutes, defaultPrice];
}
