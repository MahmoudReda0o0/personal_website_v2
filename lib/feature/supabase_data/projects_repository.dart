import 'dart:developer';
import 'dart:typed_data';

import 'package:mivo/core/model/project.dart';
import 'package:mivo/feature/supabase_data/s_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Projects in Supabase. The website only calls [visible]; the rest is for
/// the admin app and works only for the admin account (RLS).
class ProjectsRepository {
  const ProjectsRepository();

  SupabaseClient get _client => Supabase.instance.client;
  SupabaseQueryBuilder get _table =>
      _client.from(SupabaseConfig.tableProjects);
  StorageFileApi get _files =>
      _client.storage.from(SupabaseConfig.bucketProjectImages);

  /// What visitors see, in the admin's order.
  Future<List<Project>> visible() async {
    final rows = await _table
        .select()
        .eq('is_visible', true)
        .order('sort_order', ascending: true)
        .order('id', ascending: true);
    return rows.map(Project.fromJson).toList();
  }

  /// Hidden ones too.
  Future<List<Project>> all() async {
    final rows = await _table
        .select()
        .order('sort_order', ascending: true)
        .order('id', ascending: true);
    return rows.map(Project.fromJson).toList();
  }

  /// Adds a new project, or updates one that has an id. Throws
  /// [PostgrestException] with code 23505 if the slug is taken.
  Future<Project> save(Project project) async {
    final id = project.id;
    // `single` turns "no row changed" (not signed in as the admin) into an
    // error instead of a silent success.
    final row = id == null
        ? await _table.insert(project.toJson()).select().single()
        : await _table.update(project.toJson()).eq('id', id).select().single();
    return Project.fromJson(row);
  }

  Future<void> delete(Project project) async {
    await _table.delete().eq('id', project.id!).select('id').single();
    await deleteImages(project.allImages);
  }

  /// Saves the order of [projects] as they are in the list, and returns
  /// them with their new numbers.
  Future<List<Project>> saveOrder(List<Project> projects) async {
    final ordered = [
      for (final (i, p) in projects.indexed) p.copyWith(sortOrder: i),
    ];
    await Future.wait([
      for (final (i, p) in ordered.indexed)
        if (projects[i].sortOrder != i)
          _table
              .update({'sort_order': i})
              .eq('id', p.id!)
              .select('id')
              .single(),
    ]);
    return ordered;
  }

  /// Uploads a picture and returns its public link.
  Future<String> uploadImage(Uint8List bytes) async {
    final type = imageType(bytes);
    if (type == null) throw const FormatException('Use a PNG, JPG or WebP.');
    final path = '${DateTime.now().microsecondsSinceEpoch}.$type';
    await _files.uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(
        contentType: type == 'jpg' ? 'image/jpeg' : 'image/$type',
        // The name is never reused, so browsers can keep it for a year.
        cacheControl: '31536000',
      ),
    );
    return _files.getPublicUrl(path);
  }

  /// Removes uploaded files. Links to pictures elsewhere are left alone, and
  /// a failure is only logged: a leftover file does no harm.
  Future<void> deleteImages(Iterable<String> urls) async {
    final paths = [
      for (final url in urls)
        if (pathOf(url) case final path?) path,
    ];
    if (paths.isEmpty) return;
    try {
      await _files.remove(paths);
    } catch (e) {
      log('delete_project_images_error: $e');
    }
  }

  /// The file's path in the bucket, or null if [url] isn't one of ours.
  static String? pathOf(String url) {
    const marker = '/object/public/${SupabaseConfig.bucketProjectImages}/';
    final at = url.indexOf(marker);
    if (!url.startsWith(SupabaseConfig.supabaseUrl) || at < 0) return null;
    return Uri.decodeComponent(
      url.substring(at + marker.length).split('?').first,
    );
  }

  /// `png`, `jpg` or `webp` from the file's first bytes; null for anything
  /// else, whatever its name says.
  static String? imageType(Uint8List b) {
    bool starts(List<int> sig, [int at = 0]) =>
        b.length >= at + sig.length &&
        sig.indexed.every((e) => b[at + e.$1] == e.$2);
    if (starts([0x89, 0x50, 0x4E, 0x47])) return 'png';
    if (starts([0xFF, 0xD8, 0xFF])) return 'jpg';
    if (starts([0x52, 0x49, 0x46, 0x46]) &&
        starts([0x57, 0x45, 0x42, 0x50], 8)) {
      return 'webp';
    }
    return null;
  }
}
