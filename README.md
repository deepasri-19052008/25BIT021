# Wordiva — English Vocabulary and Communication Learning App

## 1. Name of the App

**Wordiva** – English Vocabulary and Communication Learning App

## 2. Description

Wordiva is an English learning app that helps users improve their vocabulary, pronunciation, and communication skills. Users can search for any English word, read simple meanings and example sentences, listen to pronunciation audio, save favourite words, and practise what they have learned through topic-based quizzes and communication exercises.

## 3. End Users

- Students
- English beginners
- Job seekers
- Interview candidates
- Working professionals

## 4. Outcome

By using Wordiva regularly, learners will:

- Improve their English vocabulary
- Learn new words with meanings, examples, and pronunciation
- Develop communication skills through guided practice
- Build confidence through quizzes and repeated practice
- Revisit saved and recently searched words anytime, even offline

## 5. Technical Flow

```mermaid
flowchart LR
    A["Login / Signup<br/>(Local on-device accounts)"] --> B["Home Dashboard"]
    B --> C["Dictionary API Search"]
    C --> D["Display Word Details<br/>Meanings, Pronunciation, Examples"]
    D --> E["Vocabulary Learning"]
    E --> F["Quiz"]
    F --> G["Communication Practice"]
    G --> H["Favourites"]
    H --> I[("Local Storage<br/>Saved words, history, offline dictionary")]
    I -.-> B
    I -.-> H
```

**Flow summary:** Login/Signup → Home Dashboard → Dictionary API Search → Display Word Details → Vocabulary Learning → Quiz → Communication Practice → Favourites → Local Storage.

Saved words, recent searches, and cached word details are stored locally on the device so learners can revisit them even when offline.

## Technologies

| Technology | Use in Wordiva |
|---|---|
| **Flutter** | Cross-platform UI for Android, Web, and desktop |
| **Dart** | Application programming language |
| **Material 3** | Modern responsive theme with light and dark mode, navigation bar, and cards |
| **Dictionary API** | Fetches word definitions, phonetics, audio, examples, synonyms, and antonyms (`api.dictionaryapi.dev`) |
| **Firebase Authentication** | Not implemented in the current build; Login/Signup uses local on-device accounts with guest access |
| **Hive / SQLite** | Not used in the current build; local persistence uses `shared_preferences` plus bundled offline dictionary shards under `assets/data/dict/` |

The app also uses `http` for API requests and `audioplayers` for pronunciation playback.

## Getting Started

```powershell
cd "test application\Source-Code"
flutter pub get
flutter run
```

To run in Chrome:

```powershell
flutter run -d chrome --web-port=8080
```

To verify the project:

```powershell
flutter analyze
flutter test
```
