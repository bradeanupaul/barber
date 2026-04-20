import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../models/enums/vibe_preference.dart';
import '../../feed/models/portfolio_feed_item.dart';
import '../../map/models/organization_map_row.dart';
import '../models/booking_entry.dart';
import 'booking_context_resolved.dart';

class BookingContextRepository {
  BookingContextRepository(this._client);

  final SupabaseClient _client;

  Future<BookingContextResolved> resolve(BookingEntry entry) async {
    if (entry.look != null) {
      return _resolveFromLook(entry.look!);
    }
    return _resolveFromSalon(entry.salon!);
  }

  Future<BookingContextResolved> _resolveFromLook(PortfolioFeedItem look) async {
    final post = look.post;
    final barberId = post.barberId;

    final barber = await _client
        .from('barbers')
        .select('id, org_id')
        .eq('id', barberId)
        .maybeSingle();

    if (barber == null) {
      throw StateError('Barber not found');
    }

    final orgId = barber['org_id'] as String;
    final service = await _pickService(orgId);

    return BookingContextResolved(
      barberId: barberId,
      orgId: orgId,
      serviceId: service.id,
      durationMinutes: service.duration,
      price: service.price,
      summaryTitle: 'Book this look',
      summarySubtitle: look.barberName,
    );
  }

  Future<BookingContextResolved> _resolveFromSalon(OrganizationMapRow salon) async {
    final orgId = salon.id;

    final barber = await _client
        .from('barbers')
        .select('id')
        .eq('org_id', orgId)
        .limit(1)
        .maybeSingle();

    if (barber == null) {
      throw StateError('No barber listed for this salon yet.');
    }

    final barberId = barber['id'] as String;
    final service = await _pickService(orgId);

    return BookingContextResolved(
      barberId: barberId,
      orgId: orgId,
      serviceId: service.id,
      durationMinutes: service.duration,
      price: service.price,
      summaryTitle: salon.name,
      summarySubtitle: salon.address,
    );
  }

  Future<({String id, int duration, double price})> _pickService(String orgId) async {
    final row = await _client
        .from('services')
        .select('id, duration_minutes, default_price')
        .eq('org_id', orgId)
        .order('default_price')
        .limit(1)
        .maybeSingle();

    if (row == null) {
      throw StateError('No services configured for this location.');
    }

    return (
      id: row['id'] as String,
      duration: (row['duration_minutes'] as num).toInt(),
      price: (row['default_price'] as num).toDouble(),
    );
  }

  String _vibeColumn(VibePreference v) {
    switch (v) {
      case VibePreference.silent:
        return 'silent';
      case VibePreference.chatty:
        return 'chatty';
      case VibePreference.music:
        return 'music';
    }
  }

  /// Inserts booking; optionally deducts wallet when [payWithWallet] is true.
  Future<void> submitBooking({
    required BookingContextResolved ctx,
    required DateTime startLocal,
    required DateTime endLocal,
    required VibePreference vibe,
    required bool squad,
    required int squadCount,
    required bool payWithWallet,
    required double walletBalanceBefore,
  }) async {
    final uid = _client.auth.currentUser?.id;
    if (uid == null) {
      throw StateError('Not signed in');
    }

    if (payWithWallet) {
      if (walletBalanceBefore < ctx.price) {
        throw StateError('Insufficient wallet balance');
      }
      await _client.from('users').update(<String, dynamic>{
        'digital_wallet_balance': walletBalanceBefore - ctx.price,
      }).eq('id', uid);
    }

    await _client.from('bookings').insert(<String, dynamic>{
      'client_id': uid,
      'barber_id': ctx.barberId,
      'service_id': ctx.serviceId,
      'start_time': startLocal.toUtc().toIso8601String(),
      'end_time': endLocal.toUtc().toIso8601String(),
      'status': 'pending',
      'vibe_preference': _vibeColumn(vibe),
      'is_squad_booking': squad,
      'squad_members_count': squad ? squadCount.clamp(0, 20) : 0,
    });
  }
}
