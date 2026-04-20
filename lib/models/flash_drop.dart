import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'flash_drop.g.dart';

@JsonSerializable()
class FlashDrop extends Equatable {
  const FlashDrop({
    required this.id,
    required this.barberId,
    required this.startTime,
    required this.endTime,
    required this.premiumPrice,
    this.message,
    this.createdAt,
  });

  final String id;
  @JsonKey(name: 'barber_id')
  final String barberId;
  @JsonKey(name: 'start_time')
  final DateTime startTime;
  @JsonKey(name: 'end_time')
  final DateTime endTime;
  @JsonKey(name: 'premium_price')
  final double premiumPrice;
  final String? message;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  factory FlashDrop.fromJson(Map<String, dynamic> json) =>
      _$FlashDropFromJson(json);

  Map<String, dynamic> toJson() => _$FlashDropToJson(this);

  @override
  List<Object?> get props =>
      [id, barberId, startTime, endTime, premiumPrice, message, createdAt];
}
