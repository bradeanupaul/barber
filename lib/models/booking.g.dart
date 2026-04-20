part of 'booking.dart';

Booking _$BookingFromJson(Map<String, dynamic> json) => Booking(
      id: json['id'] as String,
      clientId: json['client_id'] as String,
      barberId: json['barber_id'] as String,
      serviceId: json['service_id'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      status: json['status'] != null
          ? $enumDecode(_$BookingStatusEnumMap, json['status'])
          : BookingStatus.pending,
      vibePreference: json['vibe_preference'] != null
          ? $enumDecode(_$VibePreferenceEnumMap, json['vibe_preference'])
          : VibePreference.chatty,
      isSquadBooking: json['is_squad_booking'] as bool? ?? false,
      squadMembersCount: (json['squad_members_count'] as num?)?.toInt() ?? 0,
    );

Map<String, dynamic> _$BookingToJson(Booking instance) => <String, dynamic>{
      'id': instance.id,
      'client_id': instance.clientId,
      'barber_id': instance.barberId,
      'service_id': instance.serviceId,
      'start_time': instance.startTime.toIso8601String(),
      'end_time': instance.endTime.toIso8601String(),
      'status': _$BookingStatusEnumMap[instance.status]!,
      'vibe_preference': _$VibePreferenceEnumMap[instance.vibePreference]!,
      'is_squad_booking': instance.isSquadBooking,
      'squad_members_count': instance.squadMembersCount,
    };

const _$BookingStatusEnumMap = {
  BookingStatus.pending: 'pending',
  BookingStatus.confirmed: 'confirmed',
  BookingStatus.inProgress: 'in_progress',
  BookingStatus.completed: 'completed',
  BookingStatus.cancelled: 'cancelled',
  BookingStatus.noShow: 'no_show',
};

const _$VibePreferenceEnumMap = {
  VibePreference.silent: 'silent',
  VibePreference.chatty: 'chatty',
  VibePreference.music: 'music',
};
