import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/app_config.dart';
import 'models/learning.dart';
import 'screens/auth_screen.dart';
import 'screens/welcome_screen.dart';
import 'screens/workspace_shell.dart';
import 'services/supabase_service.dart';
import 'state/neurobloom_controller.dart';
import 'theme/sakura_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ensureTimezonesInitialized();
  await initializeDateFormatting('en_GB');

  SupabaseService? supabaseService;
  if (AppConfig.isSupabaseConfigured) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey,
    );
    supabaseService = SupabaseService(Supabase.instance.client);
  }

  final controller = NeuroBloomController(supabase: supabaseService);
  runApp(NeuroBloomApp(controller: controller));
  await controller.initialize();
}

class NeuroBloomApp extends StatefulWidget {
  const NeuroBloomApp({super.key, required this.controller});

  final NeuroBloomController controller;

  @override
  State<NeuroBloomApp> createState() => _NeuroBloomAppState();
}

class _NeuroBloomAppState extends State<NeuroBloomApp> {
  AuthMode? _activeAuthMode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NeuroBloom',
      debugShowCheckedModeBanner: false,
      theme: buildSakuraTheme(),
      home: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          final ctrl = widget.controller;

          if (_activeAuthMode != null) {
            return AuthScreen(
              controller: ctrl,
              initialMode: _activeAuthMode!,
              onBack: () => setState(() => _activeAuthMode = null),
            );
          }

          if (ctrl.isLoading || ctrl.catalog == null) {
            return const Scaffold(
              body: SakuraBackdrop(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SakuraBlossomGlyph(size: 42),
                      SizedBox(height: 14),
                      CircularProgressIndicator(color: SakuraColors.rose),
                    ],
                  ),
                ),
              ),
            );
          }

          if (ctrl.error != null) {
            return Scaffold(
              body: SakuraBackdrop(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: GlassCard(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('NeuroBloom', style: sakuraDisplayStyle(fontSize: 24)),
                          const SizedBox(height: 8),
                          Text(ctrl.error!, textAlign: TextAlign.center),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: ctrl.enterGuestPreview,
                            child: const Text('Open Guest Preview'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }

          if (ctrl.mode == AppMode.welcome) {
            return WelcomeScreen(
              controller: ctrl,
              onOpenSignIn: () =>
                  setState(() => _activeAuthMode = AuthMode.login),
              onOpenSignUp: () =>
                  setState(() => _activeAuthMode = AuthMode.signUp),
            );
          }

          return WorkspaceShell(
            controller: ctrl,
            onOpenAuth: (mode) => setState(() => _activeAuthMode = mode),
          );
        },
      ),
    );
  }
}
