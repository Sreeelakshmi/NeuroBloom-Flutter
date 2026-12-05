import 'package:flutter/material.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    required this.onOpenSignUp,
    required this.onOpenResetPassword,
  });

  final NeuroBloomController controller;
  final VoidCallback onOpenSignUp;
  final VoidCallback onOpenResetPassword;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _avatarCtrl;
  late TextEditingController _degreeCtrl;
  late TextEditingController _specCtrl;
  late TextEditingController _tzCtrl;
  late TextEditingController _weeklyMinCtrl;
  late TextEditingController _weeklyMaxCtrl;
  late TextEditingController _dailyCtrl;
  late String _learningStart;

  bool _pending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _syncFromProfile(widget.controller.snapshot.profile);
  }

  void _syncFromProfile(Profile p) {
    _nameCtrl = TextEditingController(text: p.displayName);
    _avatarCtrl = TextEditingController(text: p.avatarUrl ?? '');
    _degreeCtrl = TextEditingController(text: p.degree);
    _specCtrl = TextEditingController(text: p.specialization);
    _tzCtrl = TextEditingController(text: p.timezone);
    _weeklyMinCtrl = TextEditingController(text: '${p.weeklyMinutes}');
    _weeklyMaxCtrl = TextEditingController(text: '${p.weeklyMinutesCeiling}');
    _dailyCtrl = TextEditingController(text: '${p.dailyMinutes}');
    _learningStart = p.learningStart;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _avatarCtrl.dispose();
    _degreeCtrl.dispose();
    _specCtrl.dispose();
    _tzCtrl.dispose();
    _weeklyMinCtrl.dispose();
    _weeklyMaxCtrl.dispose();
    _dailyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;
    final p = ctrl.snapshot.profile;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Text('Settings', style: sakuraDisplayStyle(fontSize: 26)),
        const SizedBox(height: 4),
        const Text(
          'Personalise your learning profile and study targets.',
          style: TextStyle(color: SakuraColors.muted, fontSize: 13.5),
        ),
        const SizedBox(height: 14),
        GlassCard(
          variant: GlassVariant.sakura,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  LearnerAvatar(
                    name: p.displayName,
                    url: p.avatarUrl,
                    radius: 26,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.displayName, style: sakuraDisplayStyle(fontSize: 19)),
                        Text(
                          p.specialization,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: SakuraColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.tune_rounded, color: SakuraColors.muted),
                ],
              ),
              const SizedBox(height: 16),
              if (ctrl.isPreview) ...[
                const Text(
                  'You are currently exploring NeuroBloom in local Guest Preview mode. Create an account to sync across devices and study with a partner.',
                  style: TextStyle(fontSize: 13, color: SakuraColors.muted),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: widget.onOpenSignUp,
                  child: const Text('Create an account to personalise'),
                ),
              ] else ...[
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Display name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _avatarCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Avatar URL',
                    hintText: 'https://…',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _degreeCtrl,
                  decoration: const InputDecoration(labelText: 'Degree'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _specCtrl,
                  decoration: const InputDecoration(labelText: 'Specialization'),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.parse(_learningStart),
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setState(() {
                              _learningStart =
                                  picked.toIso8601String().substring(0, 10);
                            });
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(
                            labelText: 'Learning start date',
                          ),
                          child: Text(dateLabel(_learningStart)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _tzCtrl,
                        decoration: const InputDecoration(labelText: 'Time zone'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _weeklyMinCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Weekly min (min)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _weeklyMaxCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Weekly max (min)',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _dailyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Daily study target (minutes)',
                  ),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 8),
                  Text(_error!, style: const TextStyle(color: Colors.redAccent)),
                ],
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: _pending
                      ? null
                      : () async {
                          setState(() {
                            _pending = true;
                            _error = null;
                          });
                          try {
                            await ctrl.updateProfile(
                              p.copyWith(
                                displayName: _nameCtrl.text.trim(),
                                avatarUrl: _avatarCtrl.text.trim(),
                                clearAvatar: _avatarCtrl.text.trim().isEmpty,
                                degree: _degreeCtrl.text.trim(),
                                specialization: _specCtrl.text.trim(),
                                learningStart: _learningStart,
                                timezone: _tzCtrl.text.trim(),
                                weeklyMinutes:
                                    int.tryParse(_weeklyMinCtrl.text.trim()) ??
                                        p.weeklyMinutes,
                                weeklyMinutesCeiling:
                                    int.tryParse(_weeklyMaxCtrl.text.trim()) ??
                                        p.weeklyMinutesCeiling,
                                dailyMinutes:
                                    int.tryParse(_dailyCtrl.text.trim()) ??
                                        p.dailyMinutes,
                              ),
                            );
                          } catch (e) {
                            setState(() => _error =
                                e.toString().replaceFirst('Exception: ', ''));
                          } finally {
                            if (mounted) setState(() => _pending = false);
                          }
                        },
                  child: Text(_pending ? 'Saving…' : 'Save profile'),
                ),
              ],
            ],
          ),
        ),
        if (!ctrl.isPreview) ...[
          const SizedBox(height: 14),
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Account access', style: sakuraDisplayStyle(fontSize: 19)),
                const Text(
                  'Choose a new password while you are signed in.',
                  style: TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: widget.onOpenResetPassword,
                      child: const Text('Change password'),
                    ),
                    TextButton(
                      onPressed: ctrl.signOut,
                      child: const Text('Sign out'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ] else ...[
          const SizedBox(height: 14),
          OutlinedButton(
            onPressed: ctrl.exitToWelcome,
            child: const Text('Back to Welcome screen'),
          ),
        ],
      ],
    );
  }
}
