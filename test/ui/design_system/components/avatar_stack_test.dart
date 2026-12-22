import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/avatar_stack.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';

import '../../../helpers/pump_app.dart';

List<({String name, String? imageUrl})> _people(int count) => [
  for (var i = 0; i < count; i++) (name: 'Person $i', imageUrl: null),
];

void main() {
  for (final c in kThemeMatrix) {
    testWidgets('renders: ${c.name}', (tester) async {
      await tester.pumpApp(
        Column(
          children: [
            for (final n in [1, 4, 5, 130]) AvatarStack(people: _people(n)),
          ],
        ),
        locale: c.locale,
        brightness: c.brightness,
        textScale: 2,
        size: TestSizes.smallPhone,
      );
      expectNoLayoutErrors(tester);
    });
  }

  testWidgets('counts the people it does not show', (tester) async {
    await tester.pumpApp(AvatarStack(people: _people(4)));
    expect(find.byType(TTAvatar), findsNWidgets(4));
    expect(find.textContaining('+'), findsNothing);

    await tester.pumpApp(AvatarStack(people: _people(7), max: 3));
    expect(find.byType(TTAvatar), findsNWidgets(3));
    expect(find.text('+4'), findsOneWidget);

    await tester.pumpApp(const AvatarStack(people: []));
    expect(find.byType(TTAvatar), findsNothing);
    expect(tester.getSize(find.byType(AvatarStack)).width, 0);
  });

  testWidgets('avatars overlap towards the end edge', (tester) async {
    for (final locale in [kEnglish, kArabic]) {
      await tester.pumpApp(
        Center(child: AvatarStack(people: _people(2))),
        locale: locale,
      );
      final first = tester.getRect(find.byType(TTAvatar).first);
      final second = tester.getRect(find.byType(TTAvatar).last);
      expect(first.overlaps(second), isTrue);
      expect(first.left < second.left, locale == kEnglish);
    }
  });

  testWidgets('announces how many people there are', (tester) async {
    final handle = tester.ensureSemantics();
    for (final (locale, count, label) in [
      (kEnglish, 1, '1 person'),
      (kEnglish, 7, '7 people'),
      (kArabic, 2, 'شخصان'),
      (kArabic, 7, '7 أشخاص'),
      (kArabic, 11, '11 شخصًا'),
    ]) {
      await tester.pumpApp(AvatarStack(people: _people(count)), locale: locale);
      expect(find.bySemanticsLabel(label), findsOneWidget);
    }
    handle.dispose();
  });

  testWidgets('the next avatar covers no initials', (tester) async {
    for (final locale in [kEnglish, kArabic]) {
      for (final size in [24.0, 28.0, 32.0]) {
        await tester.pumpApp(
          Center(
            child: AvatarStack(
              size: size,
              people: const [
                (name: 'William Moore', imageUrl: null),
                (name: 'صالح شاهين', imageUrl: null),
                (name: 'Lina', imageUrl: null),
              ],
            ),
          ),
          locale: locale,
        );
        Rect rect(Finder all, int i) => tester.getRect(all.at(i));
        for (final i in [0, 1]) {
          final letters = rect(find.byType(Text), i);
          final next = rect(find.byType(TTAvatar), i + 1).inflate(2);
          expect(letters.overlaps(next.deflate(0.01)), isFalse);
        }
      }
    }
  });
}
