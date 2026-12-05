import 'package:flutter/material.dart';
import '../models/catalog.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key, required this.controller});
  final NeuroBloomController controller;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        NotesSection(controller: controller),
      ],
    );
  }
}

class NotesSection extends StatelessWidget {
  const NotesSection({
    super.key,
    required this.controller,
    this.scopedCourse,
  });

  final NeuroBloomController controller;
  final Course? scopedCourse;

  Future<void> _openNoteDialog(
    BuildContext context, {
    UserNote? existing,
  }) async {
    final catalog = controller.catalog!;
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final bodyCtrl = TextEditingController(text: existing?.body ?? '');
    var courseId = existing?.courseId ?? scopedCourse?.id ?? '';
    String? error;
    var pending = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.fromLTRB(
            20,
            16,
            20,
            20 + MediaQuery.of(ctx).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: SakuraColors.canvas,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing != null
                      ? 'Edit note'
                      : scopedCourse != null
                          ? 'New course note'
                          : 'New note',
                  style: sakuraDisplayStyle(fontSize: 21),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  maxLength: 160,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue:
                      catalog.courses.any((c) => c.id == courseId) ? courseId : '',
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Course'),
                  items: [
                    const DropdownMenuItem(value: '', child: Text('General note')),
                    ...catalog.courses.map(
                      (c) => DropdownMenuItem(
                        value: c.id,
                        child: Text(c.title, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: (v) {
                    if (v != null) setModalState(() => courseId = v);
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: bodyCtrl,
                  maxLines: 6,
                  maxLength: 30000,
                  decoration: const InputDecoration(labelText: 'Note'),
                ),
                if (error != null) ...[
                  Text(error!, style: const TextStyle(color: Colors.redAccent)),
                  const SizedBox(height: 8),
                ],
                FilledButton(
                  onPressed: pending
                      ? null
                      : () async {
                          setModalState(() {
                            pending = true;
                            error = null;
                          });
                          try {
                            await controller.saveNote(
                              existingId: existing?.id,
                              courseId: courseId,
                              title: titleCtrl.text,
                              body: bodyCtrl.text,
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          } catch (e) {
                            setModalState(() => error =
                                e.toString().replaceFirst('Exception: ', ''));
                          } finally {
                            if (ctx.mounted) setModalState(() => pending = false);
                          }
                        },
                  child: const Text('Save note'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final catalog = controller.catalog!;
    final notes = controller.snapshot.notes
        .where((n) => scopedCourse == null || n.courseId == scopedCourse!.id)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    scopedCourse != null ? 'Private course notes' : 'Notes',
                    style: sakuraDisplayStyle(
                      fontSize: scopedCourse != null ? 20 : 26,
                    ),
                  ),
                  Text(
                    scopedCourse != null
                        ? 'Capture ideas from this course.'
                        : 'Keep a private notebook for concepts, experiments and questions.',
                    style: const TextStyle(color: SakuraColors.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => _openNoteDialog(context),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('New note'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (notes.isEmpty)
          const GlassCard(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Saved notes will appear here.',
                  style: TextStyle(color: SakuraColors.muted),
                ),
              ),
            ),
          )
        else
          ...notes.map((n) {
            final courseTitle = n.courseId == null
                ? 'General'
                : (catalog.courses
                        .where((c) => c.id == n.courseId)
                        .firstOrNull
                        ?.title ??
                    'General');
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    PhasePill(text: courseTitle, tone: 'lavender'),
                    const SizedBox(height: 8),
                    Text(n.title, style: sakuraDisplayStyle(fontSize: 18)),
                    ExpansionTile(
                      tilePadding: EdgeInsets.zero,
                      title: const Text(
                        'Read note',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Text(
                              n.body,
                              style: const TextStyle(fontSize: 13.5, height: 1.45),
                            ),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _openNoteDialog(context, existing: n),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Edit'),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: () => controller.deleteNote(n.id),
                          icon: const Icon(Icons.delete_outline_rounded, size: 16),
                          label: const Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
