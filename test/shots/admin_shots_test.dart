// Temporary: pictures of the admin screens for review.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mivo/core/app/app_theme.dart';
import 'package:mivo/core/model/project.dart';
import 'package:mivo/feature/screen/project_form_screen.dart';
import 'package:mivo/feature/screen/projects_screen.dart';

import '../fake_projects.dart';

const list = [
  Project(id: 1, slug: 'wird', nameEn: 'Wird', nameAr: 'ورد', aboutEn: 'Azkar, prayer times and a qibla compass.', aboutAr: 'أذكار ومواقيت صلاة وقبلة.', stack: ['Flutter', 'Bloc', 'Supabase'], githubUrl: 'https://github.com/MahmoudReda0o0/wird'),
  Project(id: 2, slug: 'blue-hr', nameEn: 'Blue HR', aboutEn: 'x', stack: ['Flutter', 'GetX']),
  Project(id: 3, slug: 'mivo', nameEn: 'Mivo', aboutEn: 'x', stack: ['Flutter Web', 'Supabase'], isVisible: false),
];

void main() {
  for (final dark in [false, true]) {
    for (final (name, size) in [('list', const Size(390, 700)), ('form', const Size(390, 1750)), ('phone', const Size(390, 780))]) {
      testWidgets('$name $dark', (tester) async {
        final root = Platform.environment['FLUTTER_ROOT']!;
        final icons = File('$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
        await tester.runAsync(() async {
          final loader = FontLoader('MaterialIcons')
            ..addFont(icons.readAsBytes().then(ByteData.sublistView));
          await loader.load();
        });
        tester.view.physicalSize = size * 2;
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        final base = dark ? AppTheme.dark : AppTheme.light;
        final theme = base.copyWith(
          textTheme: base.textTheme.apply(fontFamily: 'IBMPlexSans', fontFamilyFallback: ['IBMPlexSansArabic']),
          primaryTextTheme: base.primaryTextTheme.apply(fontFamily: 'IBMPlexSans'),
        );
        await tester.pumpWidget(MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: theme,
          home: DefaultTextStyle.merge(
            style: const TextStyle(fontFamily: 'IBMPlexSans', fontFamilyFallback: ['IBMPlexSansArabic']),
            child: name == 'list'
                ? ProjectsScreen(repository: FakeProjects(list))
                : ProjectFormScreen(repository: FakeProjects(list), project: name == 'form' ? list.first : null, nextOrder: 3, pickImages: ({required several}) async => [Uint8List(4)]),
          ),
        ));
        await tester.pumpAndSettle();
        if (name == 'form') {
          await tester.tap(find.text('Add screenshots'));
          await tester.pumpAndSettle();
        }
        if (name == 'phone') {
          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();
        }
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/${name}_${dark ? 'dark' : 'light'}.png'));
      });
    }
  }
}
