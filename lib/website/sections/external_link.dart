import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/website/open_link.dart';

/// "GitHub ↗": a link that leaves the page.
class ExternalLink extends StatelessWidget {
  const ExternalLink({super.key, required this.label, required this.url});

  final String label;
  final String url;

  @override
  Widget build(BuildContext context) {
    final c = context.mivoColors;
    return Semantics(
      link: true,
      child: TextButton(
        onPressed: () => openLink(url),
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          minimumSize: const WidgetStatePropertyAll(
            Size(0, MivoLayout.tapTarget),
          ),
          textStyle: const WidgetStatePropertyAll(MivoText.code),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.hovered) ? c.accentInk : c.ink,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: [
            Text(label),
            const SizedBox(width: 6),
            Icon(Icons.north_east_rounded, size: 14, color: c.inkMuted),
          ],
        ),
      ),
    );
  }
}
