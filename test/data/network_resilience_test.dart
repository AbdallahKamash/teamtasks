import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/services/error_messages.dart';
import 'package:teamtasks/data/services/network_status_service.dart';
import 'package:teamtasks/l10n/app_localizations.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/theme/app_theme.dart';
import 'package:teamtasks/ui/core/widgets/connection_status_banner.dart';

void main() {
  group('Network resilience, error mapping & ConnectionStatusBanner', () {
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

    testWidgets(
      'ConnectionStatusBanner shows localized offline message and invokes retry',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        var retried = false;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              connectivityProbeProvider.overrideWithValue(() async => false),
            ],
            child: MaterialApp(
              locale: const Locale('ar'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: kAppLocalizationDelegates,
              theme: AppTheme.light,
              home: Scaffold(
                body: Consumer(
                  builder: (context, ref, _) {
                    return Column(
                      children: [
                        ConnectionStatusBanner(onRetry: () => retried = true),
                        ElevatedButton(
                          onPressed: () => ref
                              .read(networkStatusProvider.notifier)
                              .reportNetworkFailure(),
                          child: const Text('simulate'),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );

        expect(
          find.text('لا يوجد اتصال بالإنترنت · يتم عرض البيانات المحفوظة'),
          findsNothing,
        );

        await tester.tap(find.text('simulate'));
        await tester.pumpAndSettle();

        expect(
          find.text('لا يوجد اتصال بالإنترنت · يتم عرض البيانات المحفوظة'),
          findsOneWidget,
        );
        await tester.tap(find.text('تحديث'));
        await tester.pumpAndSettle();
        expect(retried, isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
