# Mivo — an AI CV

My personal site. Instead of sending a CV, I send a link: visitors ask Mivo, my AI assistant, about my work, in English or Arabic.

**Live:** https://mahmoudreda0o0.github.io/personal_website_v2/

Press `r` on the site for a "hot reload" (dark ↔ light) and `i` to inspect any part and jump to its source.

## How it works

One Flutter codebase, two apps:

- **Web:** the public site. It shows right away with built-in content and fills in the rest from Supabase.
- **Mobile:** a private admin app, behind sign-in, for personal links and visitors' questions.

| Part | Built with |
|---|---|
| Answers | A Supabase Edge Function (`ask_mivo_v2`) that prompts Gemini with my CV |
| Personal links (`?c=code`) | A Postgres function that returns one greeting per code, so links can't be listed |
| State | Provider |
| Design system | `MivoColors` (a `ThemeExtension`), `MivoText` and tokens, dark and light |

## Code

```
lib/
  core/design/     design tokens and theme
  core/widgets/    components: button, chip, ask field, message, tabs
  website/         the public site
    sections/      header, intro, ask, work, play, footer
    games/         tic tac toe (minimax) and Simon Says
    dev_tools/     hot reload and the inspector
    site_copy.dart     every string, in English and Arabic
    site_content.dart  projects, CV link, photo
  feature/         admin app, providers, Supabase
test/              contrast, components, and the whole page at 5 widths in both languages
```

## Run it

```
flutter pub get
flutter run -d chrome
flutter test
```

Every push to `main` is built and published to the `gh-pages` branch by GitHub Actions. Other branches run analyze, tests and a web build.
