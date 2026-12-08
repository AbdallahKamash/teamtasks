import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/services/local_cache_service.dart';
import 'package:teamtasks/models/user_model.dart';
import 'package:teamtasks/screens/settings/edit_profile_screen.dart';
import 'package:teamtasks/screens/settings/settings_screen.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/features/settings/view_models/edit_profile_view_model.dart';
import 'package:teamtasks/ui/features/settings/view_models/theme_mode_provider.dart';

void main() {
  group('SettingsScreen & EditProfileScreen', () {
    final user = UserModel(
      uid: 'u1',
      email: 'user@team.com',
      displayName: 'أحمد علي',
      pfp: 'invalid-url',
      dob: DateTime(1998, 5, 12),
    );

    test('EditProfileViewModel seeds once, supports clearDob, and validates input', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final keepAlive = container.listen(editProfileViewModelProvider, (_, _) {});
      addTearDown(keepAlive.close);

      final vm = container.read(editProfileViewModelProvider.notifier);
      vm.initFromUser(user);

      // User clears field -> later stream re-emission must NOT restore old values.
      vm.onDisplayNameChanged('');
      vm.clearSelectedDob();
      vm.initFromUser(user.copyWith(displayName: 'اسم جديد من السيرفر'));

      expect(container.read(editProfileViewModelProvider).displayNamePreview, '');
      expect(container.read(editProfileViewModelProvider).clearDob, isTrue);
      expect(container.read(editProfileViewModelProvider).selectedDob, isNull);

      // Invalid name fails validation synchronously before network calls.
      final invalidNameOk = await vm.save(displayName: '  ', pfpUrl: '');
      expect(invalidNameOk, isFalse);

      // Invalid URL fails validation synchronously before network calls.
      final invalidUrlOk = await vm.save(
        displayName: 'أحمد',
        pfpUrl: 'not-a-valid-url',
      );
      expect(invalidUrlOk, isFalse);
      Toast.dismissAll();
    });

    testWidgets('SettingsScreen switches theme mode and renders landscape without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(667, 375);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      late WidgetRef capturedRef;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            currentUserDataProvider.overrideWith((_) => Stream.value(user)),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: Directionality(
              textDirection: TextDirection.rtl,
              child: Consumer(
                builder: (context, ref, _) {
                  capturedRef = ref;
                  return const SettingsScreen();
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('أحمد علي'), findsOneWidget);
      expect(find.text('داكن'), findsOneWidget);
      expect(find.text('الحالة والتطبيق'), findsOneWidget);
      expect(find.text('الإصدار 1.0.0 (1)'), findsOneWidget);
      expect(find.text('مسح الذاكرة المؤقتة'), findsOneWidget);

      await tester.tap(find.text('داكن'));
      await tester.pumpAndSettle();

      expect(capturedRef.read(appThemeModeProvider), ThemeMode.dark);
      expect(tester.takeException(), isNull);
    });

    testWidgets('EditProfileScreen keeps cleared fields intact and clears DOB cleanly', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserDataProvider.overrideWith((_) => Stream.value(user)),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: const Directionality(
              textDirection: TextDirection.rtl,
              child: EditProfileScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('1998/05/12'), findsOneWidget);
      final scroll = tester.widget<SingleChildScrollView>(
        find.byType(SingleChildScrollView),
      );
      expect(
        scroll.keyboardDismissBehavior,
        ScrollViewKeyboardDismissBehavior.onDrag,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).first).textInputAction,
        TextInputAction.next,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).last).textInputAction,
        TextInputAction.done,
      );
      await tester.tap(find.byTooltip('مسح التاريخ'));
      await tester.pump();
      expect(find.text('اختر تاريخ الميلاد'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('SettingsScreen clears LocalCacheService after confirmation dialog', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cache = LocalCacheService(prefs);
      await cache.saveUser('u1', user);
      expect(cache.readUser('u1'), isNotNull);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            currentUserDataProvider.overrideWith((_) => Stream.value(user)),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            builder: (context, child) => Directionality(
              textDirection: TextDirection.rtl,
              child: AppToastHost(child: child!),
            ),
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('مسح الذاكرة المؤقتة'));
      await tester.tap(find.text('مسح الذاكرة المؤقتة'));
      await tester.pumpAndSettle();

      expect(find.text('مسح'), findsOneWidget);
      await tester.tap(find.text('مسح'));
      await tester.pumpAndSettle();

      expect(cache.readUser('u1'), isNull);
      Toast.dismissAll();
      await tester.pumpAndSettle();
    });
  });
}
