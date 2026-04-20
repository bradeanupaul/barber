import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/layout.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../booking/booking_time_slots.dart';
import '../providers/barber_dashboard_providers.dart';

Future<void> showFlashDropSheet(BuildContext context, WidgetRef ref) async {
  final barber = await ref.read(currentBarberProvider.future);
  if (barber == null || !context.mounted) return;

  final today = bookingCalendarDays(days: 1).first;
  final rawSlots = slotsForDay(today, openHour: 8, closeHour: 21);
  final slots = filterPastSlots(today, rawSlots);
  if (slots.isEmpty) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('No open slots left today for a Flash Drop.'),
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
      return _FlashDropForm(
        barberId: barber.id,
        slots: slots,
      );
    },
  );
}

class _FlashDropForm extends ConsumerStatefulWidget {
  const _FlashDropForm({
    required this.barberId,
    required this.slots,
  });

  final String barberId;
  final List<DateTime> slots;

  @override
  ConsumerState<_FlashDropForm> createState() => _FlashDropFormState();
}

class _FlashDropFormState extends ConsumerState<_FlashDropForm> {
  late DateTime _start;
  final _priceController = TextEditingController(text: '85');
  final _messageController = TextEditingController();
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _start = widget.slots.first;
  }

  @override
  void dispose() {
    _priceController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  DateTime get _end => _start.add(const Duration(minutes: 30));

  Future<void> _submit() async {
    final price = double.tryParse(_priceController.text.trim());
    if (price == null || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Enter a valid premium price.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      final client = ref.read(supabaseClientProvider);
      await client.from('flash_drops').insert(<String, dynamic>{
        'barber_id': widget.barberId,
        'start_time': _start.toUtc().toIso8601String(),
        'end_time': _end.toUtc().toIso8601String(),
        'premium_price': price,
        if (_messageController.text.trim().isNotEmpty)
          'message': _messageController.text.trim(),
      });
      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Flash Drop broadcast — clients see this slot at your premium.',
          ),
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
    final timeFmt = DateFormat.jm();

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
              'Flash Drop',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Pick a sudden opening today and broadcast it at a premium price.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 20),
            Text(
              'Start time',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in widget.slots)
                  ChoiceChip(
                    label: Text(timeFmt.format(s)),
                    selected: s == _start,
                    onSelected: (_) => setState(() => _start = s),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Slot length: 30 min · ends ${timeFmt.format(_end)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            TextField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Premium price (USD)',
                prefixText: '\$ ',
                border: OutlineInputBorder(),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _messageController,
              decoration: const InputDecoration(
                labelText: 'Short note to clients (optional)',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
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
                  : const Text('Broadcast Flash Drop'),
            ),
          ],
        ),
      ),
    );
  }
}
