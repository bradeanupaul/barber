import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../data/booking_context_repository.dart';

final bookingContextRepositoryProvider = Provider<BookingContextRepository>((ref) {
  return BookingContextRepository(ref.watch(supabaseClientProvider));
});

final walletBalanceProvider = FutureProvider.autoDispose<double>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final uid = client.auth.currentUser?.id;
  if (uid == null) return 0;
  final row = await client
      .from('users')
      .select('digital_wallet_balance')
      .eq('id', uid)
      .maybeSingle();
  if (row == null) return 0;
  return (row['digital_wallet_balance'] as num?)?.toDouble() ?? 0;
});
