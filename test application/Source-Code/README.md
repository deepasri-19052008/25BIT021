# Wordiva

Wordiva is an offline-first Flutter application for learning everyday English words and using them confidently in real conversations. It combines a daily-word dashboard, dictionary search, topic-based 8-question quizzes, guided communication practice, and saved-word review in a responsive Material 3 interface for mobile and desktop.

## Features

- **Dashboard**: daily featured word, learning streak and progress counters, topic shortcuts, quick word lookup, and profile sign-out.
- **Dictionary search**: live lookup via the Free Dictionary API with automatic fallback to a bundled offline dictionary; shows pronunciation, audio playback (when available), definitions, examples, synonyms/antonyms, and tap-to-follow related words.
- **Offline-first data**: sharded local dictionary under `assets/data/dict/`, curated vocabulary, recent searches, favourites, cached entries, and profile state persisted with `shared_preferences`.
- **Learn & quizzes**: 8 topic collections plus a Mixed Challenge; each quiz presents 8 questions with immediate scoring, progress indicators, and an answer review screen.
- **Communication practice**: interactive scenario prompts with model phrases and self-paced practice completion tracking.
- **Saved words**: revisit favourites and recent lookups, toggle favourites, and clear history.
- **Local accounts**: responsive login/sign-up/guest flow with password-strength feedback and profile persistence on device. Accounts are local to the browser/device and are not backed by a remote authentication service.
- **Theming**: Material 3 light and dark themes with a persisted theme preference; responsive layouts adapt to phone, tablet, and desktop widths.

## Project layout

```text
Source-Code/
  assets/
    icon/               # Wordiva logo and app icon
    data/dict/          # Sharded offline dictionary JSON + NOTICE.txt
  lib/
    main.dart           # Bootstrap, auth gating, 5-tab navigation, theme
    data/               # Local stores, offline dictionary, quiz bank, topics, scenarios
    models/             # WordEntry, UserProfile
    screens/            # Home, Search, Learn, Practice, Saved, and auth/
    services/           # DictionaryService (API + cache + offline fallback)
    widgets/            # WordivaBrandMark, WordDetailCard
  test/                 # Widget and unit tests
```

## Requirements

- Flutter `3.50.3` / Dart `3.14.3` (or a compatible recent 3.x SDK)
- Dependencies: `material_ui`, `http`, `shared_preferences`, `audioplayers`

## Getting started

Run all Flutter commands from `Source-Code/`:

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
```

Other useful commands:

```powershell
flutter run                        # Connected Android device or emulator
flutter analyze                    # Static analysis
flutter test                       # Unit and widget tests
flutter build apk --release
flutter build appbundle --release
```

## Offline dictionary

`DictionaryService` first checks the local cache and bundled dictionary shards, then queries:

```text
https://api.dictionaryapi.dev/api/v2/entries/en/<word>
```

Successful API responses are cached on device. When offline, Wordiva falls back to cached entries and the bundled `assets/data/dict/` shards; unknown words produce a distinct "not found" state rather than being reported as a network error. Dictionary attribution is included in `assets/data/dict/NOTICE.txt`.

## Branding assets

The Wordiva logo and app icon are bundled at `assets/icon/logo.png.png` and `assets/icon/app_icon.png` and mirrored under `web/` and `android/app/src/main/res/mipmap-*/` for web and Android launchers. Shared branding widgets live in `lib/widgets/wordiva_brand.dart`.

## Verification

```powershell
flutter analyze
flutter test
```

Tests cover API/cache/offline lookup behaviour, `WordEntry` parsing and serialization, and end-to-end widget flows including home quick search, synonym navigation, search clearing, and app-bar search.

## Workflow notes

Repository-level rules and checkpoint procedures live in the parent folder's `PROMPT.md` and `setup/AGENTS.md`. Do not commit `android/local.properties` or any secrets, and do not commit without explicit approval.
