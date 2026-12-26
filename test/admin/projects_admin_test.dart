import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mivo/core/app/app_theme.dart';
import 'package:mivo/core/model/project.dart';
import 'package:mivo/feature/screen/project_form_screen.dart';
import 'package:mivo/feature/screen/projects_screen.dart';
import 'package:mivo/feature/supabase_data/projects_repository.dart';
import 'package:mivo/feature/supabase_data/s_config.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../fake_projects.dart';

const blueHr = Project(
  id: 1,
  slug: 'blue-hr',
  nameEn: 'Blue HR',
  aboutEn: 'Attendance.',
  stack: ['Flutter', 'GetX'],
  images: ['https://files.test/old.png'],
);
const wird = Project(id: 2, slug: 'wird', nameEn: 'Wird', sortOrder: 1);

void main() {
  void phone(WidgetTester tester) {
    // Tall, so every field of the form is built.
    tester.view.physicalSize = const Size(390, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> openList(WidgetTester tester, FakeProjects repo) async {
    phone(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: ProjectsScreen(repository: repo),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// The form alone, with a picker that returns [pictures] pictures.
  Future<void> openForm(
    WidgetTester tester,
    FakeProjects repo, {
    Project? project,
    int pictures = 1,
  }) async {
    phone(tester);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => ProjectFormScreen(
                  repository: repo,
                  project: project,
                  nextOrder: 5,
                  pickImages: ({required several}) async => [
                    for (var i = 0; i < pictures; i++) Uint8List(8),
                  ],
                ),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  group('list', () {
    testWidgets('shows every project, hidden ones too', (tester) async {
      final repo = FakeProjects([blueHr, wird.copyWith(isVisible: false)]);
      await openList(tester, repo);
      expect(find.text('Blue HR'), findsOneWidget);
      expect(find.text('Flutter · GetX'), findsOneWidget);
      final switches = tester.widgetList<Switch>(find.byType(Switch));
      expect(switches.map((s) => s.value), [true, false]);
    });

    testWidgets('turning one off hides it from visitors', (tester) async {
      final repo = FakeProjects([blueHr, wird]);
      await openList(tester, repo);
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect((await repo.visible()).map((p) => p.slug), ['wird']);
    });

    testWidgets('a failed change goes back and says so', (tester) async {
      final repo = FakeProjects([blueHr, wird]);
      await openList(tester, repo);
      repo.down = true;
      await tester.tap(find.byType(Switch).first);
      await tester.pumpAndSettle();
      expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
      expect(find.textContaining('Not saved.'), findsOneWidget);
    });

    testWidgets('dragging changes the order', (tester) async {
      final repo = FakeProjects([blueHr, wird]);
      await openList(tester, repo);
      await tester.timedDrag(
        find.byIcon(Icons.drag_handle).first,
        const Offset(0, 140),
        const Duration(milliseconds: 500),
      );
      await tester.pumpAndSettle();
      expect(repo.rows.map((p) => p.slug), ['wird', 'blue-hr']);
      expect(repo.rows.map((p) => p.sortOrder), [0, 1]);
    });

    testWidgets('offers a retry when it cannot load', (tester) async {
      final repo = FakeProjects([blueHr], true);
      await openList(tester, repo);
      expect(find.text('Could not load the projects.'), findsOneWidget);
      repo.down = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.text('Blue HR'), findsOneWidget);
    });

    testWidgets('adding one puts it last and shows it', (tester) async {
      final repo = FakeProjects([blueHr, wird]);
      await openList(tester, repo);
      await tester.tap(find.text('Add project'));
      await tester.pumpAndSettle();
      await tester.enterText(field('Name'), 'Zoom Store Admin');
      await tester.enterText(
        field('What it does, in one sentence'),
        'Runs a store.',
      );
      await tester.enterText(
        field('Built with, separated by commas'),
        'Flutter, Bloc، Dio, ',
      );
      await tester.enterText(field('GitHub'), 'github.com/x/y');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Zoom Store Admin'), findsOneWidget);
      final added = (await repo.visible()).last;
      expect(added.slug, 'zoom-store-admin');
      expect(added.stack, ['Flutter', 'Bloc', 'Dio']);
      expect(added.githubUrl, 'https://github.com/x/y');
      expect(added.sortOrder, 2);
    });
  });

  group('form', () {
    testWidgets('needs a name, a sentence and real links', (tester) async {
      final repo = FakeProjects([]);
      await openForm(tester, repo);
      await tester.enterText(field('App Store'), 'not a link');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Write the name first.'), findsOneWidget);
      expect(find.text('Write one sentence about it.'), findsOneWidget);
      expect(find.text('This is not a link.'), findsOneWidget);
      expect(repo.rows, isEmpty);
    });

    testWidgets('renaming keeps the slug', (tester) async {
      final repo = FakeProjects([blueHr]);
      await openForm(tester, repo, project: blueHr);
      await tester.enterText(field('Name'), 'Blue HR 2');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.rows.single.nameEn, 'Blue HR 2');
      expect(repo.rows.single.slug, 'blue-hr');
      expect(repo.rows.single.images, blueHr.images);
      expect(repo.removedImages, isEmpty);
    });

    testWidgets('a taken name says so and keeps the text', (tester) async {
      final repo = FakeProjects([blueHr])
        ..saveError = const PostgrestException(message: 'x', code: '23505');
      await openForm(tester, repo);
      await tester.enterText(field('Name'), 'Blue HR');
      await tester.enterText(field('What it does, in one sentence'), 'A.');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        find.text('There is already a project called "Blue HR".'),
        findsOneWidget,
      );
      expect(find.text('Save'), findsOneWidget);
    });

    testWidgets('screenshots are uploaded and saved in order', (tester) async {
      final repo = FakeProjects([blueHr]);
      await openForm(tester, repo, project: blueHr, pictures: 2);
      await tester.tap(find.text('Add screenshots'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove Screenshot 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repo.rows.single.images, [
        'https://files.test/1.png',
        'https://files.test/2.png',
      ]);
      // The one taken out is deleted from storage, only after saving.
      expect(repo.removedImages, ['https://files.test/old.png']);
    });

    testWidgets('leaving asks first, then drops new uploads', (tester) async {
      final repo = FakeProjects([blueHr]);
      await openForm(tester, repo, project: blueHr);
      await tester.tap(find.text('Add icon'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Leave without saving?'), findsOneWidget);
      await tester.tap(find.text('Leave'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
      expect(repo.removedImages, ['https://files.test/1.png']);
      expect(repo.rows.single.iconUrl, isNull);
    });

    testWidgets('deleting asks first', (tester) async {
      final repo = FakeProjects([blueHr, wird]);
      await openForm(tester, repo, project: blueHr);
      await tester.tap(find.byTooltip('Delete project'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(repo.rows, hasLength(2));
      await tester.tap(find.byTooltip('Delete project'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(repo.rows.single.slug, 'wird');
    });
  });

  group('Project', () {
    test('survives a round trip, and missing or null columns', () {
      final copy = Project.fromJson({...blueHr.toJson(), 'id': 1});
      expect(copy.toJson(), blueHr.toJson());
      final bare = Project.fromJson({'name_en': ' X ', 'stack': null});
      expect(bare.nameEn, 'X');
      expect(bare.stack, isEmpty);
      expect(bare.isVisible, isTrue);
      expect(bare.githubUrl, isNull);
    });

    test('makes slugs the database accepts', () {
      expect(Project.slugOf('Blue HR'), 'blue-hr');
      expect(Project.slugOf('  Zoom & Store!! v2 '), 'zoom-store-v2');
      expect(Project.slugOf('ورد'), isEmpty);
    });
  });

  group('pictures', () {
    test('knows the type from the bytes', () {
      String? type(List<int> b) =>
          ProjectsRepository.imageType(Uint8List.fromList(b));
      expect(type([0x89, 0x50, 0x4E, 0x47, 0]), 'png');
      expect(type([0xFF, 0xD8, 0xFF, 0xE0]), 'jpg');
      expect(type([...'RIFF1234WEBP'.codeUnits]), 'webp');
      expect(type('<svg onload=x>'.codeUnits), isNull);
      expect(type([]), isNull);
    });

    test('only deletes files from its own bucket', () {
      const base = SupabaseConfig.supabaseUrl;
      expect(
        ProjectsRepository.pathOf(
          '$base/storage/v1/object/public/project-images/12.png?x=1',
        ),
        '12.png',
      );
      expect(ProjectsRepository.pathOf('https://x.com/12.png'), isNull);
      expect(
        ProjectsRepository.pathOf(
          '$base/storage/v1/object/public/other/12.png',
        ),
        isNull,
      );
    });
  });
}
