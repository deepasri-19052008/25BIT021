import 'dart:math';

import '../models/word_entry.dart';
import 'curated_vocabulary.dart';
import 'learning_topics.dart';
import 'quiz_bank.dart';

class FillBlankQuestion {
  const FillBlankQuestion({
    required this.word,
    required this.sentence,
    required this.answer,
    required this.options,
    required this.explanation,
    this.phonetic,
    this.topic,
  });

  final String word;
  final String sentence;
  final String answer;
  final List<String> options;
  final String explanation;
  final String? phonetic;
  final String? topic;

  int get correctIndex => options.indexOf(answer);
}

class MatchPair {
  const MatchPair({
    required this.word,
    required this.meaning,
    this.phonetic,
    this.example,
  });

  final String word;
  final String meaning;
  final String? phonetic;
  final String? example;
}

List<WordEntry> wordsForTopic(String? topic) {
  if (topic == null || topic == 'All topics') {
    return curatedVocabulary.values.toList();
  }
  final learningTopic = learningTopics
      .where((item) => item.title == topic)
      .firstOrNull;
  if (learningTopic == null) return curatedVocabulary.values.toList();
  return learningTopic.words
      .map((word) => curatedVocabulary[word.toLowerCase()])
      .whereType<WordEntry>()
      .toList();
}

List<WordEntry> poolFor({
  String? topic,
  List<WordEntry>? extraWords,
}) {
  final pool = <String, WordEntry>{
    for (final entry in wordsForTopic(topic)) entry.word.toLowerCase(): entry,
  };
  for (final entry in extraWords ?? const <WordEntry>[]) {
    if (entry.meanings.isNotEmpty) {
      pool.putIfAbsent(entry.word.toLowerCase(), () => entry);
    }
  }
  if (pool.length < 6) {
    for (final entry in curatedVocabulary.entries) {
      pool.putIfAbsent(entry.key, () => entry.value);
    }
  }
  return pool.values.toList();
}

String _shortMeaning(WordEntry entry) {
  final raw = entry.effectiveSimpleExplanation.trim();
  final withoutPrefix = raw
      .replaceFirst(RegExp(r'^As a[n]? \w+, "?"?[^"]*"? means:\s*', caseSensitive: false), '')
      .trim();
  final text = withoutPrefix.isEmpty ? raw : withoutPrefix;
  if (text.length <= 96) return text;
  final cut = text.substring(0, 96);
  final lastSpace = cut.lastIndexOf(' ');
  return '${lastSpace > 50 ? cut.substring(0, lastSpace) : cut}…';
}

String _sentenceWithBlank(WordEntry entry) {
  for (final meaning in entry.meanings) {
    for (final definition in meaning.definitions) {
      final example = definition.example?.trim();
      if (example == null || example.isEmpty) continue;
      final variants = <String>{
        entry.word.toLowerCase(),
        '${entry.word.toLowerCase()}s',
        '${entry.word.toLowerCase()}es',
        '${entry.word.toLowerCase()}ed',
        '${entry.word.toLowerCase()}ing',
      };
      for (final variant in variants) {
        final pattern = RegExp(
          r'\b' + RegExp.escape(variant) + r'\b',
          caseSensitive: false,
        );
        if (pattern.hasMatch(example)) {
          return example.replaceFirstMapped(
            pattern,
            (_) => '____',
          );
        }
      }
    }
  }
  final meaning = _shortMeaning(entry);
  return 'The word "____" means: $meaning';
}

List<FillBlankQuestion> buildFillBlankQuestions({
  String? topic,
  List<WordEntry>? extraWords,
  int count = 8,
  int? seed,
}) {
  final random = Random(seed ?? DateTime.now().millisecondsSinceEpoch);
  final pool = poolFor(topic: topic, extraWords: extraWords);
  if (pool.length < 4) return const [];
  final candidates = List<WordEntry>.from(pool)..shuffle(random);
  final questions = <FillBlankQuestion>[];

  for (final entry in candidates) {
    if (questions.length >= count) break;
    final sentence = _sentenceWithBlank(entry);
    if (!sentence.contains('____')) continue;
    final distractors = pool
        .where(
          (other) =>
              other.word.toLowerCase() != entry.word.toLowerCase() &&
              !sentence.toLowerCase().contains(other.word.toLowerCase()),
        )
        .toList()
      ..shuffle(random);
    final options = <String>{
      entry.word.toLowerCase(),
      ...distractors.take(3).map((item) => item.word.toLowerCase()),
    }.toList()
      ..shuffle(random);
    if (options.length < 4) continue;
    questions.add(
      FillBlankQuestion(
        word: entry.word.toLowerCase(),
        sentence: sentence,
        answer: entry.word.toLowerCase(),
        options: options,
        explanation: _shortMeaning(entry),
        phonetic: entry.phonetic,
        topic: topic,
      ),
    );
  }
  return questions;
}

List<MatchPair> buildMatchPairs({
  String? topic,
  List<WordEntry>? extraWords,
  int count = 6,
  int? seed,
}) {
  final random = Random(seed ?? DateTime.now().millisecondsSinceEpoch);
  final pool = poolFor(topic: topic, extraWords: extraWords);
  final candidates = List<WordEntry>.from(pool)..shuffle(random);
  final pairs = <MatchPair>[];
  final usedMeanings = <String>{};

  for (final entry in candidates) {
    if (pairs.length >= count) break;
    final meaning = _shortMeaning(entry);
    if (meaning.length < 8 || !usedMeanings.add(meaning.toLowerCase())) {
      continue;
    }
    String? example;
    for (final m in entry.meanings) {
      for (final d in m.definitions) {
        if (d.example != null && d.example!.isNotEmpty) {
          example = d.example;
          break;
        }
      }
      if (example != null) break;
    }
    pairs.add(
      MatchPair(
        word: entry.word.toLowerCase(),
        meaning: meaning,
        phonetic: entry.phonetic,
        example: example,
      ),
    );
  }
  return pairs;
}

List<QuizQuestion> buildSavedWordsQuiz(List<WordEntry> entries, {int count = 8}) {
  if (entries.length < 4) return const [];
  final random = Random();
  final pool = poolFor(extraWords: entries);
  final candidates = List<WordEntry>.from(entries)..shuffle(random);
  final questions = <QuizQuestion>[];

  for (final entry in candidates) {
    if (questions.length >= count) break;
    final correct = _shortMeaning(entry);
    final distractors = pool
        .where(
          (other) =>
              other.word.toLowerCase() != entry.word.toLowerCase() &&
              _shortMeaning(other).toLowerCase() != correct.toLowerCase(),
        )
        .toList()
      ..shuffle(random);
    final options = <String>{
      correct,
      ...distractors.take(3).map(_shortMeaning),
    }.toList();
    if (options.length < 4) continue;
    final seedValue = entry.word.codeUnits.fold<int>(0, (a, b) => a + b);
    final target = seedValue % 4;
    final chosen = options.removeLast();
    options.insert(target, chosen);
    String? example;
    for (final m in entry.meanings) {
      for (final d in m.definitions) {
        if (d.example != null && d.example!.isNotEmpty) {
          example = d.example;
          break;
        }
      }
      if (example != null) break;
    }
    questions.add(
      QuizQuestion(
        word: entry.word.toLowerCase(),
        partOfSpeech: entry.partsOfSpeech.firstOrNull ?? 'word',
        correctAnswer: correct,
        options: List.unmodifiable(options),
        example: example ?? 'Try using "${entry.word}" in your own sentence.',
        phonetic: entry.phonetic,
        topic: 'My saved words',
      ),
    );
  }
  return questions;
}
