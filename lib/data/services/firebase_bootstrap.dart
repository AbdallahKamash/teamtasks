import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:teamtasks/firebase_options.dart';

/// Run against the local emulators with
/// `--dart-define=USE_EMULATORS=true` (start them with `tool/emulators.sh`).
const kUseEmulators = bool.fromEnvironment('USE_EMULATORS');

/// Emulator host. Use `--dart-define=EMULATOR_HOST=10.0.2.2` on an Android
/// emulator, where `localhost` is the device itself.
const kEmulatorHost = String.fromEnvironment(
  'EMULATOR_HOST',
  defaultValue: 'localhost',
);

/// Maximum size of Firestore's offline cache on mobile and desktop.
const kFirestoreCacheBytes = 100 * 1024 * 1024;

/// Initializes Firebase and configures Firestore before the app starts.
abstract final class FirebaseBootstrap {
  static Future<void> initialize({bool useEmulators = kUseEmulators}) async {
    if (useEmulators && kReleaseMode) {
      throw StateError('USE_EMULATORS is for local development builds only.');
    }

    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    // Settings must be applied before any other Firestore call, and before
    // useFirestoreEmulator, which layers the emulator host on top of them.
    try {
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        // Bounded so the offline cache can't grow without limit on a phone;
        // Firestore evicts the least recently used data past this size.
        cacheSizeBytes: kIsWeb ? null : kFirestoreCacheBytes,
        // Share one offline cache across browser tabs instead of only the
        // first tab getting persistence.
        webPersistentTabManager: WebPersistentMultipleTabManager(),
      );
      debugPrint('Firestore offline cache enabled.');
    } on Exception catch (e) {
      debugPrint('Firestore offline cache settings skipped: $e');
    }

    if (useEmulators) {
      FirebaseFirestore.instance.useFirestoreEmulator(kEmulatorHost, 8080);
      await FirebaseAuth.instance.useAuthEmulator(kEmulatorHost, 9099);
      debugPrint('Using Firebase emulators on $kEmulatorHost.');
    }
  }
}
