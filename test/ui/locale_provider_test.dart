import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/data/repositories/auth_repository.dart';
import 'package:teamtasks/ui/features/settings/view_models/locale_provider.dart';

class _RecordingAuthRepository extends Fake implements AuthRepository {
  final languageCodes = <String>[];

  @override
  Future<void> setLanguageCode(String languageCode) async {
    languageCodes.add(languageCode);
  }
}

void main() {
  test(
    'the active language is passed to Firebase Auth via the repository',
    () async {
      SharedPreferences.setMockInitialValues({SharedPrefKeys.localeMode: 'en'});
      final prefs = await SharedPreferences.getInstance();
      final auth = _RecordingAuthRepository();
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          authRepositoryProvider.overrideWithValue(auth),
        ],
      );
      addTearDown(container.dispose);

      expect(container.read(effectiveLocaleProvider).languageCode, 'en');
      expect(auth.languageCodes, ['en']);
    },
  );
}
