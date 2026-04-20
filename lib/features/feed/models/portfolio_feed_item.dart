import 'package:equatable/equatable.dart';

import '../../../models/portfolio_post.dart';

/// A portfolio row joined with barber display name for the feed.
class PortfolioFeedItem extends Equatable {
  const PortfolioFeedItem({
    required this.post,
    required this.barberName,
  });

  final PortfolioPost post;
  final String barberName;

  factory PortfolioFeedItem.fromSupabaseRow(Map<String, dynamic> json) {
    final post = PortfolioPost.fromJson(json);
    final name = _parseBarberName(json);
    return PortfolioFeedItem(post: post, barberName: name);
  }

  static String _parseBarberName(Map<String, dynamic> json) {
    final barbers = json['barbers'];
    if (barbers is Map<String, dynamic>) {
      final users = barbers['users'];
      if (users is Map<String, dynamic>) {
        final n = users['name'];
        if (n is String && n.isNotEmpty) return n;
      }
    }
    if (barbers is List && barbers.isNotEmpty) {
      final first = barbers.first;
      if (first is Map<String, dynamic>) {
        final users = first['users'];
        if (users is Map<String, dynamic>) {
          final n = users['name'];
          if (n is String && n.isNotEmpty) return n;
        }
      }
    }
    return 'Barber';
  }

  @override
  List<Object?> get props => [post, barberName];
}
