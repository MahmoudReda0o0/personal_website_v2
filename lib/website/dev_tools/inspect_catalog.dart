/// What the inspector shows for one widget on the website.
class InspectInfo {
  /// Widget class name, as written in the code.
  final String widget;

  /// Path in the repo, used for the "View source" link.
  final String file;

  final String en;
  final String ar;
  final List<String> tags;

  const InspectInfo({
    required this.widget,
    required this.file,
    required this.en,
    required this.ar,
    this.tags = const [],
  });

  String get sourceUrl =>
      'https://github.com/MahmoudReda0o0/personal_website_v2/blob/main/$file';

  String describe(String lang) => lang == 'ar' ? ar : en;
}

/// Every inspectable part of the website. Keep these in sync with the code
/// they describe.
class InspectCatalog {
  InspectCatalog._();

  static const header = InspectInfo(
    widget: 'SiteHeader',
    file: 'lib/website/sections/site_header.dart',
    en: 'The top bar. The language button swaps every string and mirrors '
        'the whole layout right-to-left. The first visit follows the '
        "browser's language.",
    ar: 'الشريط اللي فوق. زرار اللغة بيبدّل كل النصوص وبيقلب الـ layout كله '
        'من اليمين للشمال. وأول زيارة بتمشي مع لغة المتصفّح.',
    tags: ['Directionality', 'InheritedWidget'],
  );

  static const intro = InspectInfo(
    widget: 'IntroSection',
    file: 'lib/website/sections/intro_section.dart',
    en: 'Name, title and links, loaded from Supabase with built-in defaults, '
        "so the page never waits for the network. Mivo's picture follows the "
        "AI's state. The green dot is live: Mahmoud's latest public push from "
        'the GitHub API, if it happened in the last 3 days. A link like '
        '?c=k7f3q2 also adds a personal greeting, through a Postgres function '
        'that returns that one code only.',
    ar: 'الاسم والمسمّى واللينكات، جايين من Supabase وليهم قيم جاهزة في '
        'الكود، علشان الصفحة ما تستناش النت. وصورة ميفو بتمشي مع حالة الـ AI. '
        'والنقطة الخضرا لايف: آخر push عمله محمود من GitHub API لو كان في آخر '
        '3 أيام. ولينك زي ?c=k7f3q2 بيضيف ترحيب شخصي، عن طريق function في '
        'Postgres بترجّع الكود ده بس.',
    tags: ['Supabase', 'GitHub API', 'RLS', 'Provider'],
  );

  static const work = InspectInfo(
    widget: 'WorkSection',
    file: 'lib/website/sections/work_section.dart',
    en: 'Projects come from a Supabase table that I edit from my own admin '
        'app, so a new one shows here without a new build. The last list is '
        'kept in the browser and shows first on the next visit.',
    ar: 'المشاريع جاية من جدول في Supabase بعدّله من تطبيق الأدمن بتاعي، '
        'فأي مشروع جديد بيظهر هنا من غير build جديد. وآخر نسخة بتتحفظ في '
        'المتصفح وتظهر الأول في الزيارة اللي بعدها.',
    tags: ['Supabase', 'RLS', 'LayoutBuilder', 'Provider'],
  );

  static const input = InspectInfo(
    widget: 'AskField',
    file: 'lib/core/widgets/ask_field.dart',
    en: 'The question field, a component of the Mivo design system. Sending '
        'calls the ask_mivo_v2 Edge Function; the button stays off while the '
        'field is empty or Mivo is answering.',
    ar: 'خانة السؤال، component من الـ design system بتاع ميفو. لما تبعت، '
        'بتنادي Edge Function اسمها ask_mivo_v2، والزرار بيفضل مقفول لو '
        'الخانة فاضية أو ميفو بيرد.',
    tags: ['Provider', 'Edge Functions'],
  );

  static const chips = InspectInfo(
    widget: 'MivoChipWrap',
    file: 'lib/core/widgets/mivo_chip.dart',
    en: 'Ready-made questions. Before the first question they come from '
        'the suggested_questions table, in English or Arabic by browser '
        'language. After each answer, Gemini returns 2–3 follow-ups as '
        'structured JSON. Tapping one fills the field and sends it.',
    ar: 'أسئلة جاهزة. قبل أول سؤال بتيجي من جدول suggested_questions، '
        'عربي أو إنجليزي حسب لغة المتصفّح. وبعد كل رد، Gemini بيرجّع '
        '2 أو 3 أسئلة متابعة كـ JSON. ولما تدوس على واحد، بيتكتب في '
        'الخانة ويتبعت.',
    tags: ['Gemini', 'JSON schema', 'Supabase'],
  );

  static const chat = InspectInfo(
    widget: 'AskSection',
    file: 'lib/website/sections/ask_section.dart',
    en: "Question and answer. The answer comes from a Supabase Edge "
        "Function (Deno) that builds a prompt from Mahmoud's CV data and "
        'asks Gemini, falling back to another model if one is busy or out '
        'of quota.',
    ar: 'السؤال والرد. الرد جاي من Edge Function على Supabase (مكتوبة '
        'بـ Deno)، بتبني prompt من بيانات الـ CV بتاعة محمود وتسأل '
        'Gemini، ولو موديل مشغول أو الحصة بتاعته خلصت، بتجرّب موديل تاني.',
    tags: ['Edge Functions', 'Gemini', 'Deno'],
  );

  static const ticTacToe = InspectInfo(
    widget: 'TicTacToeSection',
    file: 'lib/website/games/tic_tac_toe/tic_tac_toe_section.dart',
    en: 'The AI plays with minimax. Easy plays randomly, Medium picks the '
        'best move 70% of the time, and Hard never loses.',
    ar: 'الـ AI بيلعب بخوارزمية minimax. في Easy بيلعب عشوائي، وفي Medium '
        'بيختار أحسن حركة 70% من الوقت، وفي Hard عمره ما يخسر.',
    tags: ['Minimax', 'Provider'],
  );

  static const simonSays = InspectInfo(
    widget: 'SimonSaysSection',
    file: 'lib/website/games/simon_says/simon_says_section.dart',
    en: 'Simon Says with levels you unlock as you go. A session counter '
        'cancels the old playback when you restart, so a delayed '
        'animation never touches the new round.',
    ar: 'لعبة Simon Says بمستويات بتتفتح وانت بتكسب. وفيه session counter '
        'بيلغي العرض القديم لما تبدأ من جديد، علشان أي animation متأخرة '
        'ما تبوّظش الجولة الجديدة.',
    tags: ['Provider', 'Async'],
  );
}
