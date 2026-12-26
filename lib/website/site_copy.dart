import 'package:flutter/widgets.dart';

/// Every string the website shows, in English and Arabic.
///
/// Read it with `SiteLanguage.of(context)`. Section labels (`// ASK MIVO`),
/// speaker names and code stay in English on both pages: they read as code.
@immutable
class SiteCopy {
  const SiteCopy({
    required this.lang,
    required this.languageButton,
    required this.languageButtonHint,
    required this.navAsk,
    required this.navWork,
    required this.navPlay,
    required this.city,
    required this.intro,
    required this.askCta,
    required this.downloadCv,
    required this.mivoCaption,
    required this.mivoAlt,
    required this.askTitle,
    required this.askHelp,
    required this.askHint,
    required this.askFieldLabel,
    required this.askSend,
    required this.thinking,
    required this.errorLabel,
    required this.errorText,
    required this.errorTextContact,
    required this.retry,
    required this.workTitle,
    required this.askAboutIt,
    required this.inProgress,
    required this.loadingWork,
    required this.playTitle,
    required this.games,
    required this.difficulty,
    required this.ticTacToe,
    required this.simonSays,
    required this.easy,
    required this.medium,
    required this.hard,
    required this.secret,
    required this.yourTurnX,
    required this.mivoThinks,
    required this.youWin,
    required this.mivoWins,
    required this.draw,
    required this.easyHint,
    required this.mediumHint,
    required this.hardHint,
    required this.scoreYou,
    required this.scoreDraws,
    required this.scoreMivo,
    required this.restart,
    required this.resetScore,
    required this.simonHelp,
    required this.locked,
    required this.rounds,
    required this.round,
    required this.watch,
    required this.yourTurn,
    required this.levels,
    required this.levelComplete,
    required this.secretUnlocked,
    required this.nextLevel,
    required this.gameOver,
    required this.retryLevel,
    required this.mastered,
    required this.masteredText,
    required this.builtWith,
    required this.sourceOnGitHub,
  });

  /// 'en' or 'ar'.
  final String lang;
  bool get isArabic => lang == 'ar';

  // Header
  final String languageButton, languageButtonHint;
  final String navAsk, navWork, navPlay;

  // Intro
  final String city, intro, askCta, downloadCv, mivoCaption, mivoAlt;

  // Ask
  final String askTitle, askHelp, askHint, askFieldLabel, askSend;
  final String thinking, errorLabel, errorText, errorTextContact, retry;

  // Work
  final String workTitle, askAboutIt, inProgress, loadingWork;

  // Games
  final String playTitle, games, difficulty, ticTacToe, simonSays;
  final String easy, medium, hard, secret;
  final String yourTurnX, mivoThinks, youWin, mivoWins, draw;
  final String easyHint, mediumHint, hardHint;
  final String scoreYou, scoreDraws, scoreMivo, restart, resetScore;
  final String simonHelp, locked, rounds, round, watch, yourTurn, levels;
  final String levelComplete, secretUnlocked, nextLevel;
  final String gameOver, retryLevel, mastered, masteredText;

  // Footer
  final String builtWith, sourceOnGitHub;

  String greeting(String name) => isArabic ? 'أهلًا $name' : 'Hi $name';

  /// The question a project's "Ask about it" button sends to Mivo.
  String askAbout(String project) =>
      isArabic ? 'احكيلي عن مشروع $project' : 'Tell me about $project';

  static SiteCopy forLang(String lang) => lang == 'ar' ? ar : en;

  static const SiteCopy en = SiteCopy(
    lang: 'en',
    languageButton: 'ع',
    languageButtonHint: 'العربية',
    navAsk: 'Ask',
    navWork: 'Work',
    navPlay: 'Play',
    city: 'Mansoura, Egypt',
    intro:
        'Flutter developer at Excellent Protection. I build Arabic-first '
        'Android and iOS apps, and I trained Mivo on my CV so you can ask '
        'instead of read.',
    askCta: 'Ask Mivo about me',
    downloadCv: 'Download CV',
    mivoCaption: 'my assistant, trained on my CV',
    mivoAlt: "Mivo, Mahmoud's AI assistant",
    askTitle: 'Ask about my work',
    askHelp: 'Mivo answers from my CV, in English or Arabic.',
    askHint: 'e.g. Which apps has he shipped?',
    askFieldLabel: 'Ask Mivo about Mahmoud',
    askSend: 'Send question',
    thinking: 'Mivo is thinking',
    errorLabel: 'Error:',
    errorText: "I couldn't answer just now. Try again in a few seconds.",
    errorTextContact:
        "I couldn't answer just now. Try again in a few seconds, or reach "
        'Mahmoud directly.',
    retry: 'Try again',
    workTitle: "Things I've built",
    askAboutIt: 'Ask about it',
    inProgress: 'in progress',
    loadingWork: 'Loading projects',
    playTitle: 'Bored? Play against my AI.',
    games: 'Games',
    difficulty: 'Difficulty',
    ticTacToe: 'Tic Tac Toe',
    simonSays: 'Simon Says',
    easy: 'Easy',
    medium: 'Medium',
    hard: 'Hard',
    secret: 'Secret',
    yourTurnX: "Your turn. You're X.",
    mivoThinks: 'Mivo is thinking…',
    youWin: 'You win.',
    mivoWins: 'Mivo wins this one.',
    draw: "It's a draw.",
    easyHint: 'On easy, Mivo plays at random.',
    mediumHint: 'On medium, Mivo finds the best move about 70% of the time.',
    hardHint: 'On hard, Mivo never loses.',
    scoreYou: 'you',
    scoreDraws: 'draws',
    scoreMivo: 'mivo',
    restart: 'Restart',
    resetScore: 'Reset score',
    simonHelp: 'Watch the pads light up, then repeat the sequence.',
    locked: 'Locked',
    rounds: 'rounds',
    round: 'round',
    watch: 'Watch the sequence…',
    yourTurn: 'Your turn.',
    levels: 'Levels',
    levelComplete: 'Level complete.',
    secretUnlocked: 'You unlocked the secret level.',
    nextLevel: 'Next:',
    gameOver: 'Wrong pad.',
    retryLevel: 'Retry level',
    mastered: 'You finished every level.',
    masteredText: 'Not many people get this far.',
    builtWith: 'Built with Flutter Web and Supabase.',
    sourceOnGitHub: 'Source on GitHub',
  );

  static const SiteCopy ar = SiteCopy(
    lang: 'ar',
    languageButton: 'EN',
    languageButtonHint: 'English',
    navAsk: 'اسأل',
    navWork: 'الأعمال',
    navPlay: 'العب',
    city: 'Mansoura, Egypt',
    intro:
        'مطوّر Flutter في Excellent Protection. أبني تطبيقات أندرويد وآيفون '
        'عربية، ودرّبت ميفو على سيرتي الذاتية لتسأله بدل أن تقرأها.',
    askCta: 'اسأل ميفو عني',
    downloadCv: 'تحميل السيرة الذاتية',
    mivoCaption: 'مساعدي، درّبته على سيرتي الذاتية',
    mivoAlt: 'ميفو، مساعد محمود الذكي',
    askTitle: 'اسأل عن أعمالي',
    askHelp: 'ميفو يجيب من سيرتي الذاتية، بالعربي أو بالإنجليزي.',
    askHint: 'مثلًا: ما التطبيقات التي نشرها؟',
    askFieldLabel: 'اسأل ميفو عن محمود',
    askSend: 'إرسال السؤال',
    thinking: 'ميفو يفكّر',
    errorLabel: 'خطأ:',
    errorText: 'لم أستطع الرد الآن. جرّب مرة أخرى بعد ثوانٍ.',
    errorTextContact:
        'لم أستطع الرد الآن. جرّب مرة أخرى بعد ثوانٍ، أو تواصل مع محمود '
        'مباشرة.',
    retry: 'حاول مرة أخرى',
    workTitle: 'أعمال بنيتها',
    askAboutIt: 'اسأل عنه',
    inProgress: 'قيد التنفيذ',
    loadingWork: 'المشاريع بتحمّل',
    playTitle: 'زهقت؟ العب ضد ميفو.',
    games: 'الألعاب',
    difficulty: 'الصعوبة',
    ticTacToe: 'إكس أو',
    simonSays: 'سايمون',
    easy: 'سهل',
    medium: 'متوسط',
    hard: 'صعب',
    secret: 'سري',
    yourTurnX: 'دورك. أنت X.',
    mivoThinks: 'ميفو يفكّر…',
    youWin: 'فزت.',
    mivoWins: 'ميفو كسب هذه الجولة.',
    draw: 'تعادل.',
    easyHint: 'في السهل، ميفو يلعب عشوائيًا.',
    mediumHint: 'في المتوسط، ميفو يختار أفضل حركة في 70% من الوقت تقريبًا.',
    hardHint: 'في الصعب، ميفو لا يخسر أبدًا.',
    scoreYou: 'أنت',
    scoreDraws: 'تعادل',
    scoreMivo: 'ميفو',
    restart: 'ابدأ من جديد',
    resetScore: 'صفّر النتيجة',
    simonHelp: 'شاهد المربعات وهي تضيء، ثم كرّر الترتيب.',
    locked: 'مقفول',
    rounds: 'جولات',
    round: 'جولة',
    watch: 'شاهد الترتيب…',
    yourTurn: 'دورك.',
    levels: 'المستويات',
    levelComplete: 'أنهيت المستوى.',
    secretUnlocked: 'فتحت المستوى السري.',
    nextLevel: 'التالي:',
    gameOver: 'مربع خطأ.',
    retryLevel: 'أعد المستوى',
    mastered: 'أنهيت كل المستويات.',
    masteredText: 'قليلون من يصلون إلى هنا.',
    builtWith: 'مبني بـ Flutter Web و Supabase.',
    sourceOnGitHub: 'الكود على GitHub',
  );
}

/// Gives everything below it the page's strings and reading direction.
class SiteLanguage extends StatelessWidget {
  const SiteLanguage({super.key, required this.lang, required this.child});

  final String lang;
  final Widget child;

  /// English when used outside a [SiteLanguage] (a widget test, say).
  static SiteCopy of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SiteCopyScope>()?.copy ??
      SiteCopy.en;

  @override
  Widget build(BuildContext context) {
    final copy = SiteCopy.forLang(lang);
    return _SiteCopyScope(
      copy: copy,
      child: Directionality(
        textDirection: copy.isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: child,
      ),
    );
  }
}

class _SiteCopyScope extends InheritedWidget {
  const _SiteCopyScope({required this.copy, required super.child});

  final SiteCopy copy;

  @override
  bool updateShouldNotify(_SiteCopyScope old) => copy.lang != old.copy.lang;
}
