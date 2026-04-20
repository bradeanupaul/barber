import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import 'enums/booking_status.dart';
import 'enums/vibe_preference.dart';

part 'booking.g.dart';

@JsonSerializable()
class Booking extends Equatable {
  const Booking({
    required this.id,
    required this.clientId,
    required this.barberId,
    required this.serviceId,
    required this.startTime,
    required this.endTime,
    this.status = BookingStatus.pending,
    this.vibePreference = VibePreference.chatty,
    this.isSquadBooking = false,
    this.squadMembersCount = 0,
  });

  final String id;
  @JsonKey(name: 'client_id')
  final String clientId;
  @JsonKey(name: 'barber_id')
  final String barberId;
  @JsonKey(name: 'service_id')
  final String serviceId;
  @JsonKey(name: 'start_time')
  final DateTime startTime;
  @JsonKey(name: 'end_time')
  final DateTime endTime;
  final BookingStatus status;
  @JsonKey(name: 'vibe_preference')
  final VibePreference vibePreference;
  @JsonKey(name: 'is_squad_booking')
  final bool isSquadBooking;
  @JsonKey(name: 'squad_members_count')
  final int squadMembersCount;

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);

  Map<String, dynamic> toJson() => _$BookingToJson(this);

  @override
  List<Object?> get props => [
        id,
        clientId,
        barberId,
        serviceId,
        startTime,
        endTime,
        status,
        vibePreference,
        isSquadBooking,
        squadMembersCount,
      ];
}
