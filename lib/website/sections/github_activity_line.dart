import 'package:flutter/material.dart';
import 'package:mivo/core/design/mivo_colors.dart';
import 'package:mivo/core/design/mivo_text.dart';
import 'package:mivo/core/design/mivo_tokens.dart';
import 'package:mivo/feature/github_data/github_activity.dart';
import 'package:mivo/website/open_link.dart';
import 'package:mivo/website/site_copy.dart';

/// "● Pushed to personal_website_v2 · 2h ago" at the end of the intro.
/// Shows only if the latest public push is at most 3 days old; otherwise
/// (or if GitHub can't be reached) nothing is shown at all.
class GitHubActivityLine extends StatefulWidget {
  const GitHubActivityLine({super.key});

  @override
  State<GitHubActivityLine> createState() => _GitHubActivityLineState();
}

class _GitHubActivityLineState extends State<GitHubActivityLine>
    with SingleTickerProviderStateMixin {
  GitHubPush? _push;

  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    GitHubActivity.latestPush().then((push) {
      if (!mounted || push == null || !push.isRecent()) return;
      setState(() => _push = push);
      if (!MediaQuery.disableAnimationsOf(context)) {
        _pulse.repeat(reverse: true);
      } else {
        _pulse.value = 1;
      }
    });
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final push = _push;
    if (push == null) return const SizedBox.shrink();

    final c = context.mivoColors;
    final arabic = SiteLanguage.of(context).isArabic;
    final ago = GitHubActivity.timeAgo(push.pushedAt, arabic: arabic);
    final text = arabic
        ? 'رفع كود على ${push.repo} · $ago'
        : 'Pushed to ${push.repo} · $ago';

    return Padding(
      padding: const EdgeInsets.only(top: MivoSpace.s4),
      child: Semantics(
        link: true,
        child: InkWell(
          onTap: () => openLink(push.repoUrl),
          borderRadius: MivoRadius.xsAll,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: MivoSpace.s1),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FadeTransition(
                  opacity: Tween<double>(begin: 0.45, end: 1).animate(_pulse),
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: c.success,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                const SizedBox(width: MivoSpace.s2),
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: MivoText.small.copyWith(color: c.inkMuted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
