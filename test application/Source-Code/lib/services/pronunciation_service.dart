import 'dart:async';
import 'dart:io' show Platform;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_to_text.dart';

class SpeechRecognitionResult {
  const SpeechRecognitionResult({
    this.text = '',
    this.error,
    this.unavailable = false,
  });

  final String text;
  final String? error;
  final bool unavailable;

  bool get hasText => text.trim().isNotEmpty;
}

class PronunciationService {
  PronunciationService();

  static final PronunciationService instance = PronunciationService();

  final FlutterTts _tts = FlutterTts();
  final SpeechToText _speech = SpeechToText();
  Future<bool>? _ttsInit;
  Future<bool>? _speechInit;
  String? _resolvedLanguage;
  void Function(SpeechRecognitionError)? _onSpeechError;
  void Function(String)? _onSpeechStatus;

  Future<bool> _ensureTts() async {
    final inFlight = _ttsInit;
    if (inFlight != null) return inFlight;
    final future = _initTts();
    _ttsInit = future;
    final ok = await future;
    if (!ok) _ttsInit = null;
    return ok;
  }

  Future<bool> _initTts() async {
    try {
      await _tts.awaitSpeakCompletion(true);
      if (!kIsWeb && Platform.isAndroid) {
        final engine = await _tts.getDefaultEngine;
        if (engine == null) {
          debugPrint('TTS: no default engine available');
        }
      }

      final language = await _resolveEnglishLanguage();
      if (language != null) {
        _resolvedLanguage = language;
        await _tts.setLanguage(language);
      }

      await _configureVoice(language ?? _resolvedLanguage);
      await _tts.setSpeechRate(0.46);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);

      if (!kIsWeb && Platform.isIOS) {
        await _tts.setSharedInstance(true);
        await _tts.setIosAudioCategory(
          IosTextToSpeechAudioCategory.playback,
          [
            IosTextToSpeechAudioCategoryOptions.allowBluetooth,
            IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
            IosTextToSpeechAudioCategoryOptions.mixWithOthers,
            IosTextToSpeechAudioCategoryOptions.defaultToSpeaker,
          ],
          IosTextToSpeechAudioMode.defaultMode,
        );
      }

      final available = await _tts.isLanguageAvailable(language ?? 'en-US');
      if (available is bool && !available && _resolvedLanguage == null) {
        debugPrint('TTS: no English language available');
        return false;
      }
      return true;
    } catch (e) {
      debugPrint('TTS init failed: $e');
      return false;
    }
  }

  Future<String?> _resolveEnglishLanguage() async {
    const preferred = ['en-US', 'en-GB', 'en-AU', 'en-IN', 'en'];
    try {
      final languages = await _tts.getLanguages;
      final available = <String>{
        for (final lang in languages ?? const [])
          lang.toString().replaceAll('_', '-'),
      };
      for (final candidate in preferred) {
        if (available.contains(candidate)) return candidate;
      }
      for (final lang in available) {
        if (lang.toLowerCase().startsWith('en')) return lang;
      }
      for (final candidate in preferred) {
        final ok = await _tts.isLanguageAvailable(candidate);
        if (ok is bool && ok) return candidate;
      }
    } catch (_) {}
    return 'en-US';
  }

  Future<void> _configureVoice(String? language) async {
    if (language == null) return;
    try {
      final voices = await _tts.getVoices;
      if (voices is! List) return;
      final langPrefix = language.toLowerCase().split('-').first;
      Map<String, String>? best;
      for (final raw in voices) {
        if (raw is! Map) continue;
        final voice = <String, String>{
          for (final entry in raw.entries)
            entry.key.toString(): entry.value.toString(),
        };
        final name = (voice['name'] ?? '').toLowerCase();
        final locale = (voice['locale'] ?? '').replaceAll('_', '-').toLowerCase();
        if (locale.isEmpty && name.isEmpty) continue;
        final matchesLang =
            locale == language.toLowerCase() || locale.startsWith('$langPrefix-') || locale == langPrefix;
        if (!matchesLang) continue;
        best ??= voice;
        final quality = (voice['quality'] ?? '').toLowerCase();
        final notNetwork = !name.contains('network') && !name.contains('online');
        final isEnhanced = quality.contains('enhanced') ||
            quality.contains('high') ||
            name.contains('enhanced') ||
            name.contains('premium') ||
            name.contains('local');
        if (isEnhanced && notNetwork) {
          best = voice;
          break;
        }
        if (notNetwork && (best['name'] ?? '').toLowerCase().contains('network')) {
          best = voice;
        }
      }
      if (best != null && best['name'] != null && best['locale'] != null) {
        await _tts.setVoice({'name': best['name']!, 'locale': best['locale']!});
      }
    } catch (_) {}
  }

  Future<bool> speak(String text, {double rate = 0.46}) async {
    final clean = text.trim();
    if (clean.isEmpty) return false;
    if (!await _ensureTts()) return false;
    try {
      await _tts.stop();
      if (_resolvedLanguage != null) {
        await _tts.setLanguage(_resolvedLanguage!);
      }
      await _tts.setSpeechRate(rate.clamp(0.2, 0.8));
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      final result = await _tts.speak(clean);
      if (result is int) return result == 1;
      return true;
    } catch (e) {
      debugPrint('TTS speak failed: $e');
      return false;
    }
  }

  Future<void> stopSpeaking() async {
    try {
      await _tts.stop();
    } catch (_) {}
  }

  Future<bool> playPronunciation({
    String? audioUrl,
    required String fallbackText,
  }) async {
    final url = audioUrl?.trim();
    if (url != null && url.isNotEmpty) {
      final player = AudioPlayer();
      try {
        await player.setVolume(1.0);
        final completer = Completer<void>();
        final sub = player.onPlayerComplete.listen((_) {
          if (!completer.isCompleted) completer.complete();
        });
        await player.play(UrlSource(url));
        await completer.future.timeout(const Duration(seconds: 8), onTimeout: () {});
        await sub.cancel();
        await player.dispose();
        return true;
      } catch (e) {
        debugPrint('Audio playback failed, falling back to TTS: $e');
        try {
          await player.dispose();
        } catch (_) {}
      }
    }
    return speak(fallbackText);
  }

  Future<bool> initializeSpeech() async {
    _speechInit ??= _speech.initialize(
      onError: (error) => _onSpeechError?.call(error),
      onStatus: (status) => _onSpeechStatus?.call(status),
    );
    try {
      return await _speechInit ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> stopListening() async {
    try {
      await _speech.stop();
    } catch (_) {}
  }

  Future<SpeechRecognitionResult> listenOnce({
    String localeId = 'en_US',
    Duration timeout = const Duration(seconds: 12),
    void Function(String partial)? onPartial,
  }) async {
    if (!await initializeSpeech()) {
      return const SpeechRecognitionResult(
        unavailable: true,
        error:
            'Voice recognition is not available on this device. You can still practise by reading aloud.',
      );
    }
    final completer = Completer<SpeechRecognitionResult>();
    String lastPartial = '';
    Timer? timer;

    void finish(String text, [String? error]) {
      if (completer.isCompleted) return;
      timer?.cancel();
      completer.complete(
        SpeechRecognitionResult(text: text.trim(), error: error),
      );
    }

    timer = Timer(timeout, () {
      unawaited(_speech.stop());
      finish(
        lastPartial,
        lastPartial.isEmpty
            ? 'We did not hear anything. Try again and speak clearly.'
            : null,
      );
    });

    _onSpeechError = (error) => finish('', _humanizeSpeechError(error.errorMsg));
    _onSpeechStatus = (status) {
      if (status == 'done' ||
          status == 'notListening' ||
          status == 'doneNoResult') {
        finish(lastPartial);
      }
    };

    try {
      await _speech.listen(
        listenOptions: SpeechListenOptions(
          localeId: localeId,
          cancelOnError: true,
          listenMode: ListenMode.dictation,
          partialResults: true,
        ),
        onResult: (result) {
          lastPartial = result.recognizedWords;
          onPartial?.call(lastPartial);
          if (result.finalResult) finish(lastPartial);
        },
      );
    } catch (_) {
      finish('', 'Microphone could not be started. Check your permissions.');
    }
    final result = await completer.future;
    _onSpeechError = null;
    _onSpeechStatus = null;
    return result;
  }

  static String _humanizeSpeechError(String? error) {
    final text = (error ?? '').toLowerCase();
    if (text.contains('permission') || text.contains('denied')) {
      return 'Microphone permission was denied. Enable it in your device settings.';
    }
    if (text.contains('no speech') || text.contains('not recognized')) {
      return 'We could not understand that. Try speaking a little slower.';
    }
    if (text.contains('network')) {
      return 'Voice recognition needs an internet connection right now.';
    }
    return 'Voice recognition failed. Please try again.';
  }

  static List<String> normalizeWords(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r"[^a-z0-9'\s]"), ' ')
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .toList();

  static List<bool> wordMatches(String target, String spoken) {
    final expected = normalizeWords(target);
    final heard = normalizeWords(spoken);
    final remaining = List<String>.from(heard);
    return expected.map((word) {
      final index = remaining.indexOf(word);
      if (index == -1) return false;
      remaining.removeAt(index);
      return true;
    }).toList();
  }

  static double accuracy(String target, String spoken) {
    final matches = wordMatches(target, spoken);
    if (matches.isEmpty) return 0;
    return matches.where((matched) => matched).length / matches.length;
  }
}
