class WordEntry {
  const WordEntry({
    required this.word,
    required this.phonetic,
    required this.audioUrl,
    required this.meanings,
    this.simpleExplanation,
    this.extraSynonyms = const [],
    this.extraAntonyms = const [],
    this.isOffline = false,
  });

  final String word;
  final String? phonetic;
  final String? audioUrl;
  final List<WordMeaning> meanings;
  final String? simpleExplanation;
  final List<String> extraSynonyms;
  final List<String> extraAntonyms;
  final bool isOffline;

  List<String> get partsOfSpeech => _unique(
    meanings.map((meaning) => meaning.partOfSpeech),
  );

  String get effectiveSimpleExplanation {
    final explicit = _nonEmpty(simpleExplanation);
    if (explicit != null) return explicit;
    for (final meaning in meanings) {
      if (meaning.definitions.isNotEmpty) {
        final text = meaning.definitions.first.text.trim();
        if (text.isNotEmpty) {
          return 'As a ${meaning.partOfSpeech}, "$word" means: $text';
        }
      }
    }
    return 'Explore the meanings and examples of "$word" below.';
  }

  List<String> get synonyms => _unique([
    ...extraSynonyms,
    ...meanings.expand(
      (meaning) => [
        ...meaning.synonyms,
        ...meaning.definitions.expand((definition) => definition.synonyms),
      ],
    ),
  ]);

  List<String> get antonyms => _unique([
    ...extraAntonyms,
    ...meanings.expand(
      (meaning) => [
        ...meaning.antonyms,
        ...meaning.definitions.expand((definition) => definition.antonyms),
      ],
    ),
  ]);

  WordEntry copyWith({
    String? word,
    String? phonetic,
    String? audioUrl,
    List<WordMeaning>? meanings,
    String? simpleExplanation,
    List<String>? extraSynonyms,
    List<String>? extraAntonyms,
    bool? isOffline,
  }) => WordEntry(
    word: word ?? this.word,
    phonetic: phonetic ?? this.phonetic,
    audioUrl: audioUrl ?? this.audioUrl,
    meanings: meanings ?? this.meanings,
    simpleExplanation: simpleExplanation ?? this.simpleExplanation,
    extraSynonyms: extraSynonyms ?? this.extraSynonyms,
    extraAntonyms: extraAntonyms ?? this.extraAntonyms,
    isOffline: isOffline ?? this.isOffline,
  );

  factory WordEntry.fromJson(Map<String, dynamic> json) {
    final phonetics = json['phonetics'] as List<dynamic>? ?? const [];
    String? phonetic = _nonEmpty(json['phonetic'] as String?);
    String? audioUrl;
    for (final item in phonetics) {
      if (item is! Map<String, dynamic>) continue;
      phonetic ??= _nonEmpty(item['text'] as String?);
      audioUrl ??= _normalizeAudioUrl(_nonEmpty(item['audio'] as String?));
    }

    final rawMeanings = json['meanings'] as List<dynamic>? ?? const [];
    final meanings = rawMeanings
        .whereType<Map<String, dynamic>>()
        .map(WordMeaning.fromJson)
        .toList();

    return WordEntry(
      word: json['word'] as String? ?? '',
      phonetic: phonetic,
      audioUrl: audioUrl,
      meanings: meanings,
    );
  }

  factory WordEntry.fromJsonList(List<dynamic> payload) {
    final entries = payload
        .whereType<Map<String, dynamic>>()
        .map(WordEntry.fromJson)
        .toList();
    if (entries.isEmpty) {
      throw const FormatException('Empty dictionary entry list.');
    }
    if (entries.length == 1) return entries.first;

    final primary = entries.first;
    String? phonetic = primary.phonetic;
    String? audioUrl = primary.audioUrl;
    final meanings = <WordMeaning>[];
    for (final entry in entries) {
      phonetic ??= entry.phonetic;
      audioUrl ??= entry.audioUrl;
      meanings.addAll(entry.meanings);
    }
    return WordEntry(
      word: primary.word,
      phonetic: phonetic,
      audioUrl: audioUrl,
      meanings: meanings,
    );
  }

  /// Parses compact sharded dictionary JSON generated from Wordset.
  /// Format: `{"m": [[partOfSpeech, definition, example?, synonyms?], ...]}`.
  factory WordEntry.fromCompactJson(String word, Map<String, dynamic> json) {
    final rawMeanings = json['m'] as List<dynamic>? ?? const [];
    final grouped = <String, List<WordDefinition>>{};
    for (final item in rawMeanings) {
      if (item is! List || item.length < 2) continue;
      final pos = _nonEmpty(item[0]?.toString()) ?? 'meaning';
      final defText = item[1]?.toString().trim() ?? '';
      if (defText.isEmpty) continue;
      final example = item.length > 2 ? _nonEmpty(item[2]?.toString()) : null;
      final syns = item.length > 3 && item[3] is List
          ? (item[3] as List).whereType<String>().toList()
          : const <String>[];
      grouped
          .putIfAbsent(pos, () => [])
          .add(
            WordDefinition(
              text: defText,
              example: example,
              synonyms: syns,
              antonyms: const [],
            ),
          );
    }
    final meanings = grouped.entries
        .map(
          (entry) => WordMeaning(
            partOfSpeech: entry.key,
            definitions: entry.value,
            synonyms: const [],
            antonyms: const [],
          ),
        )
        .toList();
    return WordEntry(
      word: word,
      phonetic: _nonEmpty(json['p'] as String?),
      audioUrl: null,
      meanings: meanings,
      simpleExplanation: _nonEmpty(json['s'] as String?),
      extraSynonyms: json['sy'] is List
          ? (json['sy'] as List).whereType<String>().toList()
          : const [],
      extraAntonyms: json['an'] is List
          ? (json['an'] as List).whereType<String>().toList()
          : const [],
      isOffline: true,
    );
  }

  Map<String, dynamic> toJson() => {
    'word': word,
    'phonetic': phonetic,
    'audioUrl': audioUrl,
    if (simpleExplanation != null) 'simpleExplanation': simpleExplanation,
    if (extraSynonyms.isNotEmpty) 'extraSynonyms': extraSynonyms,
    if (extraAntonyms.isNotEmpty) 'extraAntonyms': extraAntonyms,
    'meanings': meanings.map((meaning) => meaning.toJson()).toList(),
  };

  factory WordEntry.fromCacheJson(Map<String, dynamic> json) => WordEntry(
    word: json['word'] as String? ?? '',
    phonetic: json['phonetic'] as String?,
    audioUrl: _normalizeAudioUrl(json['audioUrl'] as String?),
    simpleExplanation: json['simpleExplanation'] as String?,
    extraSynonyms: WordMeaning._stringList(json['extraSynonyms']),
    extraAntonyms: WordMeaning._stringList(json['extraAntonyms']),
    meanings: (json['meanings'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(WordMeaning.fromJson)
        .toList(),
  );

  static String? _normalizeAudioUrl(String? url) {
    if (url == null) return null;
    final trimmed = url.trim();
    if (trimmed.isEmpty) return null;
    if (trimmed.startsWith('//')) return 'https:$trimmed';
    return trimmed;
  }

  static String? _nonEmpty(String? value) =>
      value == null || value.trim().isEmpty ? null : value.trim();

  static List<String> _unique(Iterable<String> values) => values
      .map((value) => value.trim())
      .where((value) => value.isNotEmpty)
      .toSet()
      .toList();
}

class WordMeaning {
  const WordMeaning({
    required this.partOfSpeech,
    required this.definitions,
    required this.synonyms,
    required this.antonyms,
  });

  final String partOfSpeech;
  final List<WordDefinition> definitions;
  final List<String> synonyms;
  final List<String> antonyms;

  factory WordMeaning.fromJson(Map<String, dynamic> json) {
    final rawDefinitions = json['definitions'] as List<dynamic>? ?? const [];
    return WordMeaning(
      partOfSpeech: json['partOfSpeech'] as String? ?? 'meaning',
      definitions: rawDefinitions
          .whereType<Map<String, dynamic>>()
          .map(WordDefinition.fromJson)
          .toList(),
      synonyms: _stringList(json['synonyms']),
      antonyms: _stringList(json['antonyms']),
    );
  }

  Map<String, dynamic> toJson() => {
    'partOfSpeech': partOfSpeech,
    'definitions': definitions
        .map((definition) => definition.toJson())
        .toList(),
    'synonyms': synonyms,
    'antonyms': antonyms,
  };

  static List<String> _stringList(dynamic value) =>
      value is List ? value.whereType<String>().toList() : const [];
}

class WordDefinition {
  const WordDefinition({
    required this.text,
    required this.example,
    required this.synonyms,
    required this.antonyms,
  });

  final String text;
  final String? example;
  final List<String> synonyms;
  final List<String> antonyms;

  factory WordDefinition.fromJson(Map<String, dynamic> json) => WordDefinition(
    text: json['definition'] as String? ?? '',
    example: json['example'] as String?,
    synonyms: WordMeaning._stringList(json['synonyms']),
    antonyms: WordMeaning._stringList(json['antonyms']),
  );

  Map<String, dynamic> toJson() => {
    'definition': text,
    'example': example,
    'synonyms': synonyms,
    'antonyms': antonyms,
  };
}
