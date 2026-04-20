import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/supabase/supabase_providers.dart';
import '../models/portfolio_feed_item.dart';

final portfolioFeedProvider =
    FutureProvider.autoDispose<List<PortfolioFeedItem>>((ref) async {
  final client = ref.watch(supabaseClientProvider);
  final response = await client
      .from('portfolio_posts')
      .select('''
        id,
        barber_id,
        image_url,
        description,
        price,
        tags,
        created_at,
        barbers (
          users (
            name
          )
        )
      ''')
      .order('created_at', ascending: false);

  final list = response as List<dynamic>;
  return list
      .map((e) => PortfolioFeedItem.fromSupabaseRow(Map<String, dynamic>.from(e as Map)))
      .toList();
});
