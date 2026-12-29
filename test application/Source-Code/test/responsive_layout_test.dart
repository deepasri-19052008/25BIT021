import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordiva/data/local_word_store.dart';
import 'package:wordiva/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final size in [
    const Size(320, 568),
    const Size(360, 800),
    const Size(800, 360),
    const Size(1080, 600),
  ]) {
    testWidgets('mobile and landscape layouts fit at $size', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({});
      final store = LocalWordStore(await SharedPreferences.getInstance());

      await tester.pumpWidget(WordivaApp(store: store));
      await tester.pumpAndSettle();

      for (final label in ['Search', 'Learn', 'Practice', 'Saved', 'Home']) {
        await tester.tap(find.text(label).last);
        await tester.pumpAndSettle();
      }
    });
  }
}
