# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [ee65f15] - 2026-12-29 18:11:01 IST

- **Progression**: `b3568ec` --> `ee65f15`
- **Old Commit Hash**: `b3568ec`
- **New Commit Hash**: `ee65f15`
- **Timestamp (IST)**: `2026-12-29 18:11:01 IST`
- **Commit Message**: `docs: add professional Wordiva README`

### Progression Summary
Replaced the generic Flutter starter README at the repository root with a professional 5-section Wordiva document.
Documented the app name, description, end users, learning outcomes, and the full technical flow from Login/Signup to Local Storage with a Mermaid flowchart.
Listed Flutter, Dart, Material 3, Dictionary API, Firebase Authentication (not implemented), and Hive/SQLite (not used; shared_preferences and offline JSON shards are used).
No application code was modified.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-29__18-00-31.log is the newest session log and records `commit_`, `push_the_files`, and a short Search-window keystroke.
It matches staging only README.md for commit ee65f15 and requesting the push.
The log file itself was left uncommitted by request; no root-path keylogger directory exists because setup/ is the single keylogger home.

---

## [e27adb3] - 2026-12-29 18:02:24 IST

- **Progression**: `8646768` --> `e27adb3`
- **Old Commit Hash**: `8646768`
- **New Commit Hash**: `e27adb3`
- **Timestamp (IST)**: `2026-12-29 18:02:24 IST`
- **Commit Message**: `feat: upload Wordiva app and keylogger`

### Progression Summary
Flattened the nested `test application/` repository into the root tree so all app files are stored inline instead of as a submodule gitlink.
Added the Wordiva Flutter app, offline dictionary shards, branding assets, tests, README, 51 MB release APK, and the complete Windows keylogger including scripts, binary, and session logs.
Excluded build junk and `android/local.properties`; `flutter analyze` reported no issues and `flutter test` passed all 6 tests.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-29__17-41-48.log records git init, staging, the initial local commit, branch rename to main, remote setup, and the push attempts.
It also captures the follow-up request to push all files including the keylogger inside the wr folder.
The newer 2026-12-29__18-00-31.log is empty; no root-path keylogger directory exists because setup/ is the single keylogger home.

---
