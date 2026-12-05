import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/catalog.dart';
import '../models/learning.dart';
import '../state/neurobloom_controller.dart';
import '../theme/sakura_theme.dart';

class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({super.key, required this.controller});
  final NeuroBloomController controller;

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  String _statusFilter = 'all';

  Future<void> _openProjectForm({
    ProjectRecord? existing,
    ProjectTemplate? template,
  }) async {
    final ctrl = widget.controller;
    final titleCtrl =
        TextEditingController(text: existing?.title ?? template?.title ?? '');
    final descCtrl = TextEditingController(
        text: existing?.description ?? template?.description ?? '');
    final skillsCtrl =
        TextEditingController(text: existing?.skills ?? template?.skills ?? '');
    final langCtrl =
        TextEditingController(text: existing?.languages ?? 'Python');
    final libsCtrl = TextEditingController(
        text: existing?.libraries ?? template?.libraries ?? '');
    final datasetCtrl = TextEditingController(text: existing?.dataset ?? '');
    final repoCtrl = TextEditingController(text: existing?.repository ?? '');
    final metricsCtrl = TextEditingController(text: existing?.metrics ?? '');
    final screensCtrl =
        TextEditingController(text: existing?.screenshots ?? '');
    final docsCtrl =
        TextEditingController(text: existing?.documentation ?? '');
    var status = existing?.status ?? 'Planned';
    var startedOn = existing?.startedOn ?? '';
    var completedOn = existing?.completedOn ?? '';
    var shared = existing?.shared ?? false;
    String? error;
    var pending = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          height: MediaQuery.of(ctx).size.height * 0.88,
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  existing != null
                      ? 'Edit project'
                      : template != null
                          ? template.title
                          : 'New portfolio project',
                  style: sakuraDisplayStyle(fontSize: 21),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: titleCtrl,
                  maxLength: 160,
                  decoration: const InputDecoration(labelText: 'Title'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: const ['Planned', 'In progress', 'Completed']
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => status = v);
                  },
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: skillsCtrl,
                        decoration: const InputDecoration(labelText: 'Skills'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: langCtrl,
                        decoration: const InputDecoration(labelText: 'Languages'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: libsCtrl,
                        decoration: const InputDecoration(labelText: 'Libraries'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: datasetCtrl,
                        decoration: const InputDecoration(labelText: 'Dataset'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: repoCtrl,
                  decoration: const InputDecoration(
                    labelText: 'GitHub repository',
                    hintText: 'https://github.com/…',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: startedOn.isNotEmpty
                                ? DateTime.parse(startedOn)
                                : DateTime.now(),
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setModalState(() => startedOn =
                                picked.toIso8601String().substring(0, 10));
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Started'),
                          child: Text(startedOn.isEmpty ? 'Select' : dateLabel(startedOn)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: ctx,
                            initialDate: completedOn.isNotEmpty
                                ? DateTime.parse(completedOn)
                                : DateTime.now(),
                            firstDate: DateTime(2024),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setModalState(() => completedOn =
                                picked.toIso8601String().substring(0, 10));
                          }
                        },
                        child: InputDecorator(
                          decoration: const InputDecoration(labelText: 'Completed'),
                          child: Text(
                              completedOn.isEmpty ? 'Select' : dateLabel(completedOn)),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: metricsCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Evaluation metrics'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: screensCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Screenshot links'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: docsCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Documentation'),
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: shared,
                  onChanged: (v) => setModalState(() => shared = v ?? false),
                  title: const Text(
                    'Share the title as a milestone once completed',
                    style: TextStyle(fontSize: 13),
                  ),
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
                            await ctrl.saveProject(
                              existingId: existing?.id,
                              templateId: template?.id ?? existing?.templateId,
                              project: ProjectRecord(
                                id: existing?.id ?? '',
                                templateId: template?.id ?? existing?.templateId,
                                title: titleCtrl.text,
                                description: descCtrl.text,
                                skills: skillsCtrl.text,
                                languages: langCtrl.text,
                                libraries: libsCtrl.text,
                                dataset: datasetCtrl.text,
                                repository: repoCtrl.text,
                                status: status,
                                startedOn: startedOn.isEmpty ? null : startedOn,
                                completedOn:
                                    completedOn.isEmpty ? null : completedOn,
                                metrics: metricsCtrl.text,
                                screenshots: screensCtrl.text,
                                documentation: docsCtrl.text,
                                shared: shared,
                              ),
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                          } catch (e) {
                            setModalState(() =>
                                error = e.toString().replaceFirst('Exception: ', ''));
                          } finally {
                            if (ctx.mounted) setModalState(() => pending = false);
                          }
                        },
                  child: const Text('Save project'),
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
    final ctrl = widget.controller;
    final catalog = ctrl.catalog!;
    final snap = ctrl.snapshot;
    final usedTemplates = snap.projects.map((p) => p.templateId).toSet();
    final suggested =
        catalog.projects.where((p) => !usedTemplates.contains(p.id)).toList();
    final mine = snap.projects
        .where((p) => _statusFilter == 'all' || p.status == _statusFilter)
        .toList();
    final savedCareer = snap.goals
        .where((g) => g.weekOf == '2000-01-03')
        .map((g) => g.item)
        .toSet();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Project Portfolio', style: sakuraDisplayStyle(fontSize: 26)),
                  const Text(
                    'Turn your learning into reproducible projects and a stronger GitHub portfolio.',
                    style: TextStyle(color: SakuraColors.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.icon(
              onPressed: () => _openProjectForm(),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('New'),
            ),
          ],
        ),
        if (snap.projects.isNotEmpty) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('My projects', style: sakuraDisplayStyle(fontSize: 20)),
                    Text(
                      '${snap.projects.where((p) => p.status == 'Completed').length} completed',
                      style: const TextStyle(fontSize: 12.5, color: SakuraColors.muted),
                    ),
                  ],
                ),
              ),
              DropdownButton<String>(
                value: _statusFilter,
                items: const ['all', 'Planned', 'In progress', 'Completed']
                    .map(
                      (s) => DropdownMenuItem(
                        value: s,
                        child: Text(s == 'all' ? 'All statuses' : s),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _statusFilter = v);
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (mine.isEmpty)
            const GlassCard(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('No projects with this status.'),
                ),
              ),
            )
          else
            ...mine.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PhasePill(
                        text: p.status,
                        tone: p.status == 'Completed'
                            ? 'sage'
                            : p.status == 'In progress'
                                ? 'rose'
                                : 'lavender',
                      ),
                      const SizedBox(height: 8),
                      Text(p.title, style: sakuraDisplayStyle(fontSize: 18)),
                      if (p.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(p.description,
                            style: const TextStyle(
                                fontSize: 13, color: SakuraColors.muted)),
                      ],
                      if (p.repository.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        TextButton.icon(
                          onPressed: () {
                            final uri = Uri.tryParse(p.repository);
                            if (uri != null) {
                              launchUrl(uri, mode: LaunchMode.externalApplication);
                            }
                          },
                          icon: const Icon(Icons.open_in_new_rounded, size: 15),
                          label: const Text('Open repository'),
                        ),
                      ],
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: const Text(
                          'Project details',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                        children: [
                          ...[
                            ('Skills', p.skills),
                            ('Languages', p.languages),
                            ('Libraries', p.libraries),
                            ('Dataset', p.dataset),
                            (
                              'Started',
                              p.startedOn != null ? dateLabel(p.startedOn!) : ''
                            ),
                            (
                              'Completed',
                              p.completedOn != null
                                  ? dateLabel(p.completedOn!)
                                  : ''
                            ),
                            ('Evaluation metrics', p.metrics),
                            ('Documentation', p.documentation),
                            ('Screenshot links', p.screenshots),
                          ]
                              .where((e) => e.$2.isNotEmpty)
                              .map(
                                (e) => ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  title: Text(e.$1,
                                      style: const TextStyle(
                                          fontSize: 12,
                                          color: SakuraColors.secondary)),
                                  subtitle: Text(e.$2,
                                      style: const TextStyle(fontSize: 13)),
                                ),
                              ),
                        ],
                      ),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _openProjectForm(existing: p),
                            icon: const Icon(Icons.edit_outlined, size: 16),
                            label: const Text('Edit project'),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: () => ctrl.deleteProject(p.id),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
        if (suggested.isNotEmpty) ...[
          const SizedBox(height: 16),
          Text('Project ideas', style: sakuraDisplayStyle(fontSize: 20)),
          const Text(
            'Start with a brief and make it your own.',
            style: TextStyle(fontSize: 12.5, color: SakuraColors.muted),
          ),
          const SizedBox(height: 10),
          ...suggested.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                variant: GlassVariant.lavender,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const ToneIconBox(
                      icon: Icons.folder_open_rounded,
                      tone: 'lavender',
                    ),
                    const SizedBox(height: 8),
                    Text(t.title, style: sakuraDisplayStyle(fontSize: 18)),
                    const SizedBox(height: 4),
                    Text(t.description,
                        style: const TextStyle(
                            fontSize: 13, color: SakuraColors.muted)),
                    const SizedBox(height: 6),
                    Text(
                      t.libraries,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: SakuraColors.lavenderDeep,
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => _openProjectForm(template: t),
                      child: const Text('Start project'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 16),
        GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Internship readiness',
                            style: sakuraDisplayStyle(fontSize: 20)),
                        Text(
                          '${savedCareer.length} of ${careerTasks.length} steps complete',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: SakuraColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const ToneIconBox(icon: Icons.work_outline_rounded, tone: 'sage'),
                ],
              ),
              const SizedBox(height: 8),
              ...List.generate(careerTasks.length, (i) {
                final itemId = 'career-$i';
                final done = savedCareer.contains(itemId);
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  activeColor: SakuraColors.sage,
                  value: done,
                  title: Text(
                    careerTasks[i],
                    style: TextStyle(
                      fontSize: 13.5,
                      decoration: done ? TextDecoration.lineThrough : null,
                      color: done ? SakuraColors.muted : SakuraColors.plum,
                    ),
                  ),
                  onChanged: (v) => ctrl.toggleWeeklyGoal(
                    weekOf: '2000-01-03',
                    item: itemId,
                    complete: v ?? false,
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}
