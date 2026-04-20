import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/layout.dart';
import '../../booking/models/booking_entry.dart';
import '../models/portfolio_feed_item.dart';

class FeedPostPage extends StatelessWidget {
  const FeedPostPage({
    super.key,
    required this.item,
  });

  final PortfolioFeedItem item;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final url = item.post.imageUrl;

    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: scheme.surfaceContainerHighest,
          child: CachedNetworkImage(
            imageUrl: url,
            fit: BoxFit.cover,
            fadeInDuration: const Duration(milliseconds: 220),
            placeholder: (_, __) => Center(
              child: CircularProgressIndicator(
                color: scheme.primary,
                strokeWidth: 2,
              ),
            ),
            errorWidget: (_, __, ___) => Center(
              child: Icon(
                Icons.broken_image_outlined,
                size: 56,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 48, 20, 28),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.black.withOpacity(0.55),
                  Colors.black.withOpacity(0.85),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.barberName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                      ),
                ),
                if (item.post.description != null &&
                    item.post.description!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    item.post.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.85),
                        ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: scheme.primary,
                      foregroundColor: scheme.onPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                      ),
                    ),
                    onPressed: () {
                      context.push(
                        '/booking',
                        extra: BookingEntry(look: item),
                      );
                    },
                    child: const Text('Book this Look'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
