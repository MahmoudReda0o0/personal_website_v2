import 'package:flutter/foundation.dart';

/// One project on the website: a row of the `projects` table.
@immutable
class Project {
  const Project({
    this.id,
    required this.slug,
    required this.nameEn,
    this.nameAr = '',
    this.aboutEn = '',
    this.aboutAr = '',
    this.storyEn = '',
    this.storyAr = '',
    this.roleEn = '',
    this.roleAr = '',
    this.stack = const [],
    this.iconUrl,
    this.images = const [],
    this.githubUrl,
    this.appStoreUrl,
    this.playStoreUrl,
    this.websiteUrl,
    this.inProgress = false,
    this.isVisible = true,
    this.sortOrder = 0,
  });

  /// Null until it's saved.
  final int? id;

  /// Name in links, e.g. `blue-hr`. Unique.
  final String slug;
  final String nameEn, nameAr;
  final String aboutEn, aboutAr;

  /// The hard part: the one problem worth reading about.
  final String storyEn, storyAr;

  /// His part in it, for work done in a team.
  final String roleEn, roleAr;
  final List<String> stack;
  final String? iconUrl;
  final List<String> images;
  final String? githubUrl, appStoreUrl, playStoreUrl, websiteUrl;
  final bool inProgress;

  /// Hidden projects are seen only in the admin app.
  final bool isVisible;
  final int sortOrder;

  // Empty Arabic text shows the English one, and the other way round.
  String name({required bool arabic}) => _pick(arabic, nameEn, nameAr);
  String about({required bool arabic}) => _pick(arabic, aboutEn, aboutAr);
  String story({required bool arabic}) => _pick(arabic, storyEn, storyAr);
  String role({required bool arabic}) => _pick(arabic, roleEn, roleAr);

  static String _pick(bool arabic, String en, String ar) {
    final (first, second) = arabic ? (ar, en) : (en, ar);
    return first.isNotEmpty ? first : second;
  }

  /// "Flutter · Bloc · Supabase"
  String get stackLine => stack.join(' · ');

  /// Every picture file this project uses.
  List<String> get allImages => [?iconUrl, ...images];

  /// `Blue HR` → `blue-hr`. Empty for a name with no Latin letters or digits.
  static String slugOf(String name) => name
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');

  /// A missing or null column gives an empty value, never an error, so an
  /// older app keeps working when the table gains or loses a column.
  factory Project.fromJson(Map<String, dynamic> json) {
    String text(String key) => (json[key] as String? ?? '').trim();
    String? link(String key) {
      final value = text(key);
      return value.isEmpty ? null : value;
    }

    List<String> list(String key) => [
      for (final item in json[key] as List? ?? const [])
        if ('$item'.trim().isNotEmpty) '$item'.trim(),
    ];

    return Project(
      id: json['id'] as int?,
      slug: text('slug'),
      nameEn: text('name_en'),
      nameAr: text('name_ar'),
      aboutEn: text('about_en'),
      aboutAr: text('about_ar'),
      storyEn: text('story_en'),
      storyAr: text('story_ar'),
      roleEn: text('role_en'),
      roleAr: text('role_ar'),
      stack: list('stack'),
      iconUrl: link('icon_url'),
      images: list('images'),
      githubUrl: link('github_url'),
      appStoreUrl: link('app_store_url'),
      playStoreUrl: link('play_store_url'),
      websiteUrl: link('website_url'),
      inProgress: json['in_progress'] as bool? ?? false,
      isVisible: json['is_visible'] as bool? ?? true,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  /// The columns the admin app writes. `id` stays out: the database sets it.
  Map<String, dynamic> toJson() => {
    'slug': slug,
    'name_en': nameEn,
    'name_ar': nameAr,
    'about_en': aboutEn,
    'about_ar': aboutAr,
    'story_en': storyEn,
    'story_ar': storyAr,
    'role_en': roleEn,
    'role_ar': roleAr,
    'stack': stack,
    'icon_url': iconUrl,
    'images': images,
    'github_url': githubUrl,
    'app_store_url': appStoreUrl,
    'play_store_url': playStoreUrl,
    'website_url': websiteUrl,
    'in_progress': inProgress,
    'is_visible': isVisible,
    'sort_order': sortOrder,
  };

  Project copyWith({bool? isVisible, int? sortOrder}) => Project(
    id: id,
    slug: slug,
    nameEn: nameEn,
    nameAr: nameAr,
    aboutEn: aboutEn,
    aboutAr: aboutAr,
    storyEn: storyEn,
    storyAr: storyAr,
    roleEn: roleEn,
    roleAr: roleAr,
    stack: stack,
    iconUrl: iconUrl,
    images: images,
    githubUrl: githubUrl,
    appStoreUrl: appStoreUrl,
    playStoreUrl: playStoreUrl,
    websiteUrl: websiteUrl,
    inProgress: inProgress,
    isVisible: isVisible ?? this.isVisible,
    sortOrder: sortOrder ?? this.sortOrder,
  );
}
