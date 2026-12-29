import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/data/local_word_store.dart';
import 'package:wordiva/services/dictionary_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'looks up unrestricted words and uses cached results when offline',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final store = LocalWordStore(preferences);
      final online = DictionaryService(
        store: store,
        client: MockClient((request) async {
          expect(request.url.host, 'api.dictionaryapi.dev');
          expect(request.url.path, '/api/v2/entries/en/sesquipedalian');
          return http.Response(
            jsonEncode([
              {
                'word': 'sesquipedalian',
                'meanings': [
                  {
                    'partOfSpeech': 'adjective',
                    'definitions': [
                      {'definition': 'Characterized by long words.'},
                    ],
                  },
                ],
              },
            ]),
            200,
          );
        }),
      );

      final entry = await online.lookup('sesquipedalian');
      expect(entry.word, 'sesquipedalian');
      expect(store.recentWords, ['sesquipedalian']);
      online.close();

      final offline = DictionaryService(
        store: store,
        client: MockClient((_) => throw http.ClientException('offline')),
      );
      expect((await offline.lookup('sesquipedalian')).meanings, hasLength(1));
      await expectLater(
        offline.lookup('unseenword'),
        throwsA(isA<DictionaryNetworkException>()),
      );
      offline.close();
    },
  );

  test(
    'reports a missing dictionary entry distinctly from network failures',
    () async {
      final preferences = await SharedPreferences.getInstance();
      final service = DictionaryService(
        store: LocalWordStore(preferences),
        client: MockClient((_) async => http.Response('{}', 404)),
      );

      await expectLater(
        service.lookup('notaword'),
        throwsA(isA<DictionaryNotFoundException>()),
      );
      service.close();
    },
  );

  test('normalizes lookup casing and searches local words offline', () async {
    final preferences = await SharedPreferences.getInstance();
    final store = LocalWordStore(preferences);
    final service = DictionaryService(
      store: store,
      client: MockClient((request) async {
        expect(request.url.path, '/api/v2/entries/en/resilient');
        return http.Response(
          jsonEncode([
            {
              'word': 'resilient',
              'meanings': [
                {
                  'partOfSpeech': 'adjective',
                  'definitions': [
                    {'definition': 'Able to withstand or recover quickly.'},
                  ],
                },
              ],
            },
          ]),
          200,
        );
      }),
    );

    await service.lookup('  Resilient  ');
    expect(store.searchLocalWords('res'), ['resilient']);
    expect(store.searchLocalWords('ili'), ['resilient']);
    expect(store.searchLocalWords('   '), isEmpty);
    service.close();
  });
}
