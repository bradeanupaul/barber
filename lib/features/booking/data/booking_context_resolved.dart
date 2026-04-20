import 'package:equatable/equatable.dart';

/// Barber, service, and pricing resolved for a [BookingEntry].
class BookingContextResolved extends Equatable {
  const BookingContextResolved({
    required this.barberId,
    required this.orgId,
    required this.serviceId,
    required this.durationMinutes,
    required this.price,
    required this.summaryTitle,
    this.summarySubtitle,
  });

  final String barberId;
  final String orgId;
  final String serviceId;
  final int durationMinutes;
  final double price;
  final String summaryTitle;
  final String? summarySubtitle;

  @override
  List<Object?> get props =>
      [barberId, orgId, serviceId, durationMinutes, price, summaryTitle, summarySubtitle];
}
