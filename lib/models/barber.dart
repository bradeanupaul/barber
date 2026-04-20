import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'barber.g.dart';

@JsonSerializable()
class Barber extends Equatable {
  const Barber({
    required this.id,
    required this.userId,
    required this.orgId,
    this.bio,
    this.rating,
  });

  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'org_id')
  final String orgId;
  final String? bio;
  final double? rating;

  factory Barber.fromJson(Map<String, dynamic> json) => _$BarberFromJson(json);

  Map<String, dynamic> toJson() => _$BarberToJson(this);

  @override
  List<Object?> get props => [id, userId, orgId, bio, rating];
}
