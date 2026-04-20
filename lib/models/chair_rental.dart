import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'chair_rental.g.dart';

@JsonSerializable()
class ChairRental extends Equatable {
  const ChairRental({
    required this.id,
    required this.listingId,
    required this.renterBarberId,
    required this.startDate,
    required this.endDate,
    required this.rateType,
    required this.totalPrice,
    this.createdAt,
  });

  final String id;
  @JsonKey(name: 'listing_id')
  final String listingId;
  @JsonKey(name: 'renter_barber_id')
  final String renterBarberId;
  @JsonKey(name: 'start_date')
  final DateTime startDate;
  @JsonKey(name: 'end_date')
  final DateTime endDate;
  /// `'hourly'` or `'daily'`.
  @JsonKey(name: 'rate_type')
  final String rateType;
  @JsonKey(name: 'total_price')
  final double totalPrice;
  @JsonKey(name: 'created_at')
  final DateTime? createdAt;

  factory ChairRental.fromJson(Map<String, dynamic> json) =>
      _$ChairRentalFromJson(json);

  Map<String, dynamic> toJson() => _$ChairRentalToJson(this);

  @override
  List<Object?> get props => [
        id,
        listingId,
        renterBarberId,
        startDate,
        endDate,
        rateType,
        totalPrice,
        createdAt,
      ];
}
