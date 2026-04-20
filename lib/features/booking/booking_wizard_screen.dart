import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/layout.dart';
import '../../models/enums/vibe_preference.dart';
import 'booking_time_slots.dart';
import 'data/booking_context_resolved.dart';
import 'models/booking_entry.dart';
import 'providers/booking_providers.dart';
import 'widgets/booking_success_view.dart';

class BookingWizardScreen extends ConsumerStatefulWidget {
  const BookingWizardScreen({
    super.key,
    required this.entry,
  });

  final BookingEntry entry;

  @override
  ConsumerState<BookingWizardScreen> createState() =>
      _BookingWizardScreenState();
}

class _BookingWizardScreenState extends ConsumerState<BookingWizardScreen> {
  BookingContextResolved? _ctx;
  Object? _resolveError;

  int _step = 0;
  static const _stepCount = 4;

  DateTime? _selectedDay;
  DateTime? _slotStart;
  VibePreference _vibe = VibePreference.chatty;
  bool _squad = false;
  int _squadCount = 1;
  bool _payWithWallet = true;
  bool _submitting = false;
  bool _showSuccess = false;

  @override
  void initState() {
    super.initState();
    _selectedDay = bookingCalendarDays(days: 14).first;
    _resolve();
  }

  Future<void> _resolve() async {
    try {
      final repo = ref.read(bookingContextRepositoryProvider);
      final ctx = await repo.resolve(widget.entry);
      if (!mounted) return;
      setState(() {
        _ctx = ctx;
        _resolveError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _resolveError = e);
    }
  }

  void _next() {
    if (_step < _stepCount - 1) {
      setState(() => _step++);
    }
  }

  void _back() {
    if (_step > 0) {
      setState(() => _step--);
    }
  }

  bool get _canContinueStep0 =>
      _ctx != null && _selectedDay != null && _slotStart != null;

  Future<void> _confirm() async {
    final ctx = _ctx!;
    final slot = _slotStart!;
    final end = slot.add(Duration(minutes: ctx.durationMinutes));

    final balance = ref.read(walletBalanceProvider).when(
          data: (v) => v,
          loading: () => 0.0,
          error: (_, __) => 0.0,
        );
    if (_payWithWallet && balance < ctx.price) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Not enough wallet balance for this booking.'),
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
      final repo = ref.read(bookingContextRepositoryProvider);

      await repo.submitBooking(
        ctx: ctx,
        startLocal: slot,
        endLocal: end,
        vibe: _vibe,
        squad: _squad,
        squadCount: _squadCount,
        payWithWallet: _payWithWallet,
        walletBalanceBefore: balance,
      );

      ref.invalidate(walletBalanceProvider);

      if (!mounted) return;
      setState(() {
        _submitting = false;
        _showSuccess = true;
      });
      await Future<void>.delayed(const Duration(milliseconds: 1800));
      if (!mounted) return;
      context.pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
    }
  }

  void _copySquadLink() {
    const uuid = Uuid();
    final link = 'https://barber.app/squad/${uuid.v4()}';
    Clipboard.setData(ClipboardData(text: link));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Link copied (placeholder): $link'),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_resolveError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Booking')),
        body: Center(
          child: Padding(
            padding: AppInsets.screen,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Cannot start booking',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  _resolveError.toString(),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => context.pop(),
                  child: const Text('Go back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (_ctx == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_showSuccess) {
      return const Scaffold(
        body: BookingSuccessView(),
      );
    }

    final ctx = _ctx!;
    final dayLabel = DateFormat.MMMd().format;
    final timeLabel = DateFormat.jm();

    return Scaffold(
      appBar: AppBar(
        title: Text(_titleForStep(_step)),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: _submitting ? null : () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: AppInsets.screenHorizontal.copyWith(top: 8, bottom: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: (_step + 1) / _stepCount,
                minHeight: 4,
              ),
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _step,
              children: [
                _TimeStep(
                  durationMinutes: ctx.durationMinutes,
                  selectedDay: _selectedDay!,
                  slotStart: _slotStart,
                  onDaySelected: (d) {
                    setState(() {
                      _selectedDay = d;
                      _slotStart = null;
                    });
                  },
                  onSlotSelected: (t) => setState(() => _slotStart = t),
                ),
                _VibeStep(
                  selected: _vibe,
                  onChanged: (v) => setState(() => _vibe = v),
                ),
                _SquadStep(
                  squad: _squad,
                  count: _squadCount,
                  onSquadChanged: (v) => setState(() => _squad = v),
                  onCountChanged: (c) => setState(() => _squadCount = c),
                  onShareLink: _copySquadLink,
                ),
                if (_slotStart != null)
                  _CheckoutStep(
                    ctx: ctx,
                    slotStart: _slotStart!,
                    vibe: _vibe,
                    squad: _squad,
                    squadCount: _squadCount,
                    payWithWallet: _payWithWallet,
                    onPayMethod: (w) => setState(() => _payWithWallet = w),
                    dayLabel: dayLabel(_selectedDay!),
                    timeLabel:
                        '${timeLabel.format(_slotStart!)} – ${timeLabel.format(_slotStart!.add(Duration(minutes: ctx.durationMinutes)))}',
                  )
                else
                  const Center(child: SizedBox.shrink()),
              ],
            ),
          ),
          _BottomBar(
            step: _step,
            lastStep: _stepCount - 1,
            canContinue: _step == 0 ? _canContinueStep0 : true,
            submitting: _submitting,
            onBack: _step == 0 ? null : _back,
            onNext: _step == _stepCount - 1 ? _confirm : _next,
            nextLabel: _step == _stepCount - 1 ? 'Confirm & pay' : 'Continue',
          ),
        ],
      ),
    );
  }

  String _titleForStep(int i) {
    switch (i) {
      case 0:
        return 'Pick a time';
      case 1:
        return 'Vibe check';
      case 2:
        return 'Squad';
      default:
        return 'Checkout';
    }
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.step,
    required this.lastStep,
    required this.canContinue,
    required this.submitting,
    required this.onBack,
    required this.onNext,
    required this.nextLabel,
  });

  final int step;
  final int lastStep;
  final bool canContinue;
  final bool submitting;
  final VoidCallback? onBack;
  final VoidCallback onNext;
  final String nextLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      top: false,
      child: Padding(
        padding: AppInsets.screen.copyWith(top: 8, bottom: 12),
        child: Row(
          children: [
            if (step > 0)
              OutlinedButton(
                onPressed: submitting ? null : onBack,
                style: OutlinedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
                child: const Text('Back'),
              )
            else
              const SizedBox(width: 88),
            const Spacer(),
            FilledButton(
              onPressed: (!canContinue || submitting) ? null : onNext,
              style: FilledButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              ),
              child: submitting
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: scheme.onPrimary,
                      ),
                    )
                  : Text(nextLabel),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeStep extends StatelessWidget {
  const _TimeStep({
    required this.durationMinutes,
    required this.selectedDay,
    required this.slotStart,
    required this.onDaySelected,
    required this.onSlotSelected,
  });

  final int durationMinutes;
  final DateTime selectedDay;
  final DateTime? slotStart;
  final ValueChanged<DateTime> onDaySelected;
  final ValueChanged<DateTime> onSlotSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final days = bookingCalendarDays(days: 14);
    var slots = slotsForDay(selectedDay);
    slots = filterPastSlots(selectedDay, slots);

    return ListView(
      padding: AppInsets.screen.copyWith(bottom: 24),
      children: [
        Text(
          'Select a date',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: days.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) {
              final d = days[i];
              final sel = d.year == selectedDay.year &&
                  d.month == selectedDay.month &&
                  d.day == selectedDay.day;
              return GestureDetector(
                onTap: () => onDaySelected(d),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    color: sel
                        ? scheme.primaryContainer
                        : scheme.surfaceContainerHighest,
                    border: Border.all(
                      color: sel ? scheme.primary : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat.E().format(d),
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      Text(
                        '${d.day}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Available times ($durationMinutes min slot)',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        if (slots.isEmpty)
          Text(
            'No more slots today — pick another date.',
            style: Theme.of(context).textTheme.bodyMedium,
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: slots.map((t) {
              final active = slotStart != null &&
                  slotStart!.year == t.year &&
                  slotStart!.month == t.month &&
                  slotStart!.day == t.day &&
                  slotStart!.hour == t.hour &&
                  slotStart!.minute == t.minute;
              return FilterChip(
                label: Text(DateFormat.jm().format(t)),
                selected: active,
                onSelected: (_) => onSlotSelected(t),
              );
            }).toList(),
          ),
      ],
    );
  }
}

class _VibeStep extends StatelessWidget {
  const _VibeStep({
    required this.selected,
    required this.onChanged,
  });

  final VibePreference selected;
  final ValueChanged<VibePreference> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final options = <(VibePreference, String, String, IconData)>[
      (
        VibePreference.silent,
        'Silent appointment',
        'No talking — just the cut.',
        Icons.volume_off_rounded,
      ),
      (
        VibePreference.chatty,
        'Chatty',
        'Friendly conversation during your visit.',
        Icons.chat_bubble_outline_rounded,
      ),
      (
        VibePreference.music,
        'My music',
        'You bring the playlist vibe.',
        Icons.music_note_rounded,
      ),
    ];

    return ListView(
      padding: AppInsets.screen,
      children: [
        Text(
          'What energy do you want?',
          style: Theme.of(context).textTheme.bodyLarge,
        ),
        const SizedBox(height: 20),
        ...options.map((o) {
          final sel = selected == o.$1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Material(
              color: sel
                  ? scheme.primaryContainer.withOpacity(0.5)
                  : scheme.surfaceContainerHighest,
              borderRadius: AppRadius.cardBorderRadius,
              child: InkWell(
                onTap: () => onChanged(o.$1),
                borderRadius: AppRadius.cardBorderRadius,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      Icon(o.$4, color: scheme.primary, size: 28),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              o.$2,
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              o.$3,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      if (sel)
                        Icon(Icons.check_circle_rounded, color: scheme.primary),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _SquadStep extends StatelessWidget {
  const _SquadStep({
    required this.squad,
    required this.count,
    required this.onSquadChanged,
    required this.onCountChanged,
    required this.onShareLink,
  });

  final bool squad;
  final int count;
  final ValueChanged<bool> onSquadChanged;
  final ValueChanged<int> onCountChanged;
  final VoidCallback onShareLink;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: AppInsets.screen,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Bring friends?'),
          subtitle: const Text('Squad booking — coordinate together.'),
          value: squad,
          onChanged: onSquadChanged,
        ),
        if (squad) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Friends joining',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const Spacer(),
              IconButton.filledTonal(
                onPressed: count > 1 ? () => onCountChanged(count - 1) : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  '$count',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton.filledTonal(
                onPressed:
                    count < 12 ? () => onCountChanged(count + 1) : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: onShareLink,
            icon: const Icon(Icons.link_rounded),
            label: const Text('Generate shareable squad link'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Link generation is a UI placeholder — we copy a sample URL to the clipboard.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

class _CheckoutStep extends ConsumerWidget {
  const _CheckoutStep({
    required this.ctx,
    required this.slotStart,
    required this.vibe,
    required this.squad,
    required this.squadCount,
    required this.payWithWallet,
    required this.onPayMethod,
    required this.dayLabel,
    required this.timeLabel,
  });

  final BookingContextResolved ctx;
  final DateTime slotStart;
  final VibePreference vibe;
  final bool squad;
  final int squadCount;
  final bool payWithWallet;
  final ValueChanged<bool> onPayMethod;
  final String dayLabel;
  final String timeLabel;

  String _vibeLabel(VibePreference v) {
    switch (v) {
      case VibePreference.silent:
        return 'Silent';
      case VibePreference.chatty:
        return 'Chatty';
      case VibePreference.music:
        return 'My music';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final walletAsync = ref.watch(walletBalanceProvider);
    final balance = walletAsync.when(
      data: (v) => v,
      loading: () => 0.0,
      error: (_, __) => 0.0,
    );
    final canWallet = balance >= ctx.price;

    return ListView(
      padding: AppInsets.screen,
      children: [
        Text(
          ctx.summaryTitle,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        if (ctx.summarySubtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            ctx.summarySubtitle!,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: AppRadius.cardBorderRadius,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row(context, 'When', '$dayLabel · $timeLabel'),
              _row(context, 'Vibe', _vibeLabel(vibe)),
              _row(
                context,
                'Squad',
                squad ? 'Yes · $squadCount friends' : 'Just me',
              ),
              const Divider(height: 28),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '\$${ctx.price.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: scheme.primary,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text(
          'Pay with',
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: 8),
        RadioListTile<bool>(
          value: true,
          groupValue: payWithWallet,
          onChanged: canWallet
              ? (v) {
                  if (v != null) onPayMethod(v);
                }
              : null,
          title: const Text('Digital wallet'),
          subtitle: Text(
            canWallet
                ? 'Balance: \$${balance.toStringAsFixed(2)}'
                : 'Insufficient balance (\$${balance.toStringAsFixed(2)})',
          ),
        ),
        RadioListTile<bool>(
          value: false,
          groupValue: payWithWallet,
          onChanged: (v) {
            if (v != null) onPayMethod(v);
          },
          title: const Text('Card'),
          subtitle: const Text('UI only — no charge in this build'),
        ),
        if (!canWallet && payWithWallet)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Choose card or top up wallet to use balance.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.error,
                  ),
            ),
          ),
      ],
    );
  }

  Widget _row(BuildContext context, String k, String v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              k,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: Text(
              v,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}
