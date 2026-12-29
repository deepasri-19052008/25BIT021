import 'package:flutter_test/flutter_test.dart';
import 'package:wordiva/models/word_entry.dart';

void main() {
  test(
    'parses multiple meanings and retains pronunciations and examples in cache',
    () {
      final entry = WordEntry.fromJson({
        'word': 'communication',
        'phonetics': [
          {
            'text': '/kəˌmjuːnɪˈkeɪʃən/',
            'audio': 'https://example.test/word.mp3',
          },
        ],
        'meanings': [
          {
            'partOfSpeech': 'noun',
            'synonyms': ['exchange'],
            'antonyms': ['silence'],
            'definitions': [
              {
                'definition': 'The imparting or exchanging of information.',
                'example': 'Clear communication helps teams.',
              },
            ],
          },
          {
            'partOfSpeech': 'noun',
            'definitions': [
              {'definition': 'A message or letter.'},
            ],
          },
        ],
      });

      final cached = WordEntry.fromCacheJson(entry.toJson());
      expect(cached.word, 'communication');
      expect(cached.phonetic, '/kəˌmjuːnɪˈkeɪʃən/');
      expect(cached.audioUrl, 'https://example.test/word.mp3');
      expect(cached.meanings, hasLength(2));
      expect(
        cached.meanings.first.definitions.first.example,
        'Clear communication helps teams.',
      );
      expect(cached.synonyms, contains('exchange'));
      expect(cached.antonyms, contains('silence'));
    },
  );
}
