import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:teamtasks/data/services/app_icon_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('teamtasks/app_icon');
  const service = AppIconService();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  void answer(Object? Function(MethodCall call) reply) {
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return reply(call);
    });
  }

  setUp(calls.clear);
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    debugDefaultTargetPlatformOverride = null;
  });

  test('reads the icon in use from Android', () async {
    answer((_) => 'dark');
    expect(await service.current(), AppIconStyle.dark);
    expect(calls.single.method, 'get');
  });

  test(
    'has no icon to choose when Android names one it does not know',
    () async {
      answer((_) => 'sepia');
      expect(await service.current(), isNull);
    },
  );

  test('has no icon to choose without the native side', () async {
    expect(await service.current(), isNull);
  });

  test('has no icon to choose when Android fails to answer', () async {
    answer((_) => throw PlatformException(code: 'failed'));
    expect(await service.current(), isNull);
  });

  test('does not ask on iOS, which swaps the icon itself', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    answer((_) => 'dark');
    expect(await service.current(), isNull);
    expect(calls, isEmpty);
  });

  test('sends the chosen icon by name', () async {
    answer((_) => null);
    await service.choose(AppIconStyle.dark);
    expect(calls.single.method, 'set');
    expect(calls.single.arguments, 'dark');
  });

  test('passes a refusal on', () async {
    answer((_) => throw PlatformException(code: 'unknown_icon'));
    await expectLater(
      service.choose(AppIconStyle.light),
      throwsA(isA<PlatformException>()),
    );
  });
}
