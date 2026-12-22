import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Keeps the provider of [ref], and its Firestore listener, for five minutes
/// after the last screen using it is gone, so coming back costs no new read.
void keepStreamCached(Ref ref) {
  final link = ref.keepAlive();
  Timer? timer;
  ref.onCancel(() {
    timer?.cancel();
    timer = Timer(const Duration(minutes: 5), link.close);
  });
  ref.onResume(() {
    timer?.cancel();
    timer = null;
  });
  ref.onDispose(() => timer?.cancel());
}
