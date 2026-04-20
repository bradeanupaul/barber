import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../../models/chair_listing.dart';

/// Logged-in user's barber row (one org membership).
class BarberSummary {
  const BarberSummary({
    required this.id,
    required this.orgId,
  });

  final String id;
  final String orgId;
}

final currentBarberProvider = FutureProvider<BarberSummary?>((ref) async {
  final uid = ref.watch(supabaseAuthUserProvider)?.id;
  if (uid == null) return null;
  final client = ref.watch(supabaseClientProvider);
  final row = await client
      .from('barbers')
      .select('id, org_id')
      .eq('user_id', uid)
      .maybeSingle();
  if (row == null) return null;
  return BarberSummary(
    id: row['id'] as String,
    orgId: row['org_id'] as String,
  );
});

/// Today's bookings for the barber (local day boundaries, UTC stored).
final barberTodayBookingsProvider =
    FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final barber = await ref.watch(currentBarberProvider.future);
  if (barber == null) return [];
  final client = ref.watch(supabaseClientProvider);
  final now = DateTime.now();
  final start = DateTime(now.year, now.month, now.day);
  final end = start.add(const Duration(days: 1));
  final rows = await client
      .from('bookings')
      .select('id, start_time, end_time, status')
      .eq('barber_id', barber.id)
      .gte('start_time', start.toUtc().toIso8601String())
      .lt('start_time', end.toUtc().toIso8601String())
      .order('start_time');
  return (rows as List<dynamic>)
      .map((e) => Map<String, dynamic>.from(e as Map))
      .toList();
});

/// Active chair listings with org coordinates for the barber map.
final chairListingsMapProvider =
    FutureProvider.autoDispose<List<ChairListingMapRow>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final response = await client.from('chair_listings').select('''
        id,
        org_id,
        title,
        hourly_rate,
        daily_rate,
        is_active,
        created_at,
        organizations (
          id,
          name,
          address,
          lat,
          lng
        )
      ''').eq('is_active', true);

  final list = response as List<dynamic>;
  final out = <ChairListingMapRow>[];
  for (final raw in list) {
    final m = Map<String, dynamic>.from(raw as Map);
    final org = m['organizations'];
    if (org is! Map) continue;
    final lat = org['lat'];
    final lng = org['lng'];
    if (lat == null || lng == null) continue;
    final flat = Map<String, dynamic>.from(m)..remove('organizations');
    final listing = ChairListing.fromJson(flat);
    out.add(
      ChairListingMapRow(
        listing: listing,
        orgName: org['name'] as String? ?? 'Salon',
        orgAddress: org['address'] as String?,
        lat: (lat as num).toDouble(),
        lng: (lng as num).toDouble(),
      ),
    );
  }
  return out;
});

class ChairListingMapRow {
  const ChairListingMapRow({
    required this.listing,
    required this.orgName,
    required this.lat,
    required this.lng,
    this.orgAddress,
  });

  final ChairListing listing;
  final String orgName;
  final String? orgAddress;
  final double lat;
  final double lng;
}
