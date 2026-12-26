import 'dart:async';
import 'dart:typed_data';

import 'package:mivo/core/model/project.dart';
import 'package:mivo/feature/supabase_data/projects_repository.dart';

/// The `projects` table in memory. With no list it fails every call, like a
/// paused Supabase project.
class FakeProjects implements ProjectsRepository {
  FakeProjects([List<Project>? projects, bool down = false])
    : rows = [...?projects],
      down = down || projects == null;

  List<Project> rows;
  bool down;

  /// When set, answers wait for it.
  Completer<void>? wait;

  /// Thrown by the next save instead of saving.
  Object? saveError;

  int uploads = 0;
  final List<String> removedImages = [];

  Future<void> _answer() async {
    await wait?.future;
    if (down) throw StateError('Supabase is down');
  }

  @override
  Future<List<Project>> visible() async {
    await _answer();
    return [...rows.where((p) => p.isVisible)];
  }

  @override
  Future<List<Project>> all() async {
    await _answer();
    return [...rows];
  }

  @override
  Future<Project> save(Project project) async {
    await _answer();
    if (saveError case final error?) {
      saveError = null;
      throw error;
    }
    final saved = Project.fromJson({
      ...project.toJson(),
      'id': project.id ?? rows.length + 100,
    });
    rows = project.id == null
        ? [...rows, saved]
        : [for (final p in rows) p.id == saved.id ? saved : p];
    return saved;
  }

  @override
  Future<void> delete(Project project) async {
    await _answer();
    rows = [...rows.where((p) => p.id != project.id)];
  }

  @override
  Future<List<Project>> saveOrder(List<Project> projects) async {
    await _answer();
    return rows = [
      for (final (i, p) in projects.indexed) p.copyWith(sortOrder: i),
    ];
  }

  @override
  Future<String> uploadImage(Uint8List bytes) async {
    await _answer();
    return 'https://files.test/${++uploads}.png';
  }

  @override
  Future<void> deleteImages(Iterable<String> urls) async =>
      removedImages.addAll(urls);
}
