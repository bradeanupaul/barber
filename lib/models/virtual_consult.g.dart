part of 'virtual_consult.dart';

VirtualConsult _$VirtualConsultFromJson(Map<String, dynamic> json) =>
    VirtualConsult(
      id: json['id'] as String,
      clientId: json['client_id'] as String,
      currentLookImageUrl: json['current_look_image_url'] as String?,
      desiredLookImageUrl: json['desired_look_image_url'] as String?,
      budget: (json['budget'] as num?)?.toDouble(),
      description: json['description'] as String?,
      status: json['status'] != null
          ? $enumDecode(_$VirtualConsultStatusEnumMap, json['status'])
          : VirtualConsultStatus.open,
    );

Map<String, dynamic> _$VirtualConsultToJson(VirtualConsult instance) =>
    <String, dynamic>{
      'id': instance.id,
      'client_id': instance.clientId,
      'current_look_image_url': instance.currentLookImageUrl,
      'desired_look_image_url': instance.desiredLookImageUrl,
      'budget': instance.budget,
      'description': instance.description,
      'status': _$VirtualConsultStatusEnumMap[instance.status]!,
    };

const _$VirtualConsultStatusEnumMap = {
  VirtualConsultStatus.draft: 'draft',
  VirtualConsultStatus.open: 'open',
  VirtualConsultStatus.matched: 'matched',
  VirtualConsultStatus.inProgress: 'in_progress',
  VirtualConsultStatus.completed: 'completed',
  VirtualConsultStatus.cancelled: 'cancelled',
};
