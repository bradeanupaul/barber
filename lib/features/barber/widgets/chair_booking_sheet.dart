import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../core/constants/layout.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../providers/barber_dashboard_providers.dart';

Future<void> showChairBookingSheet(
  BuildContext context,
  WidgetRef ref, {
  required ChairListingMapRow row,
}) async {
  final barber = await ref.read(currentBarberProvider.future);
  if (barber == null) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Link a barber profile before renting a chair.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
    }
    return;
  }

  if (!context.mounted) return;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    ),
    builder: (ctx) {
      return _ChairBookingForm(
        row: row,
        renterBarberId: barber.id,
      );
    },
  );
}

class _ChairBookingForm extends ConsumerStatefulWidget {
  const _ChairBookingForm({
    required this.row,
    required this.renterBarberId,
  });

  final ChairListingMapRow row;
  final String renterBarberId;

  @override
  ConsumerState<_ChairBookingForm> createState() => _ChairBookingFormState();
}

class _ChairBookingFormState extends ConsumerState<_ChairBookingForm> {
  bool _hourly = true;
  DateTime? _day;
  DateTimeRange? _range;
  int _hours = 4;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final n = DateTime.now();
    _day = DateTime(n.year, n.month, n.day);
    _range = DateTimeRange(
      start: _day!,
      end: _day!.add(const Duration(days: 1)),
    );
  }

  double get _total {
    final listing = widget.row.listing;
    if (_hourly) {
      return _hours * listing.hourlyRate;
    }
    if (_range == null) return 0;
    final days = _range!.end.difference(_range!.start).inDays + 1;
    return days * listing.dailyRate;
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _day ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _pickRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialDateRange: _range,
    );
    if (picked != null) setState(() => _range = picked);
  }

  Future<void> _submit() async {
    final listing = widget.row.listing;
    late DateTime start;
    late DateTime end;
    late String rateType;
    late double total;

    if (_hourly) {
      if (_day == null) return;
      start = _day!;
      end = _day!;
      rateType = 'hourly';
      total = _hours * listing.hourlyRate;
    } else {
      if (_range == null) return;
      start = DateTime(
        _range!.start.year,
        _range!.start.month,
        _range!.start.day,
      );
      end = DateTime(
        _range!.end.year,
        _range!.end.month,
        _range!.end.day,
      );
      rateType = 'daily';
      final days = _range!.end.difference(_range!.start).inDays + 1;
      total = days * listing.dailyRate;
    }

    setState(() => _submitting = true);
    try {
      final client = ref.read(supabaseClientProvider);
      await client.from('chair_rentals').insert(<String, dynamic>{
        'listing_id': listing.id,
        'renter_barber_id': widget.renterBarberId,
        'start_date': start.toIso8601String().split('T').first,
        'end_date': end.toIso8601String().split('T').first,
        'rate_type': rateType,
        'total_price': total,
      });
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Chair booked — \$${total.toStringAsFixed(2)}'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final listing = widget.row.listing;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 24,
        top: 8,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.row.orgName,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            if (widget.row.orgAddress != null)
              Text(
                widget.row.orgAddress!,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            const SizedBox(height: 8),
            Text(
              listing.title,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment<bool>(
                  value: true,
                  label: Text('Hourly'),
                  icon: Icon(Icons.schedule_rounded),
                ),
                ButtonSegment<bool>(
                  value: false,
                  label: Text('Daily'),
                  icon: Icon(Icons.calendar_month_rounded),
                ),
              ],
              selected: {_hourly},
              onSelectionChanged: (s) {
                setState(() => _hourly = s.first);
              },
            ),
            const SizedBox(height: 20),
            if (_hourly) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Day'),
                subtitle: Text(
                  _day == null
                      ? '—'
                      : MaterialLocalizations.of(context).formatFullDate(_day!),
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _pickDay,
              ),
              Row(
                children: [
                  Text(
                    'Hours',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Expanded(
                    child: Slider(
                      value: _hours.toDouble(),
                      min: 1,
                      max: 12,
                      divisions: 11,
                      label: '$_hours h',
                      onChanged: (v) => setState(() => _hours = v.round()),
                    ),
                  ),
                  Text('$_hours h'),
                ],
              ),
              Text(
                '\$${listing.hourlyRate.toStringAsFixed(2)}/hr',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ] else ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Date range'),
                subtitle: Text(
                  _range == null
                      ? '—'
                      : '${MaterialLocalizations.of(context).formatShortDate(_range!.start)} – ${MaterialLocalizations.of(context).formatShortDate(_range!.end)}',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: _pickRange,
              ),
              Text(
                '\$${listing.dailyRate.toStringAsFixed(2)}/day',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest,
                borderRadius: AppRadius.cardBorderRadius,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Estimated total',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '\$${_total.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submitting ? null : _submit,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
              ),
              child: _submitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Confirm chair rental'),
            ),
          ],
        ),
      ),
    );
  }
}
