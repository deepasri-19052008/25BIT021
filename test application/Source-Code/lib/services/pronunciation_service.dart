import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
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
  Future<void>? _ttsInit;
  Future<bool>? _speechInit;
  void Function(SpeechRecognitionError)? _onSpeechError;
  void Function(String)? _onSpeechStatus;

  Future<bool> _ensureTts() async {
    try {
      _ttsInit ??= () async {
        await _tts.setLanguage('en-US');
        await _tts.setSpeechRate(0.86);
        await _tts.setVolume(1.0);
        await _tts.setPitch(1.0);
      }();
      await _ttsInit;
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> speak(String text, {double rate = 0.86}) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    if (!await _ensureTts()) return;
    try {
      await _tts.stop();
      await _tts.setSpeechRate(rate);
      await _tts.speak(clean);
    } catch (_) {}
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
      try {
        final player = AudioPlayer();
        player.onPlayerComplete.first.then((_) => player.dispose());
        await player.play(UrlSource(url));
        return true;
      } catch (_) {}
    }
    await speak(fallbackText);
    return true;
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
