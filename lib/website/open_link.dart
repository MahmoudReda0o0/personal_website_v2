import 'package:url_launcher/url_launcher.dart';

/// Opens a web, mail or WhatsApp link outside the page (a new tab on web).
Future<void> openLink(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return;
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
