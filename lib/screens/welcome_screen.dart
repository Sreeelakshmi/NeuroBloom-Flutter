import 'package:flutter/material.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.controller,
    required this.onOpenSignIn,
    required this.onOpenSignUp,
  });

  final NeuroBloomController controller;
  final VoidCallback onOpenSignIn;
  final VoidCallback onOpenSignUp;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SakuraBackdrop(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFCE8F0), SakuraColors.lavender],
                        ),
                        borderRadius: BorderRadius.circular(13),
                        border: Border.all(color: Colors.white),
                      ),
                      child: const Center(child: SakuraBlossomGlyph(size: 20)),
                    ),
                    const SizedBox(width: 10),
                    Text('NeuroBloom', style: sakuraDisplayStyle(fontSize: 22)),
                    const Spacer(),
                    OutlinedButton(
                      onPressed: onOpenSignIn,
                      child: const Text('Sign in'),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                GlassCard(
                  variant: GlassVariant.sakura,
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(22),
                        ),
                        child: Image.asset(
                          'assets/images/sakura-garden.webp',
                          height: 155,
                          fit: BoxFit.cover,
                          alignment: Alignment.centerRight,
                          errorBuilder: (_, _, _) => Container(
                            height: 140,
                            color: SakuraColors.roseSoft,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Learn together.\nGrow forever.',
                              style: sakuraDisplayStyle(
                                fontSize: 32,
                                height: 1.08,
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Build practical AI and machine learning skills with a flexible eight-month roadmap and a friend by your side.',
                              style: TextStyle(
                                color: SakuraColors.muted,
                                fontSize: 15,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                FilledButton(
                                  onPressed: onOpenSignUp,
                                  child: const Text('Create an account'),
                                ),
                                OutlinedButton(
                                  onPressed: () => controller.enterGuestPreview(),
                                  child: const Text('Explore the dashboard'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                const _FeatureTile(
                  icon: Icons.menu_book_rounded,
                  tone: 'rose',
                  title: 'Follow a clear roadmap',
                  body:
                      '17 Coursera courses, from Python libraries and maths to NLP and LLM engineering.',
                ),
                const SizedBox(height: 12),
                const _FeatureTile(
                  icon: Icons.spa_rounded,
                  tone: 'sage',
                  title: 'Build a portfolio',
                  body:
                      'Apply each phase to projects you can document on GitHub and discuss in interviews.',
                ),
                const SizedBox(height: 12),
                const _FeatureTile(
                  icon: Icons.people_alt_rounded,
                  tone: 'lavender',
                  title: 'Study with a friend',
                  body:
                      'Use separate accounts and see each other’s shared milestones and study hours live.',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.icon,
    required this.tone,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String tone;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ToneIconBox(icon: icon, tone: tone, size: 42, iconSize: 21),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: sakuraDisplayStyle(fontSize: 18),
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: SakuraColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
