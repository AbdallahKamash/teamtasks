import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_checkbox.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_chip.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_date_field.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_radio.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_segmented.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_select.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_switch.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_layout.dart';

void _nothing() {}

class ButtonSamples extends StatelessWidget {
  const ButtonSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final label = sample(context, 'Approve', 'اعتماد');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final variant in TTButtonVariant.values)
          GalleryGroup(
            'TTButton ${variant.name}: sm, md, lg, icon, loading, disabled',
            children: [
              GalleryWrap(
                children: [
                  for (final size in TTButtonSize.values)
                    TTButton(
                      label: label,
                      variant: variant,
                      size: size,
                      onPressed: _nothing,
                    ),
                  TTButton(
                    label: label,
                    variant: variant,
                    icon: AppIcons.check,
                    onPressed: _nothing,
                  ),
                  TTButton(
                    label: label,
                    variant: variant,
                    loading: true,
                    onPressed: _nothing,
                  ),
                  TTButton(label: label, variant: variant, onPressed: null),
                ],
              ),
            ],
          ),
        GalleryGroup(
          'TTButton expand',
          children: [TTButton(label: label, expand: true, onPressed: _nothing)],
        ),
        const GalleryGroup(
          'TTIconButton',
          children: [
            GalleryWrap(
              children: [
                TTIconButton(
                  icon: AppIcons.edit,
                  label: 'Edit',
                  onPressed: _nothing,
                ),
                TTIconButton(
                  icon: AppIcons.edit,
                  label: 'Edit',
                  variant: TTButtonVariant.secondary,
                  onPressed: _nothing,
                ),
                TTIconButton(
                  icon: AppIcons.filter,
                  label: 'Filter',
                  selected: true,
                  onPressed: _nothing,
                ),
                TTIconButton(
                  icon: AppIcons.edit,
                  label: 'Edit',
                  onPressed: null,
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class FieldSamples extends StatelessWidget {
  const FieldSamples({super.key});

  @override
  Widget build(BuildContext context) {
    final people = [
      for (final (i, name) in [
        sample(context, 'Sara Haddad', 'سارة حداد'),
        sample(context, 'Omar Aziz', 'عمر عزيز'),
        sample(context, 'Lina Karam', 'لينا كرم'),
      ].indexed)
        TTOption(value: i, label: name),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GalleryGroup(
          'TTTextField: resting, helper and counter, error, password, disabled',
          children: [
            TTTextField(
              label: sample(context, 'Title', 'العنوان'),
              hint: sample(context, 'What needs doing', 'ما المطلوب'),
            ),
            TTTextField(
              label: sample(context, 'Notes', 'ملاحظات'),
              helper: sample(context, 'Everyone sees this', 'يراها الجميع'),
              maxLength: 200,
              minLines: 2,
              maxLines: 4,
            ),
            TTTextField(
              label: sample(context, 'Title', 'العنوان'),
              errorText: sample(context, 'Add a title', 'أضف عنوانًا'),
            ),
            TTTextField(
              label: sample(context, 'Password', 'كلمة المرور'),
              initialValue: 'mistara',
              obscure: true,
            ),
            TTTextField(
              label: sample(context, 'Workspace', 'مساحة العمل'),
              initialValue: sample(context, 'Al Noor', 'النور'),
              enabled: false,
            ),
          ],
        ),
        GalleryGroup(
          'TTSelect: placeholder, chosen',
          children: [
            for (final initial in const [null, 1])
              GalleryState<int?>(
                initial: initial,
                builder: (value, onChanged) => TTSelect<int>(
                  label: sample(context, 'Assignee', 'المسؤول'),
                  placeholder: sample(context, 'Choose a person', 'اختر شخصًا'),
                  options: people,
                  value: value,
                  onChanged: onChanged,
                  allowNone: true,
                ),
              ),
          ],
        ),
        GalleryGroup(
          'TTDateField',
          children: [
            GalleryState<DateTime?>(
              initial: null,
              builder: (value, onChanged) => TTDateField(
                label: sample(context, 'Due', 'تاريخ التسليم'),
                value: value,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class ChoiceSamples extends StatelessWidget {
  const ChoiceSamples({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GalleryGroup(
          'TTChip',
          fullWidth: true,
          children: [
            GalleryState<int>(
              initial: 0,
              builder: (value, onChanged) => TTChipRow(
                children: [
                  for (final (i, label) in [
                    sample(context, 'All', 'الكل'),
                    sample(context, 'Mine', 'مهامي'),
                    sample(context, 'Overdue', 'متأخرة'),
                    sample(context, 'In review', 'قيد المراجعة'),
                  ].indexed)
                    TTChip(
                      label: label,
                      count: i == 2 ? 3 : null,
                      selected: value == i,
                      onSelected: (_) => onChanged(i),
                    ),
                ],
              ),
            ),
          ],
        ),
        GalleryGroup(
          'TTSegmented',
          children: [
            GalleryState<int>(
              initial: 0,
              builder: (value, onChanged) => TTSegmented<int>(
                segments: [
                  TTSegment(value: 0, label: sample(context, 'List', 'قائمة')),
                  TTSegment(value: 1, label: sample(context, 'Board', 'لوحة')),
                ],
                selected: value,
                onChanged: onChanged,
              ),
            ),
          ],
        ),
        GalleryGroup(
          'TTSwitch, TTCheckbox, TTRadio',
          children: [
            GalleryState<bool>(
              initial: true,
              builder: (value, onChanged) => TTSwitch(
                value: value,
                onChanged: onChanged,
                label: sample(context, 'Reminders', 'التذكيرات'),
                subtitle: sample(
                  context,
                  'One hour before the due time',
                  'قبل ساعة من موعد التسليم',
                ),
              ),
            ),
            TTSwitch(
              value: false,
              onChanged: null,
              label: sample(context, 'Disabled', 'معطّل'),
            ),
            GalleryState<bool>(
              initial: false,
              builder: (value, onChanged) => TTCheckbox(
                value: value,
                onChanged: onChanged,
                label: sample(context, 'Check the stock', 'تحقق من المخزون'),
              ),
            ),
            GalleryState<int>(
              initial: 0,
              builder: (value, onChanged) => Column(
                children: [
                  for (final (i, label) in [
                    sample(context, 'Everyone', 'الجميع'),
                    sample(context, 'Managers only', 'المديرون فقط'),
                  ].indexed)
                    TTRadio<int>(
                      value: i,
                      groupValue: value,
                      onChanged: onChanged,
                      label: label,
                    ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
