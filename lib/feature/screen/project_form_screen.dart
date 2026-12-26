import 'dart:async';
import 'dart:developer';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mivo/core/app/app_colors.dart';
import 'package:mivo/core/model/project.dart';
import 'package:mivo/feature/supabase_data/projects_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Opens the photo picker and returns the chosen pictures.
typedef PickImages = Future<List<Uint8List>> Function({required bool several});

Future<List<Uint8List>> _pickFromGallery({required bool several}) async {
  // Big enough for a phone screenshot on a sharp display, and far below
  // the bucket's 5 MB limit.
  const width = 1400.0;
  const quality = 85;
  final picker = ImagePicker();
  final files = several
      ? await picker.pickMultiImage(maxWidth: width, imageQuality: quality)
      : [
          ?await picker.pickImage(
            source: ImageSource.gallery,
            maxWidth: 512,
            imageQuality: quality,
          ),
        ];
  return Future.wait(files.map((file) => file.readAsBytes()));
}

/// Admin (mobile): add a project, or edit or delete [project]. Pops with
/// true when something was saved.
class ProjectFormScreen extends StatefulWidget {
  const ProjectFormScreen({
    super.key,
    required this.repository,
    required this.nextOrder,
    this.project,
    this.pickImages = _pickFromGallery,
  });

  final ProjectsRepository repository;
  final Project? project;

  /// `sort_order` of a new project.
  final int nextOrder;
  final PickImages pickImages;

  @override
  State<ProjectFormScreen> createState() => _ProjectFormScreenState();
}

class _ProjectFormScreenState extends State<ProjectFormScreen> {
  final _form = GlobalKey<FormState>();
  late final Project? _old = widget.project;

  TextEditingController _text(String? value) =>
      TextEditingController(text: value)..addListener(_changed);

  late final _nameEn = _text(_old?.nameEn);
  late final _nameAr = _text(_old?.nameAr);
  late final _aboutEn = _text(_old?.aboutEn);
  late final _aboutAr = _text(_old?.aboutAr);
  late final _stack = _text(_old?.stack.join(', '));
  late final _roleEn = _text(_old?.roleEn);
  late final _roleAr = _text(_old?.roleAr);
  late final _storyEn = _text(_old?.storyEn);
  late final _storyAr = _text(_old?.storyAr);
  late final _github = _text(_old?.githubUrl);
  late final _appStore = _text(_old?.appStoreUrl);
  late final _playStore = _text(_old?.playStoreUrl);
  late final _website = _text(_old?.websiteUrl);
  late final _controllers = [
    _nameEn, _nameAr, _aboutEn, _aboutAr, _stack, _roleEn, _roleAr, //
    _storyEn, _storyAr, _github, _appStore, _playStore, _website,
  ];

  late String? _icon = _old?.iconUrl;
  late List<String> _images = [...?_old?.images];
  late bool _inProgress = _old?.inProgress ?? false;
  late bool _visible = _old?.isVisible ?? true;

  /// Uploaded while this form is open; removed again if it isn't saved.
  final Set<String> _uploaded = {};

  bool _dirty = false;
  bool _busy = false;
  bool _done = false;
  String? _error;

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    if (!_done && _uploaded.isNotEmpty) {
      unawaited(widget.repository.deleteImages(_uploaded));
    }
    super.dispose();
  }

  void _changed() {
    if (!_dirty) setState(() => _dirty = true);
  }

  static String? _linkError(String? value) =>
      value == null || value.trim().isEmpty || cleanLink(value) != null
      ? null
      : 'This is not a link.';

  /// `github.com/x` → `https://github.com/x`; null if it isn't a link.
  static String? cleanLink(String value) {
    var text = value.trim();
    if (text.isEmpty || text.contains(RegExp(r'\s'))) return null;
    if (!text.contains('://')) text = 'https://$text';
    final uri = Uri.tryParse(text);
    final ok =
        uri != null &&
        (uri.isScheme('https') || uri.isScheme('http')) &&
        uri.host.contains('.');
    return ok ? text : null;
  }

  Project _read() {
    final name = _nameEn.text.trim();
    var slug = _old?.slug ?? Project.slugOf(name);
    if (slug.isEmpty) slug = 'project-${DateTime.now().millisecondsSinceEpoch}';
    return Project(
      id: _old?.id,
      // Stays the same after a rename, so links already sent keep working.
      slug: slug,
      nameEn: name,
      nameAr: _nameAr.text.trim(),
      aboutEn: _aboutEn.text.trim(),
      aboutAr: _aboutAr.text.trim(),
      storyEn: _storyEn.text.trim(),
      storyAr: _storyAr.text.trim(),
      roleEn: _roleEn.text.trim(),
      roleAr: _roleAr.text.trim(),
      stack: [
        for (final item in _stack.text.split(RegExp('[,،]')))
          if (item.trim().isNotEmpty) item.trim(),
      ],
      iconUrl: _icon,
      images: _images,
      githubUrl: cleanLink(_github.text),
      appStoreUrl: cleanLink(_appStore.text),
      playStoreUrl: cleanLink(_playStore.text),
      websiteUrl: cleanLink(_website.text),
      inProgress: _inProgress,
      isVisible: _visible,
      sortOrder: _old?.sortOrder ?? widget.nextOrder,
    );
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) {
      setState(() => _error = 'Check the fields marked in red.');
      return;
    }
    final project = _read();
    await _run(
      () async {
        await widget.repository.save(project);
        final kept = project.allImages.toSet();
        await widget.repository.deleteImages({
          ...?_old?.allImages,
          ..._uploaded,
        }.difference(kept));
      },
      onError: (e) => e is PostgrestException && e.code == '23505'
          ? 'There is already a project called "${project.nameEn}".'
          : 'Not saved. Check your connection and try again.',
    );
  }

  Future<void> _delete() async {
    final project = _old!;
    final sure = await _confirm(
      title: 'Delete ${project.nameEn}?',
      text: 'It leaves the website and its pictures are removed. This '
          "can't be undone. To keep it for later, turn off \"Show on the "
          'website" instead.',
      action: 'Delete',
    );
    if (!sure) return;
    await _run(
      () => widget.repository.delete(project),
      onError: (_) => 'Not deleted. Check your connection and try again.',
    );
  }

  /// Runs a save or a delete, then closes the form.
  Future<void> _run(
    Future<void> Function() work, {
    required String Function(Object error) onError,
  }) async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work();
      _done = true;
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      log('project_form_error: $e');
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = onError(e);
      });
    }
  }

  Future<void> _addImages({required bool icon}) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final files = await widget.pickImages(several: !icon);
      for (final bytes in files) {
        final url = await widget.repository.uploadImage(bytes);
        _uploaded.add(url);
        if (!mounted) {
          unawaited(widget.repository.deleteImages([url]));
          return;
        }
        setState(() {
          _dirty = true;
          if (icon) {
            _icon = url;
          } else {
            _images = [..._images, url];
          }
        });
      }
    } catch (e) {
      log('upload_project_image_error: $e');
      if (mounted) {
        setState(
          () => _error = e is FormatException
              ? e.message
              : 'The picture was not uploaded. Try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<bool> _confirm({
    required String title,
    required String text,
    required String action,
  }) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                action,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ],
        ),
      ) ??
      false;

  Future<void> _leave() async {
    if (_busy) return;
    final sure = await _confirm(
      title: 'Leave without saving?',
      text: 'What you changed here will be lost.',
      action: 'Leave',
    );
    if (sure && mounted) Navigator.pop(context, false);
  }

  Widget _field(
    TextEditingController controller,
    String label, {
    String? hint,
    int lines = 1,
    bool arabic = false,
    bool link = false,
    String? Function(String?)? validator,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      enabled: !_busy,
      minLines: lines,
      maxLines: lines == 1 ? 1 : lines + 3,
      textDirection: arabic ? TextDirection.rtl : TextDirection.ltr,
      keyboardType: link
          ? TextInputType.url
          : lines == 1
          ? TextInputType.text
          : TextInputType.multiline,
      textCapitalization: link
          ? TextCapitalization.none
          : TextCapitalization.sentences,
      autocorrect: !link,
      validator: link ? _linkError : validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        alignLabelWithHint: lines > 1,
      ),
    ),
  );

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 12),
    child: Semantics(
      header: true,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurface,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return PopScope<bool>(
      canPop: _done || (!_dirty && !_busy),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_old == null ? 'Add project' : 'Edit project'),
          actions: [
            if (_old != null)
              IconButton(
                tooltip: 'Delete project',
                icon: const Icon(Icons.delete_outline),
                onPressed: _busy ? null : _delete,
              ),
          ],
          bottom: _busy
              ? const PreferredSize(
                  preferredSize: Size.fromHeight(3),
                  child: LinearProgressIndicator(minHeight: 3),
                )
              : null,
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_error case final error?)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        error,
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ),
                  ),
                FilledButton(
                  onPressed: _busy ? null : _save,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Save'),
                ),
              ],
            ),
          ),
        ),
        body: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              _field(
                _nameEn,
                'Name',
                hint: 'Blue HR',
                validator: (value) => (value ?? '').trim().isEmpty
                    ? 'Write the name first.'
                    : null,
              ),
              _field(_nameAr, 'Name in Arabic (optional)', arabic: true),
              _field(
                _aboutEn,
                'What it does, in one sentence',
                lines: 2,
                validator: (value) =>
                    (value ?? '').trim().isEmpty && _aboutAr.text.trim().isEmpty
                    ? 'Write one sentence about it.'
                    : null,
              ),
              _field(
                _aboutAr,
                'What it does, in Arabic (optional)',
                lines: 2,
                arabic: true,
              ),
              _field(
                _stack,
                'Built with, separated by commas',
                hint: 'Flutter, Bloc, Supabase',
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Show on the website'),
                value: _visible,
                onChanged: _busy
                    ? null
                    : (value) => setState(() {
                        _visible = value;
                        _dirty = true;
                      }),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Still in progress'),
                value: _inProgress,
                onChanged: _busy
                    ? null
                    : (value) => setState(() {
                        _inProgress = value;
                        _dirty = true;
                      }),
              ),
              _title('Links'),
              _field(_github, 'GitHub', link: true),
              _field(_appStore, 'App Store', link: true),
              _field(_playStore, 'Google Play', link: true),
              _field(_website, 'Website', link: true),
              _title('Pictures'),
              _Pictures(
                label: 'App icon',
                urls: [?_icon],
                size: const Size.square(72),
                addLabel: _icon == null ? 'Add icon' : 'Change icon',
                onAdd: _busy ? null : () => _addImages(icon: true),
                onRemove: _busy
                    ? null
                    : (_) => setState(() {
                        _icon = null;
                        _dirty = true;
                      }),
              ),
              const SizedBox(height: 16),
              _Pictures(
                label: 'Screenshot',
                urls: _images,
                size: const Size(90, 180),
                addLabel: 'Add screenshots',
                onAdd: _busy ? null : () => _addImages(icon: false),
                onRemove: _busy
                    ? null
                    : (index) => setState(() {
                        _images = [..._images]..removeAt(index);
                        _dirty = true;
                      }),
              ),
              _title('Details (optional)'),
              _field(_roleEn, 'Your part in it', lines: 2),
              _field(_roleAr, 'Your part, in Arabic', lines: 2, arabic: true),
              _field(_storyEn, 'The hard part, and how you solved it', lines: 4),
              _field(
                _storyAr,
                'The hard part, in Arabic',
                lines: 4,
                arabic: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Thumbnails with a remove button each, and a button to add more.
class _Pictures extends StatelessWidget {
  const _Pictures({
    required this.label,
    required this.urls,
    required this.size,
    required this.addLabel,
    required this.onAdd,
    required this.onRemove,
  });

  final String label;
  final List<String> urls;
  final Size size;
  final String addLabel;
  final VoidCallback? onAdd;
  final ValueChanged<int>? onRemove;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        if (urls.isNotEmpty)
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final (index, url) in urls.indexed)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.network(
                        url,
                        width: size.width,
                        height: size.height,
                        fit: BoxFit.cover,
                        semanticLabel: '$label ${index + 1}',
                        errorBuilder: (_, _, _) => ColoredBox(
                          color: scheme.surfaceContainerHighest,
                          child: SizedBox.fromSize(
                            size: size,
                            child: const Icon(Icons.broken_image_outlined),
                          ),
                        ),
                      ),
                    ),
                    PositionedDirectional(
                      top: 0,
                      end: 0,
                      child: IconButton.filled(
                        tooltip: 'Remove $label ${index + 1}',
                        style: IconButton.styleFrom(
                          backgroundColor: Colors.black87,
                          foregroundColor: Colors.white,
                        ),
                        iconSize: 18,
                        icon: const Icon(Icons.close),
                        onPressed: onRemove == null
                            ? null
                            : () => onRemove!(index),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        OutlinedButton.icon(
          onPressed: onAdd,
          // The theme's purple is too dark to read in dark mode.
          style: OutlinedButton.styleFrom(foregroundColor: scheme.onSurface),
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(addLabel),
        ),
      ],
    );
  }
}
