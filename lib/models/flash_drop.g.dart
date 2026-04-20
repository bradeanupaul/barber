part of 'flash_drop.dart';

FlashDrop _$FlashDropFromJson(Map<String, dynamic> json) => FlashDrop(
      id: json['id'] as String,
      barberId: json['barber_id'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      premiumPrice: (json['premium_price'] as num).toDouble(),
      message: json['message'] as String?,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$FlashDropToJson(FlashDrop instance) => <String, dynamic>{
      'id': instance.id,
      'barber_id': instance.barberId,
      'start_time': instance.startTime.toUtc().toIso8601String(),
      'end_time': instance.endTime.toUtc().toIso8601String(),
      'premium_price': instance.premiumPrice,
      if (instance.message != null) 'message': instance.message,
      if (instance.createdAt != null)
        'created_at': instance.createdAt!.toIso8601String(),
    };
