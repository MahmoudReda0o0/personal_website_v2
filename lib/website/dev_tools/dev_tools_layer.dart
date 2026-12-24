import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/feature/provider/ai_provider.dart';
import 'package:mivo/website/dev_tools/dev_mode_provider.dart';
import 'package:mivo/website/site_copy.dart';
import 'package:provider/provider.dart';

/// Puts the "Flutter dev tools" on top of the website:
/// - a small toolbar (Hot reload, Inspect) in the bottom corner,
/// - a quick flash and a `flutter run` style terminal toast on reload,
/// - a banner while Inspect mode is on,
/// - the same keys as `flutter run`: r = hot reload, R = hot restart,
///   i = inspect (ignored while typing in a text field).
class DevToolsLayer extends StatefulWidget {
  const DevToolsLayer({super.key, required this.child, this.onRestart});

  final Widget child;

  /// Called on hot restart, to clear page state such as the question field.
  final VoidCallback? onRestart;

  @override
  State<DevToolsLayer> createState() => _DevToolsLayerState();
}

class _DevToolsLayerState extends State<DevToolsLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );

  List<String> _report = const [];
  int _shownLines = 0;
  bool _toastVisible = false;
  Timer? _lineTimer;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _lineTimer?.cancel();
    _hideTimer?.cancel();
    _flash.dispose();
    super.dispose();
  }

  // ------------------------------ actions ------------------------------

  void _hotReload() {
    final report = context.read<DevModeProvider>().hotReload();
    _play(report, strength: 0.16);
  }

  void _hotRestart() {
    final report = context.read<DevModeProvider>().hotRestart();
    context.read<MivoAiProvider>().resetConversation();
    widget.onRestart?.call();
    _play(report, strength: 0.3);
  }

  void _toggleInspect() => context.read<DevModeProvider>().toggleInspect();

  void _play(List<String> report, {required double strength}) {
    _flashStrength = strength;
    // No full-screen flash for visitors who ask for reduced motion.
    if (!MediaQuery.disableAnimationsOf(context)) _flash.forward(from: 0);
    _lineTimer?.cancel();
    _hideTimer?.cancel();
    setState(() {
      _report = report;
      _shownLines = 1;
      _toastVisible = true;
    });
    // Second line lands a moment later, like the real CLI output.
    _lineTimer = Timer(const Duration(milliseconds: 320), () {
      if (mounted) setState(() => _shownLines = _report.length);
    });
    _hideTimer = Timer(const Duration(milliseconds: 3600), () {
      if (mounted) setState(() => _toastVisible = false);
    });
  }

  double _flashStrength = 0.16;

  // ----------------------------- keyboard ------------------------------

  bool get _isTyping {
    final ctx = FocusManager.instance.primaryFocus?.context;
    if (ctx == null) return false;
    return ctx.widget is EditableText ||
        ctx.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) return false;
    final keys = HardwareKeyboard.instance;
    if (keys.isControlPressed || keys.isMetaPressed || keys.isAltPressed) {
      return false; // Leave browser shortcuts (Ctrl+R etc.) alone.
    }
    if (_isTyping) return false;

    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.keyR) {
      if (keys.isShiftPressed) {
        _hotRestart();
      } else {
        _hotReload();
      }
      return true;
    }
    if (key == LogicalKeyboardKey.keyI) {
      _toggleInspect();
      return true;
    }
    if (key == LogicalKeyboardKey.escape &&
        context.read<DevModeProvider>().inspecting) {
      context.read<DevModeProvider>().stopInspecting();
      return true;
    }
    return false;
  }

  // ------------------------------- build -------------------------------

  @override
  Widget build(BuildContext context) {
    final inspecting = context.select<DevModeProvider, bool>(
      (d) => d.inspecting,
    );
    final isArabic = SiteLanguage.of(context).isArabic;
    final compact = MivoLayout.isCompact(MediaQuery.sizeOf(context).width);

    return Stack(
      // Fill the body like the page did before, so overlays sit at the
      // screen edges even when the content is short.
      fit: StackFit.expand,
      children: [
        widget.child,

        // Reload flash.
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _flash,
              builder: (context, _) {
                final t = _flash.value;
                // Quick rise, slower fade.
                final opacity = t < 0.25 ? t / 0.25 : 1 - (t - 0.25) / 0.75;
                return ColoredBox(
                  color: Colors.white.withValues(
                    alpha: _flash.isAnimating ? opacity * _flashStrength : 0,
                  ),
                );
              },
            ),
          ),
        ),

        // Inspect banner, above the toolbar so it never covers the header.
        Positioned(
          bottom: 66,
          left: 12,
          right: 12,
          child: SafeArea(
            top: false,
            child: AnimatedSlide(
              offset: inspecting ? Offset.zero : const Offset(0, 0.6),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: AnimatedOpacity(
                opacity: inspecting ? 1 : 0,
                duration: const Duration(milliseconds: 180),
                child: IgnorePointer(
                  ignoring: !inspecting,
                  child: Center(
                    child: _InspectBanner(
                      isArabic: isArabic,
                      onClose: () =>
                          context.read<DevModeProvider>().stopInspecting(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        // Terminal toast (moves up while the inspect banner is showing).
        AnimatedPositioned(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          left: 12,
          right: 12,
          bottom: inspecting ? 124 : 68,
          child: SafeArea(
            top: false,
            child: IgnorePointer(
              child: AnimatedSlide(
                offset: _toastVisible ? Offset.zero : const Offset(0, 0.4),
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: _toastVisible ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: Center(
                    child: _TerminalToast(
                      lines: _report.take(_shownLines).toList(),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        // Toolbar.
        // On phones it sits at the start side: the ask field's Send button is
        // at the end side, and the bar must never cover it.
        PositionedDirectional(
          start: compact ? 12 : null,
          end: compact ? null : MivoSpace.s6,
          bottom: 12,
          child: SafeArea(
            top: false,
            child: _DevToolbar(
              inspecting: inspecting,
              onReload: _hotReload,
              onInspect: _toggleInspect,
            ),
          ),
        ),
      ],
    );
  }
}

class _DevToolbar extends StatelessWidget {
  const _DevToolbar({
    required this.inspecting,
    required this.onReload,
    required this.onInspect,
  });

  final bool inspecting;
  final VoidCallback onReload;
  final VoidCallback onInspect;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    // Key hints only where there's likely a keyboard, and room for them.
    final showKeys = !MivoLayout.isCompact(MediaQuery.sizeOf(context).width);

    return Directionality(
      textDirection: TextDirection.ltr, // It's code, on both pages.
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: MivoRadius.mdAll,
          border: Border.all(color: c.line),
          boxShadow: MivoShadow.float(Theme.of(context).brightness),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ToolButton(
                  icon: Icons.bolt_rounded,
                  iconColor: c.accentInk,
                  label: 'Hot reload',
                  shortcut: showKeys ? 'r' : null,
                  tooltip: 'Hot reload (r) · Hot restart (R)',
                  onTap: onReload,
                ),
                Container(
                  width: 1,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  color: c.line,
                ),
                _ToolButton(
                  icon: Icons.filter_center_focus_rounded,
                  iconColor: c.code,
                  label: 'Inspect',
                  shortcut: showKeys ? 'i' : null,
                  tooltip: 'Inspect widgets (i)',
                  active: inspecting,
                  onTap: onInspect,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolButton extends StatelessWidget {
  const _ToolButton({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.tooltip,
    required this.onTap,
    this.shortcut,
    this.active = false,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String tooltip;
  final String? shortcut;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        toggled: active,
        child: InkWell(
          onTap: onTap,
          borderRadius: MivoRadius.smAll,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: MivoSpace.s3),
            decoration: BoxDecoration(
              borderRadius: MivoRadius.smAll,
              color: active ? c.accentWash : Colors.transparent,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: MivoSpace.s2),
                Text(
                  label,
                  style: MivoText.code.copyWith(fontSize: 13, color: c.ink),
                ),
                if (shortcut != null) ...[
                  const SizedBox(width: MivoSpace.s2),
                  ExcludeSemantics(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      decoration: BoxDecoration(
                        borderRadius: MivoRadius.xsAll,
                        border: Border.all(color: c.line),
                      ),
                      child: Text(
                        shortcut!,
                        style: MivoText.code.copyWith(
                          fontSize: 11,
                          height: 16 / 11,
                          color: c.inkMuted,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Two lines that look like `flutter run`'s output.
class _TerminalToast extends StatelessWidget {
  const _TerminalToast({required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    return Container(
      constraints: const BoxConstraints(maxWidth: 560),
      padding: const EdgeInsets.symmetric(
        horizontal: MivoSpace.s4,
        vertical: MivoSpace.s3,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: MivoRadius.mdAll,
        border: Border.all(color: c.line),
        boxShadow: MivoShadow.float(Theme.of(context).brightness),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: MivoSpace.s1,
        children: [
          for (final (i, line) in lines.indexed)
            Text(
              line,
              textDirection: TextDirection.ltr,
              style: MivoText.code.copyWith(
                fontSize: 12,
                height: 1.5,
                color: i == 0 ? c.inkMuted : c.ink,
              ),
            ),
        ],
      ),
    );
  }
}

class _InspectBanner extends StatelessWidget {
  const _InspectBanner({required this.isArabic, required this.onClose});

  final bool isArabic;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    return Material(
      color: c.code,
      borderRadius: MivoRadius.smAll,
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: MivoSpace.s4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                isArabic
                    ? 'دوس على أي جزء تشوفه معمول إزاي'
                    : 'Tap any part to see how it’s built',
                style: MivoText.small.copyWith(
                  fontWeight: FontWeight.w500,
                  color: c.ground,
                ),
              ),
            ),
            IconButton(
              tooltip: 'Exit inspect mode (Esc)',
              icon: Icon(Icons.close_rounded, size: 18, color: c.ground),
              onPressed: onClose,
            ),
          ],
        ),
      ),
    );
  }
}
