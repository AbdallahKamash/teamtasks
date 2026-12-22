import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_checkbox.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_radio.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_segmented.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_switch.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tabs.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';

import '../../../helpers/haptics.dart';
import '../../../helpers/pump_app.dart';

const _selection = ['selectionClick'];

/// Pumps a control with the value [on], then with the other one.
Future<void> _changeFromOutside(
  WidgetTester tester,
  Widget Function({required bool on}) control,
) async {
  await tester.pumpApp(control(on: false));
  await tester.pumpApp(control(on: true));
}

void main() {
  testWidgets('each word has its own feedback', (tester) async {
    final haptics = recordHaptics(tester);
    await AppHaptics.selection();
    await AppHaptics.light();
    await AppHaptics.medium();
    await AppHaptics.success();
    await AppHaptics.warning();
    await AppHaptics.error();
    expect(haptics, [
      'selectionClick',
      'lightImpact',
      'mediumImpact',
      'successNotification',
      'warningNotification',
      'errorNotification',
    ]);
  });

  testWidgets('a platform that refuses is no error', (tester) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (_) async => throw PlatformException(code: 'none'),
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await AppHaptics.success();
    await AppHaptics.error();
  });

  group('a change gives one selection, and none from outside:', () {
    final controls =
        <String, Widget Function({required bool on, VoidCallback? changed})>{
          'switch': ({required on, changed}) => TTSwitch(
            value: on,
            label: 'Target',
            onChanged: (_) => changed?.call(),
          ),
          'checkbox': ({required on, changed}) => TTCheckbox(
            value: on,
            label: 'Target',
            onChanged: (_) => changed?.call(),
          ),
          'radio': ({required on, changed}) => TTRadio(
            value: true,
            groupValue: on,
            label: 'Target',
            onChanged: (_) => changed?.call(),
          ),
          'segmented': ({required on, changed}) => TTSegmented(
            segments: const [
              TTSegment(value: false, label: 'Other'),
              TTSegment(value: true, label: 'Target'),
            ],
            selected: on,
            onChanged: (_) => changed?.call(),
          ),
          'tabs': ({required on, changed}) => TTTabs(
            labels: const ['Other', 'Target'],
            index: on ? 1 : 0,
            onChanged: (_) => changed?.call(),
          ),
          'chip': ({required on, changed}) => Center(
            child: TTChip(
              label: 'Target',
              selected: on,
              onSelected: (_) => changed?.call(),
            ),
          ),
        };
    for (final MapEntry(key: name, value: control) in controls.entries) {
      testWidgets(name, (tester) async {
        final haptics = recordHaptics(tester);
        await _changeFromOutside(tester, control);
        expect(haptics, isEmpty);

        var changes = 0;
        await tester.pumpApp(control(on: false, changed: () => changes++));
        await tester.tap(find.text('Target').last);
        expect(changes, 1);
        expect(haptics, _selection);
      });
    }

    for (final name in ['radio', 'segmented', 'tabs']) {
      testWidgets('$name: none for the choice already made', (tester) async {
        final haptics = recordHaptics(tester);
        await tester.pumpApp(controls[name]!(on: true));
        await tester.tap(find.text('Target').last);
        expect(haptics, isEmpty);
      });
    }
  });

  testWidgets('buttons and rows give one selection', (tester) async {
    final haptics = recordHaptics(tester);
    await tester.pumpApp(
      Column(
        children: [
          TTButton(label: 'Button', onPressed: () {}),
          TTListRow(title: const Text('Row'), onTap: () {}),
        ],
      ),
    );
    await tester.tap(find.text('Button'));
    expect(haptics, _selection);
    await tester.tap(find.text('Row'));
    expect(haptics, [..._selection, ..._selection]);
  });

  testWidgets('a callback with its own haptic replaces the selection', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    await tester.pumpApp(
      TTButton(
        label: 'Create',
        onPressed: () => unawaited(AppHaptics.medium()),
      ),
    );
    await tester.tap(find.text('Create'));
    expect(haptics, ['mediumImpact']);
  });

  testWidgets('snackbars: success and error, and silence for the rest', (
    tester,
  ) async {
    final haptics = recordHaptics(tester);
    late BuildContext inside;
    await tester.pumpApp(
      Builder(
        builder: (context) {
          inside = context;
          return const SizedBox();
        },
      ),
    );
    TTSnackbar.show(inside, 'Synced', tone: TTSnackTone.success);
    TTSnackbar.undo(inside, 'Archived', onUndo: () {});
    expect(haptics, isEmpty);
    TTSnackbar.success(inside, 'Saved');
    TTSnackbar.error(inside, 'Not saved');
    expect(haptics, ['successNotification', 'errorNotification']);
  });

  for (final size in [TestSizes.phone, TestSizes.desktop]) {
    testWidgets('confirming at ${size.width} dp', (tester) async {
      final haptics = recordHaptics(tester);
      late BuildContext inside;
      await tester.pumpApp(
        Builder(
          builder: (context) {
            inside = context;
            return const SizedBox();
          },
        ),
        size: size,
      );
      for (final (destructive, label, expected) in [
        (true, 'Delete', ['warningNotification']),
        (true, 'Cancel', _selection),
        (false, 'Delete', _selection),
      ]) {
        haptics.clear();
        showTTConfirm(
          inside,
          title: 'Delete the task?',
          confirmLabel: 'Delete',
          destructive: destructive,
        ).ignore();
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
        expect(haptics, expected, reason: '$label, destructive: $destructive');
      }
    });

    testWidgets('a menu item at ${size.width} dp', (tester) async {
      final haptics = recordHaptics(tester);
      await tester.pumpApp(
        Center(
          child: Builder(
            builder: (context) => GestureDetector(
              onTap: () => unawaited(
                showTTMenu<int>(
                  context,
                  items: const [TTMenuItem(value: 1, label: 'Copy')],
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
        size: size,
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(haptics, _selection);
    });
  }
}
