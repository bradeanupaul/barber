import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/env.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Env.supabaseUrl.isEmpty || Env.supabaseAnonKey.isEmpty) {
    runApp(const _MissingSupabaseConfigApp());
    return;
  }

  await Supabase.initialize(
    url: Env.supabaseUrl,
    anonKey: Env.supabaseAnonKey,
  );

  runApp(const ProviderScope(child: BarberApp()));
}

/// Shown when `secrets.json` is missing keys or `--dart-define-from-file` was not used.
class _MissingSupabaseConfigApp extends StatelessWidget {
  const _MissingSupabaseConfigApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Barber',
      home: Scaffold(
        appBar: AppBar(title: const Text('Configurare Supabase')),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: SelectionArea(
              child: ListView(
                children: const [
                  Text(
                    'Lipsește URL-ul sau cheia anon Supabase.',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 16),
                  Text(
                    '1. Deschide fișierul secrets.json în rădăcina proiectului.\n'
                    '2. La SUPABASE_ANON_KEY pune cheia JWT lungă care începe cu eyJ… '
                    '(Supabase Dashboard → Project Settings → API → anon public).\n'
                    'Nu folosi cheia scurtă sb_publishable_… pentru acest SDK.\n'
                    '3. Oprește complet aplicația (q în terminal), apoi rulează din nou:\n'
                    '   flutter run -d chrome --dart-define-from-file=secrets.json\n\n'
                    'Important: după ce editezi secrets.json, trebuie un nou flutter run '
                    '(hot reload nu reîncarcă valorile din fișier).',
                    style: TextStyle(height: 1.45),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BarberApp extends ConsumerWidget {
  const BarberApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    return MaterialApp.router(
      title: 'Barber',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
