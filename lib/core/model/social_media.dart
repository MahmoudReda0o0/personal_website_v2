/// Mahmoud's public links, from the `social_media` table.
/// An empty value means "don't show it".
class SocialMedia {
  /// The columns visitors may read. The table is closed to them otherwise,
  /// so asking for `*` fails.
  static const String columns = 'whats_app, linkedin, github, email';

  final String whatsapp;
  final String linkedin;
  final String github;
  final String email;

  const SocialMedia({
    this.whatsapp = '',
    this.linkedin = '',
    this.github = '',
    this.email = '',
  });

  factory SocialMedia.fromJson(Map<String, dynamic> json) {
    String read(String key) => (json[key] ?? '').toString().trim();
    return SocialMedia(
      whatsapp: read('whats_app'),
      linkedin: read('linkedin'),
      github: read('github'),
      email: read('email'),
    );
  }

  /// Shown until the table loads, or if it can't be reached.
  static const SocialMedia fallback = SocialMedia(
    github: 'https://github.com/MahmoudReda0o0',
  );

  String get githubUrl =>
      github.isEmpty ? fallback.github : _webUrl(github);

  String? get linkedinUrl => linkedin.isEmpty ? null : _webUrl(linkedin);

  /// Accepts a full wa.me link or a phone number, local (01…) or not.
  String? get whatsappUrl {
    if (whatsapp.isEmpty) return null;
    if (whatsapp.contains('/')) return _webUrl(whatsapp);
    var digits = whatsapp.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('00')) digits = digits.substring(2);
    if (digits.length == 11 && digits.startsWith('01')) digits = '2$digits';
    return digits.isEmpty ? null : 'https://wa.me/$digits';
  }

  String? get emailUrl => email.contains('@') ? 'mailto:$email' : null;

  static String _webUrl(String value) =>
      value.startsWith('http') ? value : 'https://$value';
}
