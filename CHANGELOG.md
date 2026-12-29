# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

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
