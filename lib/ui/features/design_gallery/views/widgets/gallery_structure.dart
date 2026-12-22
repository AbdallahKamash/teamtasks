import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/ui/core/design_system/components/adaptive_scaffold.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_menu.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_swipe_action.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tabs.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_layout.dart';

void _nothing() {}

class RowSamples extends StatelessWidget {
  const RowSamples({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GalleryGroup(
          'TTSectionHeader: plain, with an action, collapsible',
          fullWidth: true,
          children: [
            TTSectionHeader(
              title: sample(context, 'Waiting for you', 'بانتظارك'),
              count: 3,
            ),
            TTSectionHeader(
              title: sample(context, 'Checklist', 'قائمة التحقق'),
              count: 5,
              action: TTButton(
                label: sample(context, 'Add', 'إضافة'),
                variant: TTButtonVariant.ghost,
                size: TTButtonSize.sm,
                onPressed: _nothing,
              ),
            ),
            GalleryState<bool>(
              initial: true,
              builder: (expanded, onChanged) => TTSectionHeader(
                title: sample(context, 'This week', 'هذا الأسبوع'),
                count: 12,
                expanded: expanded,
                onToggle: () => onChanged(!expanded),
              ),
            ),
          ],
        ),
        GalleryGroup(
          'TTListRow: two lines, selected, one line, dense, static',
          fullWidth: true,
          children: [
            TTListRow(
              leading: const StatusGlyph(status: TaskStatus.assigned),
              title: Text(
                sample(
                  context,
                  'Replace the lobby lights',
                  'استبدال إضاءة المدخل',
                ),
              ),
              subtitle: Text(sample(context, 'Sara Haddad', 'سارة حداد')),
              meta: Text(sample(context, '12 Dec', '12 ديسمبر')),
              onTap: _nothing,
            ),
            TTListRow(
              leading: const StatusGlyph(status: TaskStatus.underReview),
              title: Text(
                sample(
                  context,
                  'Send the monthly inventory to the warehouse and wait for '
                      'their signature',
                  'إرسال الجرد الشهري إلى المستودع وانتظار توقيعهم على النسخة '
                      'النهائية',
                ),
              ),
              subtitle: Text(sample(context, 'Omar Aziz', 'عمر عزيز')),
              selected: true,
              onTap: _nothing,
            ),
            TTListRow(
              leading: const Icon(AppIcons.language, size: AppIconSizes.md),
              title: Text(sample(context, 'Language', 'اللغة')),
              trailing: const Icon(AppIcons.chevronEnd, size: AppIconSizes.md),
              onTap: _nothing,
            ),
            TTListRow(
              title: Text(sample(context, 'Dense', 'مضغوط')),
              dense: true,
              onTap: _nothing,
            ),
            TTListRow(
              title: Text(sample(context, 'Not tappable', 'غير قابل للنقر')),
              trailing: const TTIconButton(
                icon: AppIcons.more,
                label: 'More',
                onPressed: _nothing,
              ),
              showDivider: false,
            ),
          ],
        ),
        GalleryGroup(
          'TTSwipeAction: neutral, positive, signal, disabled',
          fullWidth: true,
          children: [
            for (final tone in TTSwipeTone.values)
              TTSwipeAction(
                tone: tone,
                label: switch (tone) {
                  TTSwipeTone.neutral => sample(context, 'Submit', 'إرسال'),
                  TTSwipeTone.positive => sample(context, 'Approve', 'اعتماد'),
                  TTSwipeTone.signal => sample(context, 'Delete', 'حذف'),
                },
                icon: switch (tone) {
                  TTSwipeTone.neutral => AppIcons.send,
                  TTSwipeTone.positive => AppIcons.check,
                  TTSwipeTone.signal => AppIcons.delete,
                },
                onTriggered: _nothing,
                child: TTListRow(
                  title: Text(
                    sample(context, 'Swipe this row', 'اسحب هذا الصف'),
                  ),
                  onTap: _nothing,
                ),
              ),
            TTSwipeAction(
              enabled: false,
              label: sample(context, 'Submit', 'إرسال'),
              icon: AppIcons.send,
              onTriggered: _nothing,
              child: TTListRow(
                title: Text(sample(context, 'Disabled', 'معطّل')),
                onTap: _nothing,
                showDivider: false,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class TabSamples extends StatelessWidget {
  const TabSamples({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GalleryGroup(
          'TTTabs',
          fullWidth: true,
          children: [
            GalleryState<int>(
              initial: 0,
              builder: (index, onChanged) => TTTabs(
                labels: [
                  sample(context, 'All', 'الكل'),
                  sample(context, 'Assigned to me', 'مسندة إليّ'),
                  sample(context, 'In review', 'قيد المراجعة'),
                  sample(context, 'Completed', 'مكتملة'),
                ],
                counts: const [
                  TTTabCount(24),
                  TTTabCount(4),
                  null,
                  TTTabCount.atLeast(20),
                ],
                index: index,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
        GalleryGroup(
          'TTMenuButton: a sheet on compact widths, a popup on wider ones',
          children: [
            GalleryState<String>(
              initial: '-',
              builder: (value, onChanged) => Row(
                children: [
                  TTMenuButton<String>(
                    useRootNavigator: false,
                    onSelected: onChanged,
                    items: [
                      TTMenuItem(
                        value: 'edit',
                        label: sample(context, 'Edit', 'تعديل'),
                        icon: AppIcons.edit,
                        selected: value == 'edit',
                      ),
                      TTMenuItem(
                        value: 'link',
                        label: sample(context, 'Copy link', 'نسخ الرابط'),
                        icon: AppIcons.link,
                        enabled: false,
                      ),
                      TTMenuItem(
                        value: 'delete',
                        label: sample(context, 'Delete', 'حذف'),
                        icon: AppIcons.delete,
                        destructive: true,
                      ),
                    ],
                  ),
                  const SizedBox(width: AppSpace.x3),
                  Text(value, style: context.type.label),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ScaffoldSamples extends StatelessWidget {
  const ScaffoldSamples({super.key});

  static const _sizes = [
    ('compact', Size(360, 480)),
    ('medium', Size(640, 480)),
    ('expanded', Size(900, 480)),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, size) in _sizes)
          GalleryGroup(
            'AdaptiveScaffold $name, ${size.width.round()} dp',
            fullWidth: true,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(
                  horizontal: AppBreakpoints.margin(context),
                ),
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border.all(color: context.colors.line),
                  ),
                  child: SizedBox.fromSize(
                    size: size,
                    child: MediaQuery(
                      data: MediaQuery.of(context).copyWith(
                        size: size,
                        padding: EdgeInsets.zero,
                        viewPadding: EdgeInsets.zero,
                      ),
                      child: const _ScaffoldSample(),
                    ),
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _ScaffoldSample extends StatelessWidget {
  const _ScaffoldSample();

  @override
  Widget build(BuildContext context) {
    return GalleryState<int>(
      initial: 1,
      builder: (index, onChanged) => AdaptiveScaffold(
        index: index,
        onDestinationSelected: onChanged,
        sidebarHeader: TTListRow(
          title: Text(sample(context, 'Al Noor', 'النور')),
          margin: AdaptiveScaffold.sidebarMargin,
          showDivider: false,
        ),
        sidebarFooter: TTListRow(
          title: Text(sample(context, 'Sara Haddad', 'سارة حداد')),
          margin: AdaptiveScaffold.sidebarMargin,
          showDivider: false,
        ),
        destinations: [
          AdaptiveDestination(
            label: sample(context, 'Today', 'اليوم'),
            icon: AppIcons.today,
            selectedIcon: AppIcons.todaySelected,
          ),
          AdaptiveDestination(
            label: sample(context, 'Tasks', 'المهام'),
            icon: AppIcons.tasks,
            selectedIcon: AppIcons.tasksSelected,
          ),
          AdaptiveDestination(
            label: sample(context, 'Inbox', 'الوارد'),
            icon: AppIcons.inbox,
            selectedIcon: AppIcons.inboxSelected,
            badgeCount: 4,
          ),
          AdaptiveDestination(
            label: sample(context, 'Workspace', 'مساحة العمل'),
            icon: AppIcons.workspace,
            selectedIcon: AppIcons.workspaceSelected,
          ),
        ],
        body: Scaffold(
          appBar: TTTopBar.small(
            title: sample(context, 'Task detail', 'تفاصيل المهمة'),
            leading: const TTIconButton(
              icon: AppIcons.back,
              label: 'Back',
              onPressed: _nothing,
            ),
          ),
          body: ListView(
            primary: false,
            // A drag here scrolls the gallery.
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 1; i <= 12; i++)
                TTListRow(title: Text('${sample(context, 'Row', 'صف')} $i')),
            ],
          ),
        ),
      ),
    );
  }
}
