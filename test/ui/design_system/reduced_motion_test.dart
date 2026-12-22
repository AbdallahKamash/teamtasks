import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_checkbox.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_progress.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_radio.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_segmented.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_sheet.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_swipe_action.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_switch.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tabs.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../helpers/motion.dart';
import '../../helpers/pump_app.dart';

/// Under reduced motion every component is at rest within [AppMotion.fast].
///
/// A new animated component belongs in [changes] or [overlays].
void main() {
  final changes = <String, Widget Function(bool on)>{
    'StatusGlyph': (on) =>
        StatusGlyph(status: on ? TaskStatus.completed : TaskStatus.assigned),
    'TTProgress.bar': (on) => TTProgress.bar(value: on ? 0.8 : 0.2),
    'TTProgress.ring': (on) => TTProgress.ring(value: on ? 0.8 : 0.2),
    'TTCheckbox': (on) => TTCheckbox(value: on, onChanged: (_) {}, label: 'A'),
    'TTRadio': (on) =>
        TTRadio(value: true, groupValue: on, onChanged: (_) {}, label: 'A'),
    'TTSwitch': (on) => TTSwitch(value: on, onChanged: (_) {}, label: 'A'),
    'TTChip': (on) => TTChip(label: 'A', selected: on, onSelected: (_) {}),
    'TTSegmented': (on) => TTSegmented(
      segments: const [
        TTSegment(value: false, label: 'A'),
        TTSegment(value: true, label: 'B'),
      ],
      selected: on,
      onChanged: (_) {},
    ),
    'TTTextField': (on) =>
        TTTextField(label: 'A', errorText: on ? 'Wrong' : null),
    'TTTabs': (on) => TTTabs(
      labels: [for (var i = 0; i < 12; i++) 'Label $i'],
      index: on ? 11 : 0,
      onChanged: (_) {},
    ),
    'TTListRow': (on) =>
        TTListRow(title: const Text('A'), selected: on, onTap: () {}),
    'TTSectionHeader': (on) =>
        TTSectionHeader(title: 'A', expanded: on, onToggle: () {}),
    'TTSkeletonGroup': (on) => on
        ? const TTSkeletonGroup(child: TTSkeleton.line())
        : const SizedBox.shrink(),
  };

  final overlays = <String, void Function(BuildContext context)>{
    'showTTSheet': (context) =>
        showTTSheet<void>(context, builder: (_) => const Text('Sheet')),
    'showTTDialog': (context) => showTTDialog<void>(context, title: 'Dialog'),
    'showTTMenu': (context) => showTTMenu<int>(
      context,
      items: const [TTMenuItem(value: 1, label: 'Item')],
    ),
    'showTTPicker': (context) => showTTPicker<int>(
      context: context,
      title: 'Picker',
      builder: (_, _) => const Text('Option'),
    ),
    'TTSnackbar': (context) => TTSnackbar.show(context, 'Saved'),
  };

  for (final ios in [false, true]) {
    group(ios ? 'iOS Reduce Motion' : 'Android Remove animations', () {
      for (final MapEntry(key: name, value: builder) in changes.entries) {
        testWidgets(name, (tester) async {
          final change = await pumpChanging(
            tester,
            false,
            builder,
            reducedMotion: !ios,
            iosReducedMotion: ios,
          );
          change(true);
          await expectSettlesWithin(tester, AppMotion.fast);
          change(false);
          await expectSettlesWithin(tester, AppMotion.fast);
        });
      }

      for (final MapEntry(key: name, value: open) in overlays.entries) {
        for (final size in [TestSizes.phone, TestSizes.desktop]) {
          testWidgets('$name at ${size.width} dp', (tester) async {
            late BuildContext context;
            await tester.pumpApp(
              Center(
                child: Builder(
                  builder: (c) {
                    context = c;
                    return const SizedBox(width: 200, height: 48);
                  },
                ),
              ),
              size: size,
              reducedMotion: !ios,
              iosReducedMotion: ios,
            );
            open(context);
            await expectSettlesWithin(tester, AppMotion.fast);
          });
        }
      }

      testWidgets('TTSwipeAction', (tester) async {
        await tester.pumpApp(
          TTSwipeAction(
            label: 'Done',
            icon: AppIcons.check,
            onTriggered: () {},
            child: const TTListRow(title: Text('Task')),
          ),
          size: TestSizes.phone,
          reducedMotion: !ios,
          iosReducedMotion: ios,
        );
        await tester.drag(find.text('Task'), const Offset(100, 0));
        await expectSettlesWithin(tester, AppMotion.fast);
      });
    });
  }

  testWidgets('expectSettlesWithin notices what still moves', (tester) async {
    final change = await pumpChanging(tester, false, changes['TTSwitch']!);
    change(true);
    Object? failure;
    try {
      await expectSettlesWithin(tester, AppMotion.fast ~/ 2);
    } on TestFailure catch (e) {
      failure = e;
    }
    expect(failure, isNotNull);
    await tester.pumpAndSettle();
  });
}
