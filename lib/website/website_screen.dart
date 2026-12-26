import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mivo/core/app/app_image.dart';
import 'package:mivo/core/design/mivo_theme.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/feature/provider/ai_provider.dart';
import 'package:mivo/feature/provider/app_provider.dart';
import 'package:mivo/website/dev_tools/dev_mode_provider.dart';
import 'package:mivo/website/dev_tools/dev_tools_layer.dart';
import 'package:mivo/website/dev_tools/inspect_catalog.dart';
import 'package:mivo/website/dev_tools/inspect_target.dart';
import 'package:mivo/website/sections/ask_section.dart';
import 'package:mivo/website/sections/intro_section.dart';
import 'package:mivo/website/sections/play_section.dart';
import 'package:mivo/website/sections/site_footer.dart';
import 'package:mivo/website/sections/site_header.dart';
import 'package:mivo/website/sections/site_section.dart';
import 'package:mivo/website/sections/work_section.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// The public website, top to bottom:
/// header → intro → ask Mivo → selected work → games → footer.
///
/// It shows right away with the built-in content and fills in what comes
/// from Supabase when it arrives. The "Flutter dev tools" sit on top; each
/// part is wrapped in an [InspectTarget] so the inspector can explain it.
class WebsiteScreen extends StatefulWidget {
  const WebsiteScreen({super.key});

  @override
  State<WebsiteScreen> createState() => _WebsiteScreenState();
}

class _WebsiteScreenState extends State<WebsiteScreen> {
  final TextEditingController _question = TextEditingController();
  final FocusNode _askFocus = FocusNode();
  final DevModeProvider _devMode = DevModeProvider();

  final GlobalKey _askKey = GlobalKey();
  final GlobalKey _workKey = GlobalKey();
  final GlobalKey _playKey = GlobalKey();
  final GlobalKey _conversationKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ai = context.read<MivoAiProvider>();
      unawaited(ai.loadStarterQuestions());
      unawaited(ai.loadCustomLink());
      final app = context.read<AppProvider>();
      unawaited(app.initializeApp());
      unawaited(app.loadProjects());
      // So Mivo doesn't blink the first time his state changes.
      precacheImage(const AssetImage(AppImage.mivoThinking), context);
      precacheImage(const AssetImage(AppImage.mivoSad), context);
    });
  }

  @override
  void dispose() {
    _question.dispose();
    _askFocus.dispose();
    _devMode.dispose();
    super.dispose();
  }

  /// Every question goes through here: typed, a chip, a follow-up, a retry
  /// or "Ask about it". It shows in the field while Mivo thinks and clears
  /// once he answers; after an error it stays, ready to edit.
  Future<void> _ask(String question) async {
    final ai = context.read<MivoAiProvider>();
    final text = question.trim();
    if (text.isEmpty || ai.isLoading) return;

    FocusManager.instance.primaryFocus?.unfocus();
    _question.text = text;
    final answered = ai.askMivoV2(text);
    WidgetsBinding.instance.addPostFrameCallback((_) => _showConversation());
    await answered;
    if (mounted && !ai.failed && _question.text == text) _question.clear();
  }

  /// Brings the new question into the upper part of the window, unless it's
  /// already there, so the answer has room to appear under it.
  void _showConversation() {
    final target = _conversationKey.currentContext;
    if (!mounted || target == null) return;
    final box = target.findRenderObject()! as RenderBox;
    final top = box.localToGlobal(Offset.zero).dy;
    final height = MediaQuery.sizeOf(context).height;
    if (top >= 0 && top < height * 0.5) return;
    _scrollTo(_conversationKey, alignment: 0.2);
  }

  void _scrollTo(GlobalKey key, {double alignment = 0}) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      alignment: alignment,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  void _goToAsk() {
    _scrollTo(_askKey);
    _askFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.select((MivoAiProvider ai) => ai.visitorLang);
    final compact = MivoLayout.isCompact(MediaQuery.sizeOf(context).width);
    // Every project hidden from the admin app: no empty section.
    final hasWork = context.select(
      (AppProvider app) => app.projects?.isNotEmpty ?? true,
    );

    final page = SiteLanguage(
      lang: lang,
      child: Scaffold(
        body: DevToolsLayer(
          onRestart: () {
            if (!context.read<MivoAiProvider>().isLoading) _question.clear();
          },
          child: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  InspectTarget(
                    info: InspectCatalog.header,
                    child: SiteHeader(
                      onAsk: _goToAsk,
                      onWork: hasWork ? () => _scrollTo(_workKey) : null,
                      onPlay: () => _scrollTo(_playKey),
                      onSwitchLanguage: () => context
                          .read<MivoAiProvider>()
                          .setLanguage(lang == 'ar' ? 'en' : 'ar'),
                    ),
                  ),
                  SiteSection(
                    top: compact ? 40 : 72,
                    child: InspectTarget(
                      info: InspectCatalog.intro,
                      child: IntroSection(onAsk: _goToAsk),
                    ),
                  ),
                  SiteSection(
                    key: _askKey,
                    top: MivoSpace.s4,
                    child: AskSection(
                      controller: _question,
                      focusNode: _askFocus,
                      onAsk: _ask,
                      conversationKey: _conversationKey,
                    ),
                  ),
                  if (hasWork)
                    SiteSection(
                      key: _workKey,
                      top: MivoSpace.s4,
                      child: InspectTarget(
                        info: InspectCatalog.work,
                        child: WorkSection(onAsk: _ask),
                      ),
                    ),
                  SiteSection(
                    key: _playKey,
                    top: MivoSpace.s4,
                    child: const PlaySection(),
                  ),
                  const Divider(),
                  // Room so the floating dev bar never covers the footer.
                  const SiteSection(
                    top: MivoSpace.s4,
                    bottom: 88,
                    child: SiteFooter(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    // Hot reload flips between the dark and light themes; AnimatedTheme
    // blends the colours while all state (chat, games) stays as it was.
    return ChangeNotifierProvider.value(
      value: _devMode,
      child: Consumer<DevModeProvider>(
        builder: (context, dev, child) => AnimatedTheme(
          data: MivoTheme.of(dev.brightness),
          duration: const Duration(milliseconds: 300),
          child: child!,
        ),
        child: page,
      ),
    );
  }
}
