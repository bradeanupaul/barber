import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../core/constants/layout.dart';
import '../../core/supabase/supabase_providers.dart';

class VirtualConsultScreen extends ConsumerStatefulWidget {
  const VirtualConsultScreen({super.key});

  @override
  ConsumerState<VirtualConsultScreen> createState() =>
      _VirtualConsultScreenState();
}

class _VirtualConsultScreenState extends ConsumerState<VirtualConsultScreen> {
  final _budgetController = TextEditingController();
  final _descController = TextEditingController();
  XFile? _current;
  XFile? _desired;
  bool _submitting = false;

  @override
  void dispose() {
    _budgetController.dispose();
    _descController.dispose();
    super.dispose();
  }

  Future<void> _pick(bool current) async {
    final picker = ImagePicker();
    final x = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (x == null) return;
    setState(() {
      if (current) {
        _current = x;
      } else {
        _desired = x;
      }
    });
  }

  Future<void> _submit() async {
    if (_current == null || _desired == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Add both photos.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
      return;
    }
    final budget = double.tryParse(_budgetController.text.trim());
    if (budget == null || budget <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Enter a valid budget.'),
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
      final uid = client.auth.currentUser?.id;
      if (uid == null) throw StateError('Not signed in');

      final id = const Uuid().v4();
      final bucket = 'consult-photos';
      final currentPath = '$uid/$id-current.jpg';
      final desiredPath = '$uid/$id-desired.jpg';

      await client.storage.from(bucket).upload(
            currentPath,
            File(_current!.path),
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
      await client.storage.from(bucket).upload(
            desiredPath,
            File(_desired!.path),
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );

      final currentUrl =
          client.storage.from(bucket).getPublicUrl(currentPath);
      final desiredUrl =
          client.storage.from(bucket).getPublicUrl(desiredPath);

      await client.from('virtual_consults').insert(<String, dynamic>{
        'client_id': uid,
        'current_look_image_url': currentUrl,
        'desired_look_image_url': desiredUrl,
        'budget': budget,
        'description': _descController.text.trim().isEmpty
            ? null
            : _descController.text.trim(),
        'status': 'open',
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Virtual consult submitted.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Upload failed. Create a public storage bucket "consult-photos" in Supabase '
            'and allow authenticated uploads, or check RLS. ${e.toString()}',
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Virtual consult'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: ListView(
        padding: AppInsets.screen,
        children: [
          Text(
            'Reverse bidding',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Upload your current hair and a Pinterest inspiration, set a budget, and barbers can bid.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          _PhotoCard(
            label: 'Current hair',
            file: _current,
            onTap: () => _pick(true),
          ),
          const SizedBox(height: 16),
          _PhotoCard(
            label: 'Desired look (e.g. Pinterest)',
            file: _desired,
            onTap: () => _pick(false),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _budgetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Budget (USD)',
              prefixText: '\$ ',
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Notes (optional)',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: _submitting
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: scheme.onPrimary,
                    ),
                  )
                : const Text('Submit request'),
          ),
        ],
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.label,
    required this.file,
    required this.onTap,
  });

  final String label;
  final XFile? file;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surfaceContainerHighest,
      borderRadius: AppRadius.cardBorderRadius,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.cardBorderRadius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  color: scheme.surfaceContainerHigh,
                ),
                clipBehavior: Clip.antiAlias,
                child: file == null
                    ? Icon(
                        Icons.add_photo_alternate_outlined,
                        color: scheme.onSurfaceVariant,
                      )
                    : const Icon(Icons.check_circle_rounded, color: Colors.green),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      file == null ? 'Tap to upload' : file!.name,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
