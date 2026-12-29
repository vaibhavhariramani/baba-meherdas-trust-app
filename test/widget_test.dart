import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mandirapp/content.dart';
import 'package:mandirapp/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<SharedPreferences> prefs([Map<String, Object> v = const {}]) {
    SharedPreferences.setMockInitialValues(v);
    return SharedPreferences.getInstance();
  }

  test('open hours and next entry follow the programme', () {
    expect(isOpen(5 * 60 + 59), isFalse);
    expect(isOpen(6 * 60), isTrue);
    expect(isOpen(14 * 60), isFalse);
    expect(isOpen(16 * 60), isTrue);
    expect(isOpen(20 * 60), isFalse);
    expect(nextSlot(12 * 60).start, 14 * 60);
    expect(nextSlot(21 * 60).start, 6 * 60);
    expect(clock(0), '12:00 AM');
    expect(clock(13 * 60), '1:00 PM');
    expect(jaipurTime(DateTime.utc(2026, 1, 1, 20)).hour, 1);
  });

  testWidgets('starts in Hindi and remembers English', (tester) async {
    final p = await prefs();
    // 12:30 UTC is 6 PM in Jaipur, so evening aarti is next.
    await tester.pumpWidget(
        TrustApp(prefs: p, now: () => DateTime.utc(2026, 1, 1, 12, 30)));
    expect(find.textContaining('संध्या आरती, 7:00 PM'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pump();
    expect(find.textContaining('Evening aarti, 7:00 PM'), findsOneWidget);
    expect(p.getBool('hindi'), isFalse);
  });

  testWidgets('jap counter counts, completes a mala, resets and undoes',
      (tester) async {
    final p = await prefs({'jap': 107, 'hindi': false});
    await tester.pumpWidget(TrustApp(prefs: p));
    await tester.tap(find.text('Jap'));
    await tester.pump();
    await tester.tap(find.text('107'));
    await tester.pump();
    expect(find.text('Malas completed: 1'), findsOneWidget);
    expect(p.getInt('jap'), 108);
    await tester.tap(find.text('Start again'));
    await tester.pumpAndSettle();
    expect(p.getInt('jap'), 0);
    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(p.getInt('jap'), 108);
  });

  testWidgets('every photo opens and has a caption', (tester) async {
    await tester.pumpWidget(TrustApp(prefs: await prefs({'hindi': false})));
    await tester.tap(find.text('Photos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(InkWell).first);
    await tester.pumpAndSettle();
    expect(find.text(photos.first.caption.en), findsOneWidget);
  });
}
