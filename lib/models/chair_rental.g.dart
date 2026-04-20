part of 'chair_rental.dart';

ChairRental _$ChairRentalFromJson(Map<String, dynamic> json) => ChairRental(
      id: json['id'] as String,
      listingId: json['listing_id'] as String,
      renterBarberId: json['renter_barber_id'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      rateType: json['rate_type'] as String,
      totalPrice: (json['total_price'] as num).toDouble(),
      createdAt: json['created_at'] == null
          ? null
          : DateTime.parse(json['created_at'] as String),
    );

Map<String, dynamic> _$ChairRentalToJson(ChairRental instance) =>
    <String, dynamic>{
      'id': instance.id,
      'listing_id': instance.listingId,
      'renter_barber_id': instance.renterBarberId,
      'start_date': instance.startDate.toIso8601String().split('T').first,
      'end_date': instance.endDate.toIso8601String().split('T').first,
      'rate_type': instance.rateType,
      'total_price': instance.totalPrice,
      if (instance.createdAt != null)
        'created_at': instance.createdAt!.toIso8601String(),
    };
