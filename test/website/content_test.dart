import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mivo/core/app/app_image.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/model/social_media.dart';
import 'package:mivo/feature/provider/ai_provider.dart';

void main() {
  group('SocialMedia', () {
    test('shows nothing for empty links, and always has GitHub', () {
      const none = SocialMedia();
      expect(none.githubUrl, 'https://github.com/MahmoudReda0o0');
      expect(none.linkedinUrl, isNull);
      expect(none.whatsappUrl, isNull);
      expect(none.emailUrl, isNull);
    });

    test('turns phone numbers into WhatsApp links', () {
      String? url(String value) => SocialMedia(whatsapp: value).whatsappUrl;
      expect(url('01000000000'), 'https://wa.me/201000000000');
      expect(url('+20 100 000 0000'), 'https://wa.me/201000000000');
      expect(url('0020 1000000000'), 'https://wa.me/201000000000');
      expect(url('wa.me/201000000000'), 'https://wa.me/201000000000');
    });

    test('asks for exactly the columns it shows', () {
      final row = SocialMedia.fromJson({
        for (final column in SocialMedia.columns.split(', '))
          column: 'someone@example.com/$column',
      });
      expect(row.whatsappUrl, endsWith('/whats_app'));
      expect(row.linkedinUrl, endsWith('/linkedin'));
      expect(row.githubUrl, endsWith('/github'));
      expect(row.emailUrl, endsWith('/email'));
      expect(SocialMedia.columns.split(', '), hasLength(4));
    });

    test('reads a row with missing and null columns', () {
      final row = SocialMedia.fromJson({'linkedin': null, 'github': ' x.y/z '});
      expect(row.linkedinUrl, isNull);
      expect(row.githubUrl, 'https://x.y/z');
    });
  });

  group('MivoText', () {
    test('direction follows the words, not the brand names in them', () {
      expect(MivoText.directionOf('Hello'), TextDirection.ltr);
      expect(MivoText.directionOf('أهلًا'), TextDirection.rtl);
      expect(
        MivoText.directionOf('Blue HR تطبيق بيتابع حضور العمال وانصرافهم'),
        TextDirection.rtl,
      );
      expect(
        MivoText.directionOf('He built Wird (ورد), an azkar app'),
        TextDirection.ltr,
      );
      expect(
        MivoText.directionOf('مبني بـ Flutter Web و Supabase.'),
        TextDirection.rtl,
      );
      expect(
        MivoText.directionOf('بيستخدم Bloc, Provider, GetX, Riverpod'),
        TextDirection.rtl,
      );
      expect(
        MivoText.directionOf('ورد is an azkar app that he built'),
        TextDirection.ltr,
      );
      expect(MivoText.directionOf('123'), TextDirection.ltr);
    });

    test('Arabic never gets letter spacing', () {
      final style = MivoText.forText(MivoText.display, 'محمود');
      expect(style.letterSpacing, 0);
      expect(style.fontFamily, MivoText.arabic);
      expect(MivoText.forText(MivoText.display, 'Mahmoud'), MivoText.display);
    });
  });

  test('every Mivo state has a picture that exists', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    for (final state in MivoState.values) {
      final data = await rootBundle.load(AppImage.mivo(state));
      expect(data.lengthInBytes, greaterThan(0), reason: state.name);
    }
  });
}
