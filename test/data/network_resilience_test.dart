import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/data/services/network_status_service.dart';

void main() {
  group('Network resilience and error mapping', () {
    test(
      'describeAuthError translates TimeoutException, SocketException, and Firestore codes cleanly',
      () {
        expect(
          describeAuthError(TimeoutException('stalled')).title,
          'انتهت مهلة الاتصال',
        );
        expect(
          describeAuthError(const SocketException('offline')).title,
          'لا يوجد اتصال',
        );
        expect(
          describeAuthError(
            FirebaseException(plugin: 'cloud_firestore', code: 'unavailable'),
          ).title,
          'اتصال الشبكة غير مستقر',
        );
      },
    );

    test(
      'NetworkStatus tracks cache, pending writes, failures, and recheck',
      () async {
        var probeOk = false;
        final container = ProviderContainer(
          overrides: [
            connectivityProbeProvider.overrideWithValue(() async => probeOk),
          ],
        );
        addTearDown(container.dispose);

        expect(
          container.read(networkStatusProvider),
          AppConnectionStatus.online,
        );

        final notifier = container.read(networkStatusProvider.notifier);
        notifier.reportSnapshotMetadata(
          isFromCache: true,
          hasPendingWrites: false,
        );
        expect(
          container.read(networkStatusProvider),
          AppConnectionStatus.degraded,
        );

        notifier.reportSnapshotMetadata(
          isFromCache: true,
          hasPendingWrites: true,
        );
        expect(
          container.read(networkStatusProvider),
          AppConnectionStatus.syncing,
        );

        await notifier.recheck();
        expect(
          container.read(networkStatusProvider),
          AppConnectionStatus.offline,
        );

        probeOk = true;
        notifier.reportSnapshotMetadata(
          isFromCache: false,
          hasPendingWrites: false,
        );
        await notifier.recheck();
        expect(
          container.read(networkStatusProvider),
          AppConnectionStatus.online,
        );
      },
    );
  });
}
