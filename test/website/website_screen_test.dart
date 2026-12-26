import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_theme.dart';
import 'package:mivo/core/model/ai_chat_model.dart';
import 'package:mivo/core/model/custom_link.dart';
import 'package:mivo/core/model/project.dart';
import 'package:mivo/core/model/social_media.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';
import 'package:mivo/feature/provider/ai_provider.dart';
import 'package:mivo/feature/provider/app_provider.dart';
import 'package:mivo/feature/supabase_data/s_function.dart';
import 'package:mivo/website/sections/intro_section.dart';
import 'package:mivo/website/website_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../fake_projects.dart';

/// Stands in for the Edge Functions. Each question waits until the test
/// answers it, so the "thinking" state can be checked too.
class FakeFunctions extends SupabaseFunction {
  final List<String> asked = [];
  final List<String> saved = [];
  Completer<AiChatModel> next = Completer();

  @override
  Future<AiChatModel> askMivoV2(String question, {String? linkCode}) {
    asked.add(question);
    next = Completer();
    return next.future;
  }

  @override
  Future<bool> addQuestion(
    String question,
    String answer, {
    String? linkCode,
  }) async {
    saved.add(question);
    return true;
  }
}

void main() {
  late FakeProjects projects;
  late FakeFunctions functions;
  late MivoAiProvider ai;
  late AppProvider app;

  /// Supabase is never initialised here, which is also what a paused
  /// project looks like: the page must work on its built-in content. The
  /// projects fail to load too, unless [withProjects] says otherwise.
  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(1440, 1000),
    String lang = 'en',
    FakeProjects? withProjects,
    Map<String, Object> saved = const {},
  }) async {
    SharedPreferences.setMockInitialValues(saved);
    projects = withProjects ?? FakeProjects();
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    functions = FakeFunctions();
    ai = MivoAiProvider(functions: functions)..setLanguage(lang);
    app = AppProvider(projectsRepository: projects);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: ai),
          ChangeNotifierProvider.value(value: app),
        ],
        child: MaterialApp(theme: MivoTheme.dark, home: const WebsiteScreen()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }

  Finder paragraph(String text) => find.byWidgetPredicate(
    (w) => w is MivoParagraph && w.text == text,
  );

  group('layout has no overflow', () {
    for (final lang in ['en', 'ar']) {
      for (final width in [360.0, 390.0, 768.0, 1024.0, 1440.0]) {
        testWidgets('$lang at ${width.toInt()}px', (tester) async {
          await open(tester, size: Size(width, 900), lang: lang);
          ai.greeting = const LinkGreeting(
            name: 'Acme for Software and Trading',
            description: 'Thanks for having a look at my work.',
          );
          app
            ..social = const SocialMedia(
              github: 'https://github.com/MahmoudReda0o0',
              linkedin: 'https://www.linkedin.com/in/example',
              whatsapp: '01000000000',
              email: 'someone@example.com',
            )
            ..notifyListeners();
          ai.askMivoV2('A question');
          await tester.pump();
          functions.next.complete(
            AiChatModel(
              answer: 'An answer. ' * 40,
              suggestions: const ['A follow-up question?', 'Another one?'],
            ),
          );
          await tester.pump(const Duration(milliseconds: 200));
          expect(tester.takeException(), isNull);
        });
      }
    }
  });

  testWidgets('shows who he is without any data from Supabase', (
    tester,
  ) async {
    await open(tester);
    expect(paragraph('Mahmoud Reda'), findsOneWidget);
    expect(
      find.text('// FLUTTER DEVELOPER · MANSOURA, EGYPT'),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(IntroSection),
        matching: find.text('GitHub'),
      ),
      findsOneWidget,
    );
    // No link, no button.
    expect(find.text('LinkedIn'), findsNothing);
    expect(find.text('WhatsApp'), findsNothing);
    expect(find.text('Download CV'), findsNothing);
  });

  testWidgets('a personal link greets the visitor by name', (tester) async {
    await open(tester);
    ai
      ..greeting = const LinkGreeting(name: 'Acme', description: 'Welcome.')
      ..updateMivoState(MivoState.success);
    await tester.pump();
    expect(find.text('Hi Acme'), findsOneWidget);
    expect(paragraph('Welcome.'), findsOneWidget);
  });

  testWidgets('typing a question: thinking, then the answer', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Is he open to work?');
    await tester.pump();
    await tester.tap(find.byTooltip('Send question'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(functions.asked, ['Is he open to work?']);
    expect(find.byType(QuestionTurn), findsOneWidget);
    expect(
      tester.widget<AnswerTurn>(find.byType(AnswerTurn)).kind,
      AnswerKind.thinking,
    );

    functions.next.complete(
      const AiChatModel(answer: 'Yes.', suggestions: ['Where?']),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final answer = tester.widget<AnswerTurn>(find.byType(AnswerTurn));
    expect(answer.kind, AnswerKind.answer);
    expect(answer.followUps, ['Where?']);
    expect(functions.saved, ['Is he open to work?']);
    // The field is ready for the next question.
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller!.text, isEmpty);
  });

  testWidgets('a failed answer offers a retry and a contact', (tester) async {
    await open(tester);
    app
      ..social = const SocialMedia(whatsapp: '01000000000')
      ..notifyListeners();
    ai.askMivoV2('Is he open to work?');
    await tester.pump();
    functions.next.completeError(StateError('down'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(ai.failed, isTrue);
    expect(ai.mivoState, MivoState.sad);
    expect(functions.saved, isEmpty);
    expect(
      find.descendant(
        of: find.byType(AnswerTurn),
        matching: find.text('WhatsApp'),
      ),
      findsOneWidget,
    );

    await tester.ensureVisible(find.text('Try again'));
    await tester.pump();
    await tester.tap(find.text('Try again'));
    await tester.pump();
    expect(functions.asked, ['Is he open to work?', 'Is he open to work?']);
    functions.next.complete(const AiChatModel(answer: 'Yes.'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(ai.failed, isFalse);
  });

  testWidgets('"Ask about it" asks Mivo about that project', (tester) async {
    await open(tester);
    await tester.ensureVisible(find.text('Ask about it').first);
    await tester.pump();
    await tester.tap(find.text('Ask about it').first);
    await tester.pump();
    expect(functions.asked, ['Tell me about Blue HR']);
    functions.next.complete(const AiChatModel(answer: 'An app.'));
    await tester.pump(const Duration(milliseconds: 400));
  });

  group('projects from Supabase', () {
    const zoom = Project(
      id: 7,
      slug: 'zoom-store-admin',
      nameEn: 'Zoom Store Admin',
      aboutEn: 'Orders, payments and stock for a fashion store.',
      stack: ['Flutter', 'Bloc'],
      playStoreUrl: 'https://play.google.com/store/apps/details?id=x',
      inProgress: true,
    );

    testWidgets('a project added in the admin app shows on the page', (
      tester,
    ) async {
      await open(tester, withProjects: FakeProjects([zoom]));
      expect(paragraph('Zoom Store Admin'), findsOneWidget);
      expect(find.text('Flutter · Bloc'), findsOneWidget);
      expect(find.text('Google Play'), findsOneWidget);
      expect(find.text('in progress'), findsOneWidget);
      // The built-in list is only for when Supabase is down.
      expect(paragraph('Blue HR'), findsNothing);
    });

    testWidgets('English text fills in for missing Arabic', (tester) async {
      await open(tester, withProjects: FakeProjects([zoom]), lang: 'ar');
      expect(paragraph('Zoom Store Admin'), findsOneWidget);
      expect(find.text('قيد التنفيذ'), findsOneWidget);
    });

    testWidgets('holds the place while they load', (tester) async {
      final slow = FakeProjects([zoom])..wait = Completer();
      await open(tester, withProjects: slow);
      expect(find.bySemanticsLabel('Loading projects'), findsOneWidget);
      expect(paragraph('Blue HR'), findsNothing);
      slow.wait!.complete();
      await tester.pump();
      await tester.pump();
      expect(paragraph('Zoom Store Admin'), findsOneWidget);
    });

    testWidgets('gives up on a slow answer after 6 seconds', (tester) async {
      final slow = FakeProjects([zoom])..wait = Completer();
      await open(tester, withProjects: slow);
      await tester.pump(const Duration(seconds: 7));
      await tester.pump();
      expect(paragraph('Blue HR'), findsOneWidget);
    });

    testWidgets('Supabase down: shows the list from the last visit', (
      tester,
    ) async {
      await open(
        tester,
        withProjects: FakeProjects([], true),
        saved: {
          'mivo_projects': jsonEncode([zoom.toJson()]),
        },
      );
      expect(paragraph('Zoom Store Admin'), findsOneWidget);
      expect(paragraph('Blue HR'), findsNothing);
    });

    testWidgets('the last list is replaced by the new one', (tester) async {
      await open(
        tester,
        withProjects: FakeProjects([zoom]),
        saved: {
          'mivo_projects': jsonEncode([
            const Project(slug: 'old', nameEn: 'Old one').toJson(),
          ]),
        },
      );
      expect(paragraph('Zoom Store Admin'), findsOneWidget);
      expect(paragraph('Old one'), findsNothing);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('mivo_projects'), contains('zoom-store-admin'));
    });

    testWidgets('everything hidden: no section and no link to it', (
      tester,
    ) async {
      await open(tester, withProjects: FakeProjects([]));
      expect(paragraph("Things I've built"), findsNothing);
      expect(find.text('Work'), findsNothing);
      expect(find.text('Play'), findsOneWidget);
    });

    testWidgets('a long name keeps clear of the description', (tester) async {
      const name = 'Service booking apps and more';
      const about = 'Book workers by the hour.';
      await open(
        tester,
        size: const Size(1440, 900),
        withProjects: FakeProjects([
          const Project(id: 1, slug: 'x', nameEn: name, aboutEn: about),
        ]),
      );
      final gap =
          tester.getTopLeft(paragraph(about)).dx -
          tester.getTopRight(paragraph(name)).dx;
      expect(gap, greaterThanOrEqualTo(16));
    });

    for (final width in [360.0, 768.0, 1440.0]) {
      testWidgets('long text fits at ${width.toInt()}px', (tester) async {
        final long = Project(
          id: 1,
          slug: 'long',
          nameEn: 'A project with quite a long name in it',
          aboutEn: 'What it does, told at length. ' * 8,
          stack: const ['Flutter', 'Bloc', 'Dio', 'Odoo API', 'HyperPay'],
          githubUrl: 'https://github.com/x',
          appStoreUrl: 'https://apps.apple.com/x',
          playStoreUrl: 'https://play.google.com/x',
          websiteUrl: 'https://example.com',
          inProgress: true,
        );
        await open(
          tester,
          size: Size(width, 900),
          withProjects: FakeProjects([long]),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });

  testWidgets('the language button switches text and direction', (
    tester,
  ) async {
    await open(tester);
    await tester.tap(find.byTooltip('العربية'));
    await tester.pump();
    expect(paragraph('محمود رضا'), findsOneWidget);
    expect(find.text('اسأل ميفو عني'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(AskField))),
      TextDirection.rtl,
    );
    await tester.tap(find.byTooltip('English'));
    await tester.pump();
    expect(paragraph('Mahmoud Reda'), findsOneWidget);
  });

  testWidgets('hot reload flips the theme and keeps the chat', (tester) async {
    await open(tester);
    ai.askMivoV2('A question');
    await tester.pump();
    functions.next.complete(const AiChatModel(answer: 'An answer.'));
    await tester.pump();

    MivoColors colors() => tester.element(find.byType(AskField)).mivoColors;
    expect(colors().ground, MivoColors.dark.ground);
    await tester.tap(find.text('Hot reload'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(colors().ground, MivoColors.light.ground);
    expect(find.byType(AnswerTurn), findsOneWidget);
    await tester.pump(const Duration(seconds: 4)); // Let the toast hide.
  });

  testWidgets('switching games keeps the board', (tester) async {
    await open(tester);
    final cell = find.bySemanticsLabel('Row 2, column 2, empty');
    await tester.ensureVisible(cell);
    await tester.pump();
    await tester.tap(cell);
    await tester.pump(const Duration(milliseconds: 600)); // Mivo's move.
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('X'), findsOneWidget);
    expect(find.text('O'), findsOneWidget);

    await tester.tap(find.text('Simon Says'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('X'), findsNothing);
    expect(find.text('???'), findsOneWidget);

    await tester.tap(find.text('Tic Tac Toe'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('X'), findsOneWidget);
  });
}
