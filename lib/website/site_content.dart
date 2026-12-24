import 'package:flutter/foundation.dart';

/// What the website says about Mahmoud that isn't loaded from Supabase.
/// Edit this file to change the projects or add the photo and CV.
class SiteContent {
  SiteContent._();

  static const String nameAr = 'محمود رضا';

  /// Points at `main` by name, so it opens the source and the README
  /// whatever the repo's default branch is.
  static const String repoUrl =
      'https://github.com/MahmoudReda0o0/personal_website_v2/tree/main';

  /// Link to the CV as a PDF. The "Download CV" button shows once it's set.
  static const String cvUrl = '';

  /// Asset path of Mahmoud's photo, e.g. 'assets/images/mahmoud.jpg'.
  /// The round photo beside his name shows once it's set.
  static const String photoAsset = '';

  static const List<Project> projects = [
    Project(
      nameEn: 'Blue HR',
      nameAr: 'Blue HR',
      aboutEn: "Tracks workers' daily check-in and check-out.",
      aboutAr: 'يتابع حضور وانصراف العمال يوميًا.',
      stack: 'Flutter · GetX',
    ),
    Project(
      nameEn: 'Wird',
      nameAr: 'ورد',
      aboutEn: 'Arabic azkar and prayer-times app.',
      aboutAr: 'تطبيق أذكار ومواقيت صلاة بالعربي.',
      stack: 'Flutter · Supabase',
    ),
    Project(
      nameEn: 'Mivo',
      nameAr: 'ميفو',
      aboutEn: 'This site: an AI CV you can question.',
      aboutAr: 'هذا الموقع: سيرة ذاتية تسألها.',
      stack: 'Flutter Web · Supabase',
    ),
  ];
}

@immutable
class Project {
  const Project({
    required this.nameEn,
    required this.nameAr,
    required this.aboutEn,
    required this.aboutAr,
    required this.stack,
  });

  final String nameEn, nameAr;
  final String aboutEn, aboutAr;

  /// Shown in mono, the same on both pages.
  final String stack;

  String name({required bool arabic}) => arabic ? nameAr : nameEn;
  String about({required bool arabic}) => arabic ? aboutAr : aboutEn;
}
