import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

class KudosButton extends StatefulWidget {
  const KudosButton({
    super.key,
    required this.controller,
    required this.recipientId,
  });

  final NeuroBloomController controller;
  final String recipientId;

  @override
  State<KudosButton> createState() => _KudosButtonState();
}

class _KudosButtonState extends State<KudosButton> {
  bool _sent = false;
  bool _pending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final sent = await widget.controller.hasSentKudosToday(widget.recipientId);
    if (mounted) setState(() => _sent = sent);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        OutlinedButton.icon(
          onPressed: (_sent || _pending)
              ? null
              : () async {
                  setState(() {
                    _pending = true;
                    _error = null;
                  });
                  try {
                    await widget.controller.sendKudos(widget.recipientId);
                    if (mounted) setState(() => _sent = true);
                  } catch (e) {
                    if (mounted) setState(() => _error = e.toString());
                  } finally {
                    if (mounted) setState(() => _pending = false);
                  }
                },
          icon: SakuraBlossomGlyph(
            size: 16,
            fill: _sent ? SakuraColors.sageSoft : SakuraColors.primaryPink,
          ),
          label: Text(
            _sent
                ? 'Blossom sent'
                : _pending
                    ? 'Sending…'
                    : 'Send kudos',
          ),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              _error!.replaceFirst('Exception: ', ''),
              style: const TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ),
      ],
    );
  }
}

class SamplePartnerCard extends StatelessWidget {
  const SamplePartnerCard({super.key, required this.controller});
  final NeuroBloomController controller;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: SakuraColors.primaryPink.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PhasePill(text: 'Partner preview', tone: 'lavender'),
          const SizedBox(height: 10),
          Row(
            children: [
              const LearnerAvatar(name: 'Mira S', radius: 22),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mira',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                    ),
                    Text(
                      'Studying NumPy arrays · 50 min today',
                      style: TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                    ),
                  ],
                ),
              ),
              KudosButton(controller: controller, recipientId: 'sample'),
            ],
          ),
        ],
      ),
    );
  }
}

Future<void> showPartnerInviteSheet({
  required BuildContext context,
  required NeuroBloomController controller,
  VoidCallback? onNavigateSignUp,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _PartnerInviteSheet(
      controller: controller,
      onNavigateSignUp: onNavigateSignUp == null
          ? null
          : () {
              Navigator.of(ctx).pop();
              onNavigateSignUp();
            },
    ),
  );
}

class _PartnerInviteSheet extends StatefulWidget {
  const _PartnerInviteSheet({
    required this.controller,
    this.onNavigateSignUp,
  });

  final NeuroBloomController controller;
  final VoidCallback? onNavigateSignUp;

  @override
  State<_PartnerInviteSheet> createState() => _PartnerInviteSheetState();
}

class _PartnerInviteSheetState extends State<_PartnerInviteSheet> {
  String? _inviteLink;
  String? _inviteToken;
  final _acceptCtrl = TextEditingController();
  bool _pending = false;
  bool _copied = false;
  String? _error;

  @override
  void dispose() {
    _acceptCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isPreview = widget.controller.isPreview;
    final bottom = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottom),
      decoration: const BoxDecoration(
        color: SakuraColors.canvas,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const ToneIconBox(icon: Icons.local_florist_rounded, tone: 'rose'),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Invite a study partner', style: sakuraDisplayStyle(fontSize: 20)),
                      Text(
                        isPreview
                            ? 'Create an account to invite a friend to your own two-person group.'
                            : 'Create a single-use link or code. Expires after 72 hours.',
                        style: const TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SamplePartnerCard(controller: widget.controller),
            const SizedBox(height: 16),
            if (isPreview) ...[
              if (widget.onNavigateSignUp != null)
                FilledButton(
                  onPressed: widget.onNavigateSignUp,
                  child: const Text('Create an account to invite a friend'),
                ),
            ] else ...[
              if (_inviteLink != null) ...[
                TextField(
                  readOnly: true,
                  controller: TextEditingController(text: _inviteLink),
                  decoration: const InputDecoration(labelText: 'Invitation link'),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: _inviteLink!));
                          setState(() => _copied = true);
                        },
                        icon: Icon(_copied ? Icons.check_rounded : Icons.copy_rounded, size: 17),
                        label: Text(_copied ? 'Copied link' : 'Copy link'),
                      ),
                    ),
                    if (_inviteToken != null) ...[
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: _inviteToken!));
                            if (context.mounted) {
                              widget.controller.showToast('Token copied');
                            }
                          },
                          icon: const Icon(Icons.key_rounded, size: 17),
                          label: const Text('Copy code'),
                        ),
                      ),
                    ],
                  ],
                ),
              ] else
                FilledButton.icon(
                  onPressed: _pending
                      ? null
                      : () async {
                          setState(() {
                            _pending = true;
                            _error = null;
                          });
                          try {
                            final res = await widget.controller.createInvite();
                            setState(() {
                              _inviteLink = res.link;
                              _inviteToken = res.token;
                            });
                          } catch (e) {
                            setState(() => _error = e.toString());
                          } finally {
                            if (mounted) setState(() => _pending = false);
                          }
                        },
                  icon: const Icon(Icons.link_rounded, size: 18),
                  label: Text(_pending ? 'Creating…' : 'Create invitation link'),
                ),
              const SizedBox(height: 18),
              const Divider(),
              const SizedBox(height: 10),
              const Text(
                'Have an invitation link or code?',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _acceptCtrl,
                decoration: const InputDecoration(
                  labelText: 'Paste invite link or 64-char token',
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _pending
                    ? null
                    : () async {
                        setState(() {
                          _pending = true;
                          _error = null;
                        });
                        try {
                          await widget.controller.acceptInvite(_acceptCtrl.text);
                          if (context.mounted) Navigator.of(context).pop();
                        } catch (e) {
                          setState(() => _error = e.toString());
                        } finally {
                          if (mounted) setState(() => _pending = false);
                        }
                      },
                icon: const Icon(Icons.people_alt_rounded, size: 18),
                label: const Text('Accept invitation'),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!.replaceFirst('Exception: ', ''),
                style: const TextStyle(color: Colors.redAccent, fontSize: 13),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
