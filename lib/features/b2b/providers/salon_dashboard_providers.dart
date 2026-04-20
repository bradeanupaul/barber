import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../../../models/chair_listing.dart';
import '../../../models/organization.dart';

/// First organization owned by the signed-in salon admin.
final salonPrimaryOrgProvider = FutureProvider<Organization?>((ref) async {
  final uid = ref.watch(supabaseAuthUserProvider)?.id;
  if (uid == null) return null;
  final client = ref.watch(supabaseClientProvider);
  final row = await client
      .from('organizations')
      .select()
      .eq('owner_id', uid)
      .limit(1)
      .maybeSingle();
  if (row == null) return null;
  return Organization.fromJson(Map<String, dynamic>.from(row));
});

final chairListingsForOrgProvider =
    FutureProvider.family.autoDispose<List<ChairListing>, String>((ref, orgId) async {
  final client = ref.watch(supabaseClientProvider);
  final rows = await client
      .from('chair_listings')
      .select()
      .eq('org_id', orgId)
      .order('created_at', ascending: false);
  return (rows as List<dynamic>)
      .map((e) => ChairListing.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList();
});
