import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_layout.dart';

class ColourTokens extends StatelessWidget {
  const ColourTokens({super.key});

  static String _hex(Color color) {
    final argb = color.toARGB32().toRadixString(16).padLeft(8, '0');
    final rgb = '#${argb.substring(2).toUpperCase()}';
    final opacity = (color.a * 100).round();
    return opacity == 100 ? rgb : '$rgb $opacity%';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final groups = <(String, List<(String, Color)>)>[
      (
        'Paper',
        [
          ('canvas', c.canvas),
          ('surface', c.surface),
          ('surfaceSunken', c.surfaceSunken),
          ('line', c.line),
          ('lineStrong', c.lineStrong),
          ('scrim', c.scrim),
        ],
      ),
      (
        'Ink',
        [
          ('textPrimary', c.textPrimary),
          ('textSecondary', c.textSecondary),
          ('textTertiary', c.textTertiary),
          ('focus', c.focus),
        ],
      ),
      (
        'Signal',
        [
          ('signal', c.signal),
          ('signalText', c.signalText),
          ('signalSubtle', c.signalSubtle),
          ('onSignal', c.onSignal),
        ],
      ),
      (
        'State',
        [
          ('positive', c.positive),
          ('positiveSubtle', c.positiveSubtle),
          ('caution', c.caution),
          ('cautionSubtle', c.cautionSubtle),
        ],
      ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, tokens) in groups)
          GalleryGroup(
            name,
            children: [
              for (final (token, color) in tokens)
                Row(
                  children: [
                    Container(
                      width: AppSpace.x14,
                      height: AppSpace.x8,
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: AppShape.controlRadius,
                        border: Border.all(color: c.line),
                      ),
                    ),
                    const SizedBox(width: AppSpace.x3),
                    Expanded(child: Text(token, style: context.type.body)),
                    Text(
                      _hex(color),
                      textDirection: TextDirection.ltr,
                      style: context.type.label.tabular,
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

/// The seven roles, always in both scripts.
class TypeTokens extends StatelessWidget {
  const TypeTokens({super.key});

  @override
  Widget build(BuildContext context) {
    final latin = AppType.forLocale(const Locale('en'), context.colors);
    final arabic = AppType.forLocale(const Locale('ar'), context.colors);
    final roles = <(String, TextStyle, TextStyle)>[
      ('display', latin.display, arabic.display),
      ('title', latin.title, arabic.title),
      ('heading', latin.heading, arabic.heading),
      ('body', latin.body, arabic.body),
      ('bodyStrong', latin.bodyStrong, arabic.bodyStrong),
      ('label', latin.label, arabic.label),
      ('caption', latin.caption, arabic.caption),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, en, ar) in roles)
          GalleryGroup(
            '$name  ${en.fontSize!.round()} / '
            '${(en.fontSize! * en.height!).round()}  '
            'w${en.fontWeight!.value}',
            children: [
              SizedBox(
                width: double.infinity,
                child: Text(
                  'Review the 24 open tasks',
                  style: en,
                  textDirection: TextDirection.ltr,
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: Text(
                  'راجع المهام المفتوحة وعددها 24',
                  style: ar,
                  textDirection: TextDirection.rtl,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class SpaceTokens extends StatelessWidget {
  const SpaceTokens({super.key});

  static const _spaces = [
    ('x1', AppSpace.x1),
    ('x2', AppSpace.x2),
    ('x3', AppSpace.x3),
    ('x4', AppSpace.x4),
    ('x5', AppSpace.x5),
    ('x6', AppSpace.x6),
    ('x8', AppSpace.x8),
    ('x10', AppSpace.x10),
    ('x14', AppSpace.x14),
  ];

  static const _radii = [
    ('control', AppShape.controlRadius),
    ('container', AppShape.containerRadius),
    ('sheet', AppShape.sheetRadius),
    ('dialog', AppShape.dialogRadius),
    ('pill', AppShape.pillRadius),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GalleryGroup(
          'Spacing',
          children: [
            for (final (name, size) in _spaces)
              Row(
                children: [
                  SizedBox(
                    width: AppSpace.x14 * 2,
                    child: Text(
                      '$name  ${size.round()}',
                      style: context.type.label.tabular,
                    ),
                  ),
                  Container(
                    width: size,
                    height: AppSpace.x2,
                    color: colors.textPrimary,
                  ),
                ],
              ),
          ],
        ),
        GalleryGroup(
          'TTPage: reading width, 720 at most',
          fullWidth: true,
          children: [
            TTPage(
              reading: true,
              child: Container(
                height: AppSpace.x8,
                decoration: BoxDecoration(
                  border: Border.all(color: colors.lineStrong),
                ),
              ),
            ),
          ],
        ),
        GalleryGroup(
          'Radius',
          children: [
            GalleryWrap(
              children: [
                for (final (name, radius) in _radii)
                  Column(
                    children: [
                      Container(
                        width: AppSpace.x14,
                        height: AppSpace.x14,
                        decoration: BoxDecoration(
                          borderRadius: radius,
                          border: Border.all(color: colors.lineStrong),
                        ),
                      ),
                      const SizedBox(height: AppSpace.x1),
                      Text(name, style: context.type.caption),
                    ],
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class IconTokens extends StatelessWidget {
  const IconTokens({super.key});

  static const _icons = [
    ('today', AppIcons.today),
    ('todaySelected', AppIcons.todaySelected),
    ('tasks', AppIcons.tasks),
    ('tasksSelected', AppIcons.tasksSelected),
    ('inbox', AppIcons.inbox),
    ('inboxSelected', AppIcons.inboxSelected),
    ('workspace', AppIcons.workspace),
    ('workspaceSelected', AppIcons.workspaceSelected),
    ('settings', AppIcons.settings),
    ('add', AppIcons.add),
    ('close', AppIcons.close),
    ('back', AppIcons.back),
    ('forward', AppIcons.forward),
    ('chevronDown', AppIcons.chevronDown),
    ('chevronEnd', AppIcons.chevronEnd),
    ('search', AppIcons.search),
    ('filter', AppIcons.filter),
    ('sort', AppIcons.sort),
    ('dragHandle', AppIcons.dragHandle),
    ('more', AppIcons.more),
    ('edit', AppIcons.edit),
    ('delete', AppIcons.delete),
    ('check', AppIcons.check),
    ('invite', AppIcons.invite),
    ('send', AppIcons.send),
    ('link', AppIcons.link),
    ('eye', AppIcons.eye),
    ('eyeOff', AppIcons.eyeOff),
    ('refresh', AppIcons.refresh),
    ('logout', AppIcons.logout),
    ('calendar', AppIcons.calendar),
    ('clock', AppIcons.clock),
    ('user', AppIcons.user),
    ('users', AppIcons.users),
    ('role', AppIcons.role),
    ('comment', AppIcons.comment),
    ('checklist', AppIcons.checklist),
    ('bell', AppIcons.bell),
    ('language', AppIcons.language),
    ('theme', AppIcons.theme),
    ('lock', AppIcons.lock),
    ('mail', AppIcons.mail),
    ('warning', AppIcons.warning),
    ('info', AppIcons.info),
    ('error', AppIcons.error),
    ('offline', AppIcons.offline),
  ];

  @override
  Widget build(BuildContext context) {
    return GalleryGroup(
      'Outlined; filled only for the selected destination',
      children: [
        GalleryWrap(
          children: [
            for (final (name, icon) in _icons)
              Column(
                children: [
                  Icon(icon, size: AppIconSizes.lg),
                  const SizedBox(height: AppSpace.x1),
                  Text(name, style: context.type.caption),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
