import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/constants/layout.dart';
import '../providers/map_providers.dart';

Future<void> showMapFiltersSheet(BuildContext context, WidgetRef ref) {
  final scheme = Theme.of(context).colorScheme;
  final filters = ref.read(mapFiltersProvider);

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: scheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _MapFiltersBody(initial: filters),
  );
}

class _MapFiltersBody extends ConsumerStatefulWidget {
  const _MapFiltersBody({required this.initial});

  final MapFilters initial;

  @override
  ConsumerState<_MapFiltersBody> createState() => _MapFiltersBodyState();
}

class _MapFiltersBodyState extends ConsumerState<_MapFiltersBody> {
  late double _maxPrice;
  late double _minRating;
  late bool _openOnly;

  @override
  void initState() {
    super.initState();
    _maxPrice = widget.initial.maxPrice;
    _minRating = widget.initial.minRating;
    _openOnly = widget.initial.openOnly;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 16,
        bottom: MediaQuery.paddingOf(context).bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: scheme.outline.withOpacity(0.5),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Filters',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tune salons by price, rating, and availability.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Text(
            'Max starting price: \$${_maxPrice.round()}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Slider(
            value: _maxPrice.clamp(10, 500),
            min: 10,
            max: 500,
            divisions: 49,
            label: '\$${_maxPrice.round()}',
            onChanged: (v) => setState(() => _maxPrice = v),
          ),
          const SizedBox(height: 8),
          Text(
            'Minimum avg. rating: ${_minRating.toStringAsFixed(1)}',
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Slider(
            value: _minRating.clamp(0, 5),
            min: 0,
            max: 5,
            divisions: 50,
            label: _minRating.toStringAsFixed(1),
            onChanged: (v) => setState(() => _minRating = v),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Active salons only'),
            subtitle: const Text('Hide listings marked inactive'),
            value: _openOnly,
            onChanged: (v) => setState(() => _openOnly = v),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      _maxPrice = 500;
                      _minRating = 0;
                      _openOnly = false;
                    });
                  },
                  child: const Text('Reset'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton(
                  onPressed: () {
                    ref.read(mapFiltersProvider.notifier).state = MapFilters(
                      maxPrice: _maxPrice,
                      minRating: _minRating,
                      openOnly: _openOnly,
                    );
                    Navigator.of(context).pop();
                  },
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                  ),
                  child: const Text('Apply'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
