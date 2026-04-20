part of 'service.dart';

Service _$ServiceFromJson(Map<String, dynamic> json) => Service(
      id: json['id'] as String,
      orgId: json['org_id'] as String,
      name: json['name'] as String,
      durationMinutes: (json['duration_minutes'] as num).toInt(),
      defaultPrice: (json['default_price'] as num).toDouble(),
    );

Map<String, dynamic> _$ServiceToJson(Service instance) => <String, dynamic>{
      'id': instance.id,
      'org_id': instance.orgId,
      'name': instance.name,
      'duration_minutes': instance.durationMinutes,
      'default_price': instance.defaultPrice,
    };
