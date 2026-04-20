part of 'barber.dart';

Barber _$BarberFromJson(Map<String, dynamic> json) => Barber(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      orgId: json['org_id'] as String,
      bio: json['bio'] as String?,
      rating: (json['rating'] as num?)?.toDouble(),
    );

Map<String, dynamic> _$BarberToJson(Barber instance) => <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'org_id': instance.orgId,
      'bio': instance.bio,
      'rating': instance.rating,
    };
