import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/ui/core/design_system/components/adaptive_scaffold.dart';
import 'package:teamtasks/ui/core/design_system/components/avatar_stack.dart';
import 'package:teamtasks/ui/core/design_system/components/due_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/priority_mark.dart';
import 'package:teamtasks/ui/core/design_system/components/review_chain.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_checkbox.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_counter.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_date_field.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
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
import 'package:teamtasks/ui/core/design_system/components/tt_tag.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/semantics.dart';

void _nothing() {}

final _now = DateTime(2026, 5, 4, 12);

/// Every component and exactly what a screen reader says for it.
final _components = <String, (Widget, List<String>)>{
  'TTAvatar': (const TTAvatar(name: 'Lina Haddad'), ['"Lina Haddad"']),
  'AvatarStack': (
    const AvatarStack(
      people: [(name: 'Lina', imageUrl: null), (name: 'Omar', imageUrl: null)],
    ),
    ['"2 people"'],
  ),
  'WorkspacePlate': (
    const WorkspacePlate(name: 'Studio', color: Color(0xFF336699)),
    ['"Studio"'],
  ),
  'DueChip': (
    DueChip(dueAt: DateTime(2026, 5), now: _now),
    ['"3 days overdue"'],
  ),
  'PriorityMark': (
    const PriorityMark(priority: TaskPriority.veryUrgent),
    ['"Very urgent"'],
  ),
  'PriorityMark, labelled': (
    const PriorityMark(priority: TaskPriority.urgent, showLabel: true),
    ['"Urgent"'],
  ),
  'StatusGlyph': (
    const StatusGlyph(status: TaskStatus.rejected),
    ['"Rejected"'],
  ),
  'StatusLabel': (
    const StatusLabel(status: TaskStatus.completed),
    ['"Completed"'],
  ),
  'ReviewChain': (
    const ReviewChain(
      currentIndex: 1,
      stops: [
        ChainStop(label: 'Work', glyphStatus: TaskStatus.assigned),
        ChainStop(
          label: 'Review',
          person: 'Omar',
          glyphStatus: TaskStatus.underReview,
        ),
      ],
    ),
    ['"Step 2 of 2: Review, waiting for Omar"'],
  ),
  'TTCounter': (const TTCounter(count: 120, signal: true), ['"120 unread"']),
  'TTTag': (const TTTag(label: 'Admin', icon: AppIcons.workspace), ['"Admin"']),
  'TTBanner': (
    const TTBanner(
      message: 'You are offline',
      tone: TTBannerTone.offline,
      actionLabel: 'Retry',
      onAction: _nothing,
      onDismiss: _nothing,
    ),
    ['live: "You are offline"', 'button: "Retry"', 'button: "Dismiss"'],
  ),
  'TTButton': (
    const TTButton(label: 'Save', icon: AppIcons.check, onPressed: _nothing),
    ['button: "Save"'],
  ),
  'TTButton, off': (
    const TTButton(label: 'Save', onPressed: null),
    ['button, disabled: "Save"'],
  ),
  'TTIconButton': (
    const TTIconButton(
      icon: AppIcons.search,
      label: 'Search',
      selected: true,
      onPressed: _nothing,
    ),
    ['button, selected: "Search"'],
  ),
  'TTCheckbox': (
    TTCheckbox(
      value: true,
      onChanged: (_) {},
      label: 'Edit tasks',
      subtitle: 'Also those of others',
    ),
    ['checked: "Edit tasks | Also those of others"'],
  ),
  'TTSwitch': (
    const TTSwitch(value: false, onChanged: null, label: 'Sound'),
    ['off, disabled: "Sound"'],
  ),
  'TTRadio': (
    TTRadio(value: 1, groupValue: 1, onChanged: (_) {}, label: 'Light'),
    ['one of a group, checked: "Light"'],
  ),
  'TTChip': (
    TTChip(label: 'Overdue', count: 3, selected: true, onSelected: (_) {}),
    ['button, selected: "Overdue, 3"'],
  ),
  'TTSegmented': (
    TTSegmented(
      semanticLabel: 'Theme',
      segments: const [
        TTSegment(value: 1, label: 'Light'),
        TTSegment(value: 2, label: 'Dark'),
      ],
      selected: 2,
      onChanged: (_) {},
    ),
    [
      '"Theme"',
      'button, one of a group: "Light"',
      'button, one of a group, selected: "Dark"',
    ],
  ),
  'TTTabs': (
    TTTabs(
      labels: const ['Mine', 'Given', 'Done'],
      counts: const [TTTabCount(4), null, TTTabCount.atLeast(20)],
      index: 0,
      onChanged: (_) {},
    ),
    ['tab, selected: "Mine | 4"', 'tab: "Given"', 'tab: "Done | 20 or more"'],
  ),
  'TTTextField': (
    TTTextField(
      label: 'Email',
      hint: 'you@example.com',
      helper: 'For signing in',
      controller: TextEditingController(text: 'a@b.co'),
    ),
    ['text field: "Email | For signing in" = a@b.co'],
  ),
  'TTTextField, wrong': (
    const TTTextField(label: 'Email', errorText: 'Not an email address'),
    ['text field, invalid: "Email"', 'live: "Not an email address"'],
  ),
  'TTSelect': (
    TTSelect(
      label: 'Role',
      options: const [TTOption(value: 1, label: 'Admin')],
      value: 1,
      errorText: 'Not allowed',
      onChanged: (_) {},
    ),
    ['button, invalid: "Role" = Admin', 'live: "Not allowed"'],
  ),
  'TTDateField': (
    TTDateField(label: 'Due', value: null, onChanged: (_) {}),
    ['button: "Due" = No date'],
  ),
  'TTListRow': (
    TTListRow(
      leading: const StatusGlyph(status: TaskStatus.assigned),
      title: const Text('Order samples'),
      subtitle: const Text('Lina'),
      meta: const Text('Today'),
      onTap: () {},
      trailing: const TTIconButton(
        icon: AppIcons.more,
        label: 'More',
        onPressed: _nothing,
      ),
    ),
    ['button: "Assigned | Order samples | Today | Lina"', 'button: "More"'],
  ),
  'TTSwipeAction': (
    TTSwipeAction(
      label: 'Complete',
      icon: AppIcons.check,
      onTriggered: () {},
      child: TTListRow(title: const Text('Order samples'), onTap: () {}),
    ),
    ['button: "Order samples"'],
  ),
  'TTSectionHeader': (
    const TTSectionHeader(
      title: 'Overdue',
      count: 3,
      expanded: true,
      onToggle: _nothing,
    ),
    ['button, header, expanded: "Overdue | 3"'],
  ),
  'TTProgress': (
    const TTProgress.bar(value: 0.4, semanticLabel: 'Checklist'),
    ['"Checklist" = 40%'],
  ),
  'TTSkeletonList': (const TTSkeletonList(), ['"Loading"']),
  'TTEmptyState': (
    const TTEmptyState(
      icon: AppIcons.tasks,
      title: 'No tasks',
      message: 'Add the first one.',
      actionLabel: 'New task',
      onAction: _nothing,
    ),
    ['header: "No tasks"', '"Add the first one."', 'button: "New task"'],
  ),
  'TTErrorState': (
    const TTErrorState(
      message: 'Could not load tasks',
      details: 'code 7',
      onRetry: _nothing,
    ),
    ['header, live: "Could not load tasks"', '"code 7"', 'button: "Try again"'],
  ),
  'TTPage': (const TTPage(child: Text('Body')), ['"Body"']),
  'TTTopBar.small': (
    const TTTopBar.small(
      title: 'Settings',
      leading: TTIconButton(
        icon: AppIcons.back,
        label: 'Back',
        onPressed: _nothing,
      ),
    ),
    ['button: "Back"', 'header: "Settings"'],
  ),
  'TTTopBar.large': (
    const CustomScrollView(
      slivers: [TTTopBar.large(title: 'Today', subtitle: 'Mon 4 May')],
    ),
    ['header: "Today"', '"Mon 4 May"'],
  ),
  'AdaptiveScaffold': (
    AdaptiveScaffold(
      index: 0,
      onDestinationSelected: (_) {},
      destinations: const [
        AdaptiveDestination(
          label: 'Today',
          icon: AppIcons.today,
          selectedIcon: AppIcons.todaySelected,
        ),
        AdaptiveDestination(
          label: 'Inbox',
          icon: AppIcons.inbox,
          selectedIcon: AppIcons.inboxSelected,
          badgeCount: 2,
        ),
      ],
      body: const Center(child: Text('Body')),
    ),
    ['"Body"', 'button, selected: "Today"', 'button: "Inbox" = 2 new'],
  ),
};

/// Everything that opens over a page.
final _overlays =
    <String, (void Function(BuildContext), List<String>, List<String>)>{
      'showTTSheet': (
        (context) => showTTSheet<void>(
          context,
          title: 'Filter',
          builder: (_) => const Text('Body'),
        ),
        [
          '"Dialog"',
          'button: "Dismiss"',
          'header: "Filter"',
          'button: "Close"',
          '"Body"',
          '"Scrim"',
        ],
        [
          '"Dialog"',
          'button: "Dismiss"',
          'header: "Filter"',
          'button: "Close"',
          '"Body"',
          '"Scrim"',
        ],
      ),
      'showTTConfirm': (
        (context) => showTTConfirm(
          context,
          title: 'Delete?',
          message: 'For good.',
          confirmLabel: 'Delete',
          destructive: true,
        ),
        [
          '"Dialog"',
          'button: "Dismiss"',
          'header: "Delete?"',
          '"For good."',
          'button: "Delete"',
          'button: "Cancel"',
          '"Scrim"',
        ],
        [
          '"Delete?"',
          'header: "Delete?"',
          '"For good."',
          'button: "Delete"',
          'button: "Cancel"',
          '"Dismiss"',
        ],
      ),
      'showTTMenu': (
        (context) => showTTMenu<int>(
          context,
          title: 'Sort',
          items: const [
            TTMenuItem(value: 1, label: 'By date', selected: true),
            TTMenuItem(value: 2, label: 'By name', enabled: false),
          ],
        ),
        [
          '"Dialog"',
          'button: "Dismiss"',
          'header: "Sort"',
          'button: "Close"',
          'button, selected: "By date"',
          'button, disabled: "By name"',
          '"Scrim"',
        ],
        [
          '"Popup menu"',
          'button, selected: "By date"',
          'button, disabled: "By name"',
          '"Dismiss menu"',
        ],
      ),
      'showTTDateChoices': (
        (context) =>
            showTTDateChoices(context, title: 'Due', clock: () => _now),
        [
          '"Dialog"',
          'button: "Dismiss"',
          'header: "Due"',
          'button: "Today | Mon, May 4"',
          'button: "Tomorrow | Tue, May 5"',
          'button: "Next week | Mon, May 11"',
          'button, selected: "No date"',
          'button: "Pick a date…"',
          '"Scrim"',
        ],
        [
          '"Due"',
          'button: "Today | Mon, May 4"',
          'button: "Tomorrow | Tue, May 5"',
          'button: "Next week | Mon, May 11"',
          'button, selected: "No date"',
          'button: "Pick a date…"',
          '"Dismiss"',
        ],
      ),
      'TTSnackbar': (
        (context) => TTSnackbar.error(
          context,
          'Not saved',
          actionLabel: 'Retry',
          onAction: _nothing,
        ),
        ['live: "Not saved"', 'button: "Retry"'],
        ['live: "Not saved"', 'button: "Retry"'],
      ),
    };

void main() {
  for (final c in kThemeMatrix) {
    for (final MapEntry(key: name, value: (widget, _)) in _components.entries) {
      testWidgets('$name meets the guidelines: ${c.name}', (tester) async {
        await tester.pumpApp(
          Align(alignment: AlignmentDirectional.topStart, child: widget),
          locale: c.locale,
          brightness: c.brightness,
          size: TestSizes.phone,
          settle: false,
        );
        await expectMeetsA11yGuidelines(tester);
      });
    }
  }

  for (final MapEntry(key: name, value: (widget, said))
      in _components.entries) {
    testWidgets('$name reads as one would say it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        Align(alignment: AlignmentDirectional.topStart, child: widget),
        size: TestSizes.phone,
        settle: false,
      );
      expect(describeSemantics(tester), said);
      handle.dispose();
    });
  }

  for (final MapEntry(key: name, value: (open, narrow, wide))
      in _overlays.entries) {
    for (final (size, said) in [
      (TestSizes.phone, narrow),
      (TestSizes.desktop, wide),
    ]) {
      testWidgets('$name at ${size.width} dp', (tester) async {
        final handle = tester.ensureSemantics();
        late BuildContext context;
        await tester.pumpApp(
          Align(
            alignment: AlignmentDirectional.topStart,
            child: Builder(
              builder: (c) {
                context = c;
                return const SizedBox(width: 200, height: 48);
              },
            ),
          ),
          size: size,
        );
        open(context);
        await tester.pumpAndSettle();
        expect(describeSemantics(tester), said);
        handle.dispose();
      });
    }
  }
}
