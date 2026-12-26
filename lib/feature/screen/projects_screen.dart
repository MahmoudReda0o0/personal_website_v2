import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:mivo/core/model/project.dart';
import 'package:mivo/feature/screen/project_form_screen.dart';
import 'package:mivo/feature/supabase_data/projects_repository.dart';

/// Admin (mobile): the projects on the website. Add, edit, hide, and drag
/// to change their order. Every change is live on the next visit.
class ProjectsScreen extends StatefulWidget {
  const ProjectsScreen({
    super.key,
    this.repository = const ProjectsRepository(),
  });

  final ProjectsRepository repository;

  @override
  State<ProjectsScreen> createState() => _ProjectsScreenState();
}

class _ProjectsScreenState extends State<ProjectsScreen> {
  List<Project>? _projects;
  bool _failed = false;

  /// One change at a time, so a slow save can't undo a newer one.
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() => _failed = false);
    try {
      final projects = await widget.repository.all();
      if (mounted) setState(() => _projects = projects);
    } catch (e) {
      log('load_admin_projects_error: $e');
      if (!mounted) return;
      setState(() => _failed = _projects == null);
      if (!_failed) _toast('Could not refresh. Check your connection.');
    }
  }

  /// Shows [changed] at once, then saves; on failure the old list returns.
  Future<void> _change(
    List<Project> changed,
    Future<List<Project>> Function() save,
  ) async {
    final before = _projects!;
    setState(() {
      _projects = changed;
      _saving = true;
    });
    try {
      final saved = await save();
      if (mounted) setState(() => _projects = saved);
    } catch (e) {
      log('save_projects_error: $e');
      if (!mounted) return;
      setState(() => _projects = before);
      _toast('Not saved. Check your connection and try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _setVisible(Project project, bool visible) {
    final edited = project.copyWith(isVisible: visible);
    final list = [for (final p in _projects!) p.id == project.id ? edited : p];
    _change(list, () async {
      await widget.repository.save(edited);
      return list;
    });
  }

  void _reorder(int from, int to) {
    final list = [..._projects!];
    list.insert(to > from ? to - 1 : to, list.removeAt(from));
    _change(list, () => widget.repository.saveOrder(list));
  }

  Future<void> _open([Project? project]) async {
    final projects = _projects!;
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ProjectFormScreen(
          repository: widget.repository,
          project: project,
          // New ones go last.
          nextOrder: projects.isEmpty ? 0 : projects.last.sortOrder + 1,
        ),
      ),
    );
    if (changed ?? false) await _load();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final projects = _projects;
    return Scaffold(
      appBar: AppBar(title: const Text('Projects')),
      floatingActionButton: projects == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _saving ? null : _open,
              icon: const Icon(Icons.add),
              label: const Text('Add project'),
            ),
      body: SafeArea(
        child: switch (projects) {
          null when _failed => _Message(
            text: 'Could not load the projects.',
            action: 'Try again',
            onAction: _load,
          ),
          null => const Center(child: CircularProgressIndicator()),
          [] => const _Message(
            text: 'No projects yet, so the section is hidden on the website.',
          ),
          final projects? => ReorderableListView.builder(
            // Room for the button under the last row.
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 96),
            buildDefaultDragHandles: false,
            header: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Text(
                'Drag to change the order. Turn one off to hide it.',
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            itemCount: projects.length,
            onReorder: _reorder,
            itemBuilder: (context, index) => _ProjectTile(
              key: ValueKey(projects[index].id),
              project: projects[index],
              index: index,
              onOpen: _saving ? null : () => _open(projects[index]),
              onVisible: _saving
                  ? null
                  : (value) => _setVisible(projects[index], value),
            ),
          ),
        },
      ),
    );
  }
}

class _ProjectTile extends StatelessWidget {
  const _ProjectTile({
    super.key,
    required this.project,
    required this.index,
    required this.onOpen,
    required this.onVisible,
  });

  final Project project;
  final int index;
  final VoidCallback? onOpen;
  final ValueChanged<bool>? onVisible;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 4, right: 12),
        leading: ReorderableDragStartListener(
          index: index,
          enabled: onOpen != null,
          child: const SizedBox.square(
            dimension: 48,
            child: Icon(Icons.drag_handle, semanticLabel: 'Drag to move'),
          ),
        ),
        title: Text(
          project.nameEn,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: project.stack.isEmpty ? null : Text(project.stackLine),
        trailing: Semantics(
          label: 'Show ${project.nameEn} on the website',
          child: Switch(value: project.isVisible, onChanged: onVisible),
        ),
        onTap: onOpen,
      ),
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.text, this.action, this.onAction});

  final String text;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            if (action case final action?)
              OutlinedButton(onPressed: onAction, child: Text(action)),
          ],
        ),
      ),
    );
  }
}
