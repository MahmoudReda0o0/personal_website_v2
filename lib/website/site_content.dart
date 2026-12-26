import 'package:mivo/core/model/project.dart';

/// What the website says about Mahmoud that isn't loaded from Supabase.
/// Edit this file to add the photo and CV. Projects are edited in the admin
/// app, not here.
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

  /// Shown only when Supabase can't be reached and this browser has no saved
  /// copy from an earlier visit. The real list is the `projects` table,
  /// edited from the admin app; it doesn't need to match this one.
  static const List<Project> fallbackProjects = [
    Project(
      slug: 'blue-hr',
      nameEn: 'Blue HR',
      aboutEn: "Tracks workers' daily check-in and check-out.",
      aboutAr: 'يتابع حضور وانصراف العمال يوميًا.',
      stack: ['Flutter', 'GetX'],
    ),
    Project(
      slug: 'wird',
      nameEn: 'Wird',
      nameAr: 'ورد',
      aboutEn: 'Arabic azkar and prayer-times app.',
      aboutAr: 'تطبيق أذكار ومواقيت صلاة بالعربي.',
      stack: ['Flutter', 'Bloc', 'Supabase'],
      githubUrl: 'https://github.com/MahmoudReda0o0/wird',
    ),
    Project(
      slug: 'mivo',
      nameEn: 'Mivo',
      nameAr: 'ميفو',
      aboutEn: 'This site: an AI CV you can question.',
      aboutAr: 'هذا الموقع: سيرة ذاتية تسألها.',
      stack: ['Flutter Web', 'Supabase'],
      githubUrl: repoUrl,
    ),
  ];
}
