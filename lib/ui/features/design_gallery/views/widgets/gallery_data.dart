import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/domain/models/task_enums.dart';
import 'package:teamtasks/ui/core/design_system/components/avatar_stack.dart';
import 'package:teamtasks/ui/core/design_system/components/due_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/priority_mark.dart';
import 'package:teamtasks/ui/core/design_system/components/review_chain.dart';
import 'package:teamtasks/ui/core/design_system/components/status_glyph.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_counter.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_progress.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_tag.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_layout.dart';

class StatusSamples extends StatelessWidget {
  const StatusSamples({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GalleryGroup(
          'StatusGlyph 16 and 24, StatusLabel',
          children: [
            for (final status in TaskStatus.values)
              Row(
                children: [
                  StatusGlyph(status: status),
                  const SizedBox(width: AppSpace.x3),
                  StatusGlyph(status: status, size: AppIconSizes.lg),
                  const SizedBox(width: AppSpace.x5),
                  Expanded(child: StatusLabel(status: status)),
                ],
              ),
          ],
        ),
        GalleryGroup(
          'ReviewChain',
          fullWidth: true,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppBreakpoints.margin(context),
              ),
              child: ReviewChain(
                currentIndex: 2,
                stops: [
                  ChainStop(
                    label: sample(context, 'Assigned', 'مُسندة'),
                    person: sample(context, 'Omar', 'عمر'),
                    glyphStatus: TaskStatus.assigned,
                  ),
                  ChainStop(
                    label: sample(context, 'Submitted', 'مُسلّمة'),
                    glyphStatus: TaskStatus.submittedForReview,
                  ),
                  ChainStop(
                    label: sample(context, 'In review', 'قيد المراجعة'),
                    person: sample(context, 'Sara', 'سارة'),
                    glyphStatus: TaskStatus.underReview,
                  ),
                  ChainStop(
                    label: sample(context, 'Completed', 'مكتملة'),
                    glyphStatus: TaskStatus.completed,
                  ),
                ],
              ),
            ),
          ],
        ),
        GalleryGroup(
          'PriorityMark',
          children: [
            for (final priority in TaskPriority.values)
              PriorityMark(priority: priority, showLabel: true),
          ],
        ),
      ],
    );
  }
}

class PeopleSamples extends StatelessWidget {
  const PeopleSamples({super.key});

  /// Colours a workspace admin might have picked.
  static const _plates = [
    ('Al Noor', Color(0xFF0B6E99)),
    ('Marketing', Color(0xFF7A3E9D)),
    ('مصنع الشرق', Color(0xFFF2C94C)),
  ];

  @override
  Widget build(BuildContext context) {
    final names = [
      sample(context, 'Sara Haddad', 'سارة حداد'),
      sample(context, 'Omar Aziz', 'عمر عزيز'),
      sample(context, 'Lina Karam', 'لينا كرم'),
      sample(context, 'Yusuf Salem', 'يوسف سالم'),
      sample(context, 'Huda Nasser', 'هدى ناصر'),
      sample(context, 'Rami Odeh', 'رامي عودة'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GalleryGroup(
          'TTAvatar',
          children: [
            GalleryWrap(
              children: [
                for (final (i, size) in const [24.0, 32.0, 40.0, 56.0].indexed)
                  TTAvatar(name: names[i], size: size),
              ],
            ),
          ],
        ),
        GalleryGroup(
          'AvatarStack',
          children: [
            AvatarStack(
              people: [for (final name in names) (name: name, imageUrl: null)],
            ),
          ],
        ),
        GalleryGroup(
          'WorkspacePlate',
          children: [
            GalleryWrap(
              children: [
                for (final (name, color) in _plates)
                  WorkspacePlate(name: name, color: color),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class MetadataSamples extends StatelessWidget {
  const MetadataSamples({super.key, this.now});

  /// The moment the due dates are counted from: the current one if null.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final now = this.now ?? DateTime.now();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GalleryGroup(
          'DueChip: overdue, today, soon, later, completed',
          children: [
            GalleryWrap(
              children: [
                for (final days in const [-3, 0, 1, 20])
                  DueChip(
                    dueAt: now.add(Duration(days: days)),
                    now: now,
                  ),
                DueChip(
                  dueAt: now.subtract(const Duration(days: 3)),
                  now: now,
                  completed: true,
                ),
              ],
            ),
          ],
        ),
        const GalleryGroup(
          'TTCounter',
          children: [
            GalleryWrap(
              children: [
                TTCounter(count: 4),
                TTCounter(count: 128),
                TTCounter(count: 4, signal: true),
                TTCounter(count: 128, signal: true),
              ],
            ),
          ],
        ),
        GalleryGroup(
          'TTTag',
          children: [
            GalleryWrap(
              children: [
                for (final tone in TTTagTone.values)
                  TTTag(label: tone.name, tone: tone),
                TTTag(
                  label: sample(context, 'Manager', 'مدير'),
                  icon: AppIcons.role,
                ),
              ],
            ),
          ],
        ),
        const GalleryGroup(
          'TTProgress',
          children: [
            TTProgress.bar(value: 0.35, semanticLabel: 'Bar sample'),
            GalleryWrap(
              children: [
                TTProgress.ring(value: 0, semanticLabel: 'Ring sample'),
                TTProgress.ring(value: 0.35, semanticLabel: 'Ring sample'),
                TTProgress.ring(value: 1, semanticLabel: 'Ring sample'),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
