import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_list_row.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_sheet.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_layout.dart';

void _nothing() {}

class OverlaySamples extends StatelessWidget {
  const OverlaySamples({super.key});

  @override
  Widget build(BuildContext context) {
    TTButton open(String label, VoidCallback onPressed) => TTButton(
      label: label,
      onPressed: onPressed,
      variant: TTButtonVariant.secondary,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GalleryGroup(
          'showTTSheet, showTTDialog, showTTConfirm',
          children: [
            GalleryWrap(
              children: [
                open('Sheet', () => _openSheet(context)),
                open('Dialog', () => _openDialog(context)),
                open('Confirm', () => _confirm(context)),
                open('Destructive', () => _confirm(context, destructive: true)),
                open(
                  'Type to confirm',
                  () => _confirm(
                    context,
                    destructive: true,
                    typeToConfirm: sample(context, 'Al Noor', 'النور'),
                  ),
                ),
              ],
            ),
          ],
        ),
        GalleryGroup(
          'TTSnackbar',
          children: [
            GalleryWrap(
              children: [
                open(
                  'Neutral',
                  () => TTSnackbar.show(
                    context,
                    sample(context, 'Link copied', 'نُسخ الرابط'),
                  ),
                ),
                open(
                  'Success',
                  () => TTSnackbar.success(
                    context,
                    sample(context, 'Task approved', 'اعتُمدت المهمة'),
                  ),
                ),
                open(
                  'Error',
                  () => TTSnackbar.error(
                    context,
                    sample(
                      context,
                      'The task was not saved. Check your connection.',
                      'لم تُحفظ المهمة. تحقق من الاتصال.',
                    ),
                  ),
                ),
                open(
                  'Undo',
                  () => TTSnackbar.undo(
                    context,
                    sample(context, 'Task archived', 'أُرشفت المهمة'),
                    onUndo: _nothing,
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  static Future<void> _openSheet(BuildContext context) => showTTSheet<void>(
    context,
    useRootNavigator: false,
    title: sample(context, 'Assign to', 'إسناد إلى'),
    padded: false,
    builder: (context) => Column(
      children: [
        for (final name in [
          sample(context, 'Sara Haddad', 'سارة حداد'),
          sample(context, 'Omar Aziz', 'عمر عزيز'),
        ])
          TTListRow(title: Text(name), onTap: () => Navigator.pop(context)),
      ],
    ),
  );

  static Future<void> _openDialog(BuildContext context) => showTTDialog<void>(
    context,
    useRootNavigator: false,
    title: sample(context, 'Rename workspace', 'إعادة تسمية المساحة'),
    builder: (context) => TTTextField(label: sample(context, 'Name', 'الاسم')),
    actions: (context, {required stacked}) => [
      TTButton(
        label: sample(context, 'Save', 'حفظ'),
        expand: stacked,
        onPressed: () => Navigator.pop(context),
      ),
    ],
  );

  static Future<bool> _confirm(
    BuildContext context, {
    bool destructive = false,
    String? typeToConfirm,
  }) => showTTConfirm(
    context,
    useRootNavigator: false,
    title: destructive
        ? sample(context, 'Delete workspace', 'حذف مساحة العمل')
        : sample(context, 'Approve task', 'اعتماد المهمة'),
    message: destructive
        ? sample(
            context,
            'Every task and comment in it is deleted for everyone.',
            'تُحذف كل المهام والتعليقات فيها لدى الجميع.',
          )
        : sample(context, 'Omar is told right away.', 'سيُبلَّغ عمر فورًا.'),
    confirmLabel: destructive
        ? sample(context, 'Delete', 'حذف')
        : sample(context, 'Approve', 'اعتماد'),
    destructive: destructive,
    typeToConfirm: typeToConfirm,
  );
}

class BannerSamples extends StatelessWidget {
  const BannerSamples({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final tone in TTBannerTone.values)
          GalleryGroup(
            'TTBanner ${tone.name}',
            fullWidth: true,
            children: [
              TTBanner(
                tone: tone,
                message: switch (tone) {
                  TTBannerTone.info => sample(
                    context,
                    'You are viewing an archived task.',
                    'أنت تشاهد مهمة مؤرشفة.',
                  ),
                  TTBannerTone.caution => sample(
                    context,
                    'This task is due in two hours.',
                    'موعد هذه المهمة بعد ساعتين.',
                  ),
                  TTBannerTone.signal => sample(
                    context,
                    'Sara rejected this task: photos are missing.',
                    'رفضت سارة هذه المهمة: الصور ناقصة.',
                  ),
                  TTBannerTone.positive => sample(
                    context,
                    'Approved by Sara.',
                    'اعتمدتها سارة.',
                  ),
                  TTBannerTone.offline => sample(
                    context,
                    'You are offline. Changes are kept on this device.',
                    'أنت غير متصل. تُحفظ التغييرات على هذا الجهاز.',
                  ),
                },
                actionLabel: tone == TTBannerTone.signal
                    ? sample(context, 'Fix', 'تصحيح')
                    : null,
                onAction: tone == TTBannerTone.signal ? _nothing : null,
                onDismiss: tone == TTBannerTone.info ? _nothing : null,
              ),
            ],
          ),
      ],
    );
  }
}

class StateSamples extends StatelessWidget {
  const StateSamples({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GalleryGroup(
          'TTEmptyState',
          fullWidth: true,
          children: [
            TTEmptyState(
              icon: AppIcons.today,
              title: sample(
                context,
                'Nothing needs you today',
                'لا شيء ينتظرك اليوم',
              ),
              message: sample(
                context,
                'New tasks will appear here.',
                'ستظهر المهام الجديدة هنا.',
              ),
              actionLabel: sample(context, 'New task', 'مهمة جديدة'),
              onAction: _nothing,
            ),
          ],
        ),
        GalleryGroup(
          'TTErrorState',
          fullWidth: true,
          children: [
            TTErrorState(
              message: sample(
                context,
                'The tasks did not load',
                'تعذّر تحميل المهام',
              ),
              details: 'unavailable',
              onRetry: _nothing,
            ),
          ],
        ),
        const GalleryGroup(
          'TTSkeletonList',
          fullWidth: true,
          children: [TTSkeletonList(rows: 3)],
        ),
        const GalleryGroup(
          'TTSkeleton box, line, circle',
          children: [
            TTSkeletonGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TTSkeleton.box(height: AppSpace.x14),
                  SizedBox(height: AppSpace.x2),
                  TTSkeleton.line(width: 200),
                  SizedBox(height: AppSpace.x2),
                  TTSkeleton.circle(size: AppSpace.x10),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
