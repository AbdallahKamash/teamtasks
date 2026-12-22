import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';

void main() {
  // testWidgets runs on a fake clock, so the minute timer can be stepped.
  testWidgets(
    'nowProvider follows the clock and refreshes at the next minute',
    (tester) async {
      var current = DateTime(2026, 12, 22, 23, 59, 30);
      final container = ProviderContainer(
        overrides: [clockProvider.overrideWithValue(() => current)],
      );
      addTearDown(container.dispose);
      final seen = <DateTime>[];
      container.listen(
        nowProvider,
        (_, next) => seen.add(next),
        fireImmediately: true,
      );
      expect(seen.single, current);

      current = DateTime(2026, 12, 23);
      await tester.pump(const Duration(seconds: 31));
      expect(seen.last, current);
      expect(seen.last.day, 23);
    },
  );
}
