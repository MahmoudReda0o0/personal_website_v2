import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mivo/core/design/mivo_theme.dart';
import 'package:mivo/core/widgets/mivo_widgets.dart';

/// Hosts [child] in the Mivo dark theme.
Widget host(
  Widget child, {
  TextDirection direction = TextDirection.ltr,
  bool reduceMotion = false,
}) {
  return MaterialApp(
    theme: MivoTheme.dark,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Directionality(
          textDirection: direction,
          child: Scaffold(
            body: Center(
              child: Padding(padding: const EdgeInsets.all(16), child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('MivoButton', () {
    testWidgets('calls onPressed and is at least 44px tall', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(MivoButton(label: 'Download CV', onPressed: () => taps++)),
      );
      await tester.tap(find.text('Download CV'));
      expect(taps, 1);
      expect(
        tester.getSize(find.byType(FilledButton)).height,
        greaterThanOrEqualTo(44),
      );
    });

    testWidgets(
      'keeps its size on desktop',
      (tester) async {
        await tester.pumpWidget(
          host(
            Column(
              children: [
                MivoButton(label: 'Download CV', onPressed: () {}),
                MivoChip(label: 'A question?', onPressed: () {}),
              ],
            ),
          ),
        );
        expect(tester.getSize(find.byType(MivoButton)).height, 44);
        expect(tester.getSize(find.byType(MivoChip)).height, 40);
      },
      variant: TargetPlatformVariant.desktop(),
    );

    testWidgets('is disabled when onPressed is null', (tester) async {
      await tester.pumpWidget(
        host(const MivoButton(label: 'Download CV', onPressed: null)),
      );
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
          isNull);
    });

    testWidgets('secondary and ghost variants render', (tester) async {
      await tester.pumpWidget(
        host(
          Column(
            children: [
              MivoButton(
                label: 'Reset score',
                onPressed: () {},
                variant: MivoButtonVariant.secondary,
              ),
              MivoButton(
                label: 'Restart',
                icon: Icons.refresh,
                onPressed: () {},
                variant: MivoButtonVariant.ghost,
              ),
            ],
          ),
        ),
      );
      expect(find.byType(OutlinedButton), findsOneWidget);
      expect(find.text('Restart'), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('icon-only button is named and 44x44', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          MivoButton.icon(
            icon: Icons.arrow_upward_rounded,
            semanticLabel: 'Send question',
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.tap(find.byTooltip('Send question'));
      expect(taps, 1);
      final size = tester.getSize(find.byType(IconButton));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));
    });
  });

  group('MivoChip', () {
    testWidgets('shows the › prompt left-to-right and sends on tap',
        (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(MivoChip(label: 'Is he open to remote work?', onPressed: () => taps++)),
      );
      expect(find.textContaining('› '), findsOneWidget);
      await tester.tap(find.byType(MivoChip));
      expect(taps, 1);
    });

    testWidgets('mirrors the prompt right-to-left', (tester) async {
      await tester.pumpWidget(
        host(
          MivoChip(label: 'متاح للعمل عن بُعد؟', onPressed: () {}),
          direction: TextDirection.rtl,
        ),
      );
      expect(find.textContaining('‹ '), findsOneWidget);
    });

    testWidgets('action chips can hide the prompt', (tester) async {
      await tester.pumpWidget(
        host(MivoChip(label: 'Try again', onPressed: () {}, showPrompt: false)),
      );
      expect(find.textContaining('›'), findsNothing);
    });
  });

  testWidgets('SectionLabel shows // and upper case', (tester) async {
    await tester.pumpWidget(host(const SectionLabel('ask mivo')));
    expect(find.textContaining('// ASK MIVO'), findsOneWidget);
  });

  group('AskField', () {
    testWidgets('sends the trimmed question with the button', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? sent;
      await tester.pumpWidget(
        host(AskField(controller: controller, onSubmit: (q) => sent = q)),
      );

      IconButton send() => tester.widget<IconButton>(find.byType(IconButton));
      expect(send().onPressed, isNull, reason: 'empty field: Send disabled');

      await tester.enterText(find.byType(TextField), '  Is he open to remote work?  ');
      await tester.pump();
      await tester.tap(find.byTooltip('Send question'));
      expect(sent, 'Is he open to remote work?');
    });

    testWidgets('sends with the keyboard', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      String? sent;
      await tester.pumpWidget(
        host(AskField(controller: controller, onSubmit: (q) => sent = q)),
      );
      await tester.enterText(find.byType(TextField), 'Has he built payment flows?');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      expect(sent, 'Has he built payment flows?');
    });

    testWidgets('does not send while Mivo is answering', (tester) async {
      final controller = TextEditingController(text: 'A question');
      addTearDown(controller.dispose);
      var calls = 0;
      await tester.pumpWidget(
        host(AskField(controller: controller, onSubmit: (_) => calls++, busy: true)),
      );
      expect(tester.widget<IconButton>(find.byType(IconButton)).onPressed, isNull);
      await tester.showKeyboard(find.byType(TextField));
      await tester.testTextInput.receiveAction(TextInputAction.send);
      expect(calls, 0);
    });

    testWidgets('is never wider than the reading width', (tester) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);
      tester.view.physicalSize = const Size(1440, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        host(SizedBox(width: 1300, child: AskField(controller: controller, onSubmit: (_) {}))),
      );
      expect(tester.getSize(find.byType(AnimatedContainer)).width,
          lessThanOrEqualTo(680));
    });
  });

  group('Conversation turns', () {
    testWidgets('question shows the speaker and the text', (tester) async {
      await tester.pumpWidget(
        host(const QuestionTurn(text: 'What is his strongest project?')),
      );
      expect(find.text('YOU'), findsOneWidget);
      expect(find.text('What is his strongest project?'), findsOneWidget);
    });

    testWidgets('answer sends a follow-up when tapped', (tester) async {
      String? picked;
      await tester.pumpWidget(
        host(
          AnswerTurn.answer(
            text: 'Blue HR.',
            followUps: const ['Can I see the code?'],
            onFollowUp: (q) => picked = q,
          ),
        ),
      );
      expect(find.text('MIVO'), findsOneWidget);
      await tester.tap(find.byType(MivoChip));
      expect(picked, 'Can I see the code?');
    });

    testWidgets('thinking is announced and still under reduced motion',
        (tester) async {
      final semantics = tester.ensureSemantics();
      await tester.pumpWidget(
        host(const AnswerTurn.thinking(), reduceMotion: true),
      );
      expect(find.bySemanticsLabel('Mivo is thinking'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isFalse);
      semantics.dispose();
    });

    testWidgets('thinking animates otherwise', (tester) async {
      await tester.pumpWidget(host(const AnswerTurn.thinking()));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('error offers retry and contact', (tester) async {
      var retries = 0;
      var contacts = 0;
      await tester.pumpWidget(
        host(
          AnswerTurn.error(
            text: "I couldn't answer just now.",
            onRetry: () => retries++,
            onContact: () => contacts++,
            contactLabel: 'WhatsApp',
          ),
        ),
      );
      expect(find.textContaining('Error:'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.tap(find.text('WhatsApp'));
      expect(retries, 1);
      expect(contacts, 1);
    });
  });
}
