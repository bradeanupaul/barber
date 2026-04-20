part of 'chair_listing.dart';

ChairListing _$ChairListingFromJson(Map<String, dynamic> json) => ChairListing(
      id: json['id'] as String,
      orgId: json['org_id'] as String,
      title: json['title'] as String? ?? 'Chair',
      hourlyRate: (json['hourly_rate'] as num).toDouble(),
      dailyRate: (json['daily_rate'] as num).toDouble(),
      isActive: json['is_active'] as bool? ?? true,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$ChairListingToJson(ChairListing instance) =>
    <String, dynamic>{
      'id': instance.id,
      'org_id': instance.orgId,
      'title': instance.title,
      'hourly_rate': instance.hourlyRate,
      'daily_rate': instance.dailyRate,
      'is_active': instance.isActive,
      if (instance.createdAt != null)
        'created_at': instance.createdAt!.toIso8601String(),
    };
