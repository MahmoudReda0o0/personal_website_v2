import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Loads the site's real fonts for every test. The default test font draws
/// each letter as a full square, so layout checks would be meaningless.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  const fonts = {
    'IBMPlexSans': ['Regular', 'Medium', 'SemiBold'],
    'IBMPlexSansArabic': ['Regular', 'Medium', 'SemiBold'],
    'JetBrainsMono': ['Regular', 'Bold'],
  };
  for (final MapEntry(key: family, value: weights) in fonts.entries) {
    final loader = FontLoader(family);
    for (final weight in weights) {
      loader.addFont(rootBundle.load('assets/fonts/$family-$weight.ttf'));
    }
    await loader.load();
  }
  await testMain();
}
