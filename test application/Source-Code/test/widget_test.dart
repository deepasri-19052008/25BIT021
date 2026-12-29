import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/data/learning_progress.dart';
import 'package:wordiva/data/local_word_store.dart';
import 'package:wordiva/main.dart';
import 'package:wordiva/services/dictionary_service.dart';
import 'package:wordiva/widgets/wordiva_brand.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('searches and displays an arbitrary dictionary word', (
    tester,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final store = LocalWordStore(preferences);
    final client = MockClient((request) async {
      final word = request.url.pathSegments.last.toLowerCase();
      return http.Response(
        jsonEncode([
          {
            'word': word,
            'phonetic': '/ɪkˈstrɔːrdəneri/',
            'meanings': [
              {
                'partOfSpeech': 'adjective',
                'definitions': [
                  {
                    'definition': 'Very unusual or remarkable.',
                    'example': 'An extraordinary discovery.',
                  },
                ],
              },
            ],
          },
        ]),
        200,
        headers: const {'content-type': 'application/json; charset=utf-8'},
      );
    });
    final dictionary = DictionaryService(store: store, client: client);

    await tester.pumpWidget(WordivaApp(store: store, dictionary: dictionary));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('word-search-input')),
      'Extraordinary',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('extraordinary'), findsOneWidget);
    expect(find.text('Very unusual or remarkable.'), findsOneWidget);
    expect(store.recentWords, contains('extraordinary'));
    dictionary.close();
  });

  testWidgets(
    'searches from home bar, follows synonyms, clears input, and opens appbar search',
    (tester) async {
      final preferences = await SharedPreferences.getInstance();
      final store = LocalWordStore(preferences);
      final client = MockClient((request) async {
        final word = request.url.pathSegments.last.toLowerCase();
        return http.Response(
          jsonEncode([
            {
              'word': word,
              'meanings': [
                {
                  'partOfSpeech': 'adjective',
                  'synonyms': word == 'eloquent' ? ['articulate'] : <String>[],
                  'definitions': [
                    {'definition': 'Definition for $word.'},
                  ],
                },
              ],
            },
          ]),
          200,
          headers: const {'content-type': 'application/json; charset=utf-8'},
        );
      });
      final dictionary = DictionaryService(store: store, client: client);
      final progress = LearningProgressStore(
        await SharedPreferences.getInstance(),
      );

      await tester.pumpWidget(
        WordivaApp(store: store, dictionary: dictionary, progress: progress),
      );
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('home-search-input')),
        'Eloquent',
      );
      await tester.tap(find.byTooltip('Look up word'));
      await tester.pumpAndSettle();

      expect(find.text('Definition for eloquent.'), findsOneWidget);

      final searchTab = find.byKey(const ValueKey('page-1'));
      final synonym = find.descendant(
        of: searchTab,
        matching: find.text('articulate'),
      );
      final chip = tester.widget<ActionChip>(
        find.ancestor(of: synonym, matching: find.byType(ActionChip)),
      );
      chip.onPressed?.call();
      await tester.pumpAndSettle();
      expect(find.text('Definition for articulate.'), findsOneWidget);
      expect(progress.wordsLookedUp, 2);

      await tester.tap(find.byKey(const ValueKey('word-search-clear')));
      await tester.pumpAndSettle();
      final searchField = tester.widget<TextField>(
        find.byKey(const ValueKey('word-search-input')),
      );
      expect(searchField.controller?.text, isEmpty);

      await tester.tap(find.text('Learn'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('appbar-search-button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('word-search-input')), findsOneWidget);

      dictionary.close();
    },
  );

  testWidgets(
    'splash shows Wordiva logo then opens Login/Signup on first launch',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const WordivaBootstrapper());
      expect(find.byType(WordivaSplashScreen), findsOneWidget);
      expect(find.byType(WordivaLogo), findsWidgets);
      expect(find.text('Wordiva'), findsWidgets);

      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('auth-mode-toggle')), findsOneWidget);
      expect(find.byKey(const ValueKey('auth-email-field')), findsOneWidget);
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);

      await tester.ensureVisible(
        find.byKey(const ValueKey('auth-mode-toggle')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign up'));
      await tester.pumpAndSettle();
      expect(find.text('Create your account'), findsOneWidget);
      expect(find.byKey(const ValueKey('auth-name-field')), findsOneWidget);
    },
  );

  testWidgets('mobile navigation and sign out return to Login/Signup', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final preferences = await SharedPreferences.getInstance();
    final store = LocalWordStore(preferences);

    await tester.pumpWidget(WordivaApp(store: store, requireAuth: true));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byKey(const ValueKey('auth-guest-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('auth-guest-button')));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Search'), findsOneWidget);
    expect(find.text('Learn'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);

    for (final label in ['Search', 'Learn', 'Practice', 'Saved', 'Home']) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await tester.tap(find.byTooltip('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('auth-mode-toggle')), findsOneWidget);
  });
}
