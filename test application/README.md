# Wordiva

**Wordiva** is an English vocabulary and communication learning app built with Flutter.

## 1. Name of the App

**Wordiva** – English Vocabulary and Communication Learning App

## 2. Description

Wordiva helps learners improve their English vocabulary, pronunciation, and communication skills. Users can search for any English word, read clear meanings and example sentences, listen to pronunciation audio, save favourite words, and practice what they have learned through topic-based quizzes and communication exercises.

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
- Revisit saved and recently searched words anytime

## 5. Technical Flow

```mermaid
flowchart LR
    A["Login / Signup<br/>(Firebase Authentication, optional)"] --> B["Home Dashboard"]
    B --> C["Dictionary API Search"]
    C --> D["Display Word Details<br/>Meanings, Pronunciation, Examples"]
    D --> E["Vocabulary Learning"]
    E --> F["Quiz"]
    F --> G["Communication Practice"]
    G --> H["Favourites"]
    H --> I[("Local Storage<br/>Hive / SQLite")]
    I -.-> B
    I -.-> H
```

**Flow summary:** Login/Signup → Home Dashboard → Dictionary API Search → Display Word Details → Vocabulary Learning → Quiz → Communication Practice → Favourites → Local Storage.

Saved words, recent searches, and cached word details are stored locally on the device so learners can revisit them even when offline.

## Technologies

| Technology | Use in Wordiva |
|---|---|
| **Flutter** | Cross-platform mobile UI for Android and Web |
| **Dart** | Application programming language |
| **Material 3** | Modern theme with light and dark mode, `NavigationBar`, and cards |
| **Dictionary API** | Fetches word definitions, phonetics, audio, and examples (`api.dictionaryapi.dev`) |
| **Firebase Authentication** | Optional Login/Signup; not implemented in the current build |
| **Hive / SQLite** | Local storage options for favourites and offline word data; the current build uses `shared_preferences` with a local word cache |

The app also uses `http` for API requests and `audioplayers` for pronunciation playback.

## Getting Started

```powershell
cd Source-Code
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
