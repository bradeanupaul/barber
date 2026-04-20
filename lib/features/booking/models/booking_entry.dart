import 'package:equatable/equatable.dart';

import '../../feed/models/portfolio_feed_item.dart';
import '../../map/models/organization_map_row.dart';

/// Navigation payload for `/booking` (from feed look or map salon).
class BookingEntry extends Equatable {
  BookingEntry({
    this.look,
    this.salon,
  }) : assert(look != null || salon != null, 'Need look or salon');

  final PortfolioFeedItem? look;
  final OrganizationMapRow? salon;

  bool get isFromLook => look != null;

  @override
  List<Object?> get props => [look, salon];
}

/// Parses [GoRouter] `extra` for `/booking` ([BookingEntry] or legacy [PortfolioFeedItem]).
BookingEntry? bookingEntryFromExtra(Object? extra) {
  if (extra is BookingEntry) return extra;
  if (extra is PortfolioFeedItem) return BookingEntry(look: extra);
  return null;
}
