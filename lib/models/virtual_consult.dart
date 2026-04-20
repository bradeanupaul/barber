import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import 'enums/virtual_consult_status.dart';

part 'virtual_consult.g.dart';

@JsonSerializable()
class VirtualConsult extends Equatable {
  const VirtualConsult({
    required this.id,
    required this.clientId,
    this.currentLookImageUrl,
    this.desiredLookImageUrl,
    this.budget,
    this.description,
    this.status = VirtualConsultStatus.open,
  });

  final String id;
  @JsonKey(name: 'client_id')
  final String clientId;
  @JsonKey(name: 'current_look_image_url')
  final String? currentLookImageUrl;
  @JsonKey(name: 'desired_look_image_url')
  final String? desiredLookImageUrl;
  final double? budget;
  final String? description;
  final VirtualConsultStatus status;

  factory VirtualConsult.fromJson(Map<String, dynamic> json) =>
      _$VirtualConsultFromJson(json);

  Map<String, dynamic> toJson() => _$VirtualConsultToJson(this);

  @override
  List<Object?> get props => [
        id,
        clientId,
        currentLookImageUrl,
        desiredLookImageUrl,
        budget,
        description,
        status,
      ];
}
