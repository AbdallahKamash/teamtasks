import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_section_header.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_segmented.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/theme/app_theme.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_data.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_feedback.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_inputs.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_structure.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_tokens.dart';

/// A debug tool: every Mistara token and component on one page.
///
/// The controls change brightness, language and text size for the gallery only;
/// the app around it keeps its own settings. Its strings are not localised.
class DesignGalleryScreen extends StatefulWidget {
  const DesignGalleryScreen({super.key});

  @override
  State<DesignGalleryScreen> createState() => _DesignGalleryScreenState();
}

class _DesignGalleryScreenState extends State<DesignGalleryScreen> {
  static const _english = Locale('en');
  static const _arabic = Locale('ar');
  static const _textScales = [1.0, 1.3, 2.0];

  Brightness? _brightness;
  Locale? _locale;
  double _textScale = _textScales.first;

  @override
  Widget build(BuildContext context) {
    final brightness = _brightness ?? Theme.of(context).brightness;
    final locale =
        _locale ??
        (Localizations.localeOf(context).languageCode == 'ar'
            ? _arabic
            : _english);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _Controls(
              brightness: brightness,
              locale: locale,
              textScale: _textScale,
              onBrightness: (value) => setState(() => _brightness = value),
              onLocale: (value) => setState(() => _locale = value),
              onTextScale: (value) => setState(() => _textScale = value),
            ),
            Expanded(
              child: _LocalSettings(
                brightness: brightness,
                locale: locale,
                textScale: _textScale,
                child: const _GalleryPage(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.brightness,
    required this.locale,
    required this.textScale,
    required this.onBrightness,
    required this.onLocale,
    required this.onTextScale,
  });

  final Brightness brightness;
  final Locale locale;
  final double textScale;
  final ValueChanged<Brightness> onBrightness;
  final ValueChanged<Locale> onLocale;
  final ValueChanged<double> onTextScale;

  static const double _maxControlWidth = 280;

  @override
  Widget build(BuildContext context) {
    final controls = [
      TTSegmented<Brightness>(
        semanticLabel: 'Brightness',
        segments: const [
          TTSegment(value: Brightness.light, label: 'Light'),
          TTSegment(value: Brightness.dark, label: 'Dark'),
        ],
        selected: brightness,
        onChanged: onBrightness,
      ),
      TTSegmented<Locale>(
        semanticLabel: 'Direction',
        segments: const [
          TTSegment(value: _DesignGalleryScreenState._english, label: 'LTR'),
          TTSegment(value: _DesignGalleryScreenState._arabic, label: 'RTL'),
        ],
        selected: locale,
        onChanged: onLocale,
      ),
      TTSegmented<double>(
        semanticLabel: 'Text size',
        segments: [
          for (final scale in _DesignGalleryScreenState._textScales)
            TTSegment(value: scale, label: '$scale'),
        ],
        selected: textScale,
        onChanged: onTextScale,
      ),
    ];

    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: context.colors.line)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: AppBreakpoints.margin(context),
          vertical: AppSpace.x2,
        ),
        // The controls stay usable whatever the text size of the app.
        child: MediaQuery.withNoTextScaling(
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              spacing: AppSpace.x4,
              runSpacing: AppSpace.x2,
              children: [
                for (final control in controls)
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: _maxControlWidth,
                    ),
                    child: control,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Applies the chosen settings to [child] and to every sheet, dialog, menu and
/// snackbar opened from it, which is why it has its own navigator.
class _LocalSettings extends StatelessWidget {
  const _LocalSettings({
    required this.brightness,
    required this.locale,
    required this.textScale,
    required this.child,
  });

  final Brightness brightness;
  final Locale locale;
  final double textScale;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(textScale),
        platformBrightness: brightness,
      ),
      child: Localizations.override(
        context: context,
        locale: locale,
        child: Theme(
          data: brightness == Brightness.dark
              ? AppTheme.dark(locale)
              : AppTheme.light(locale),
          child: ScaffoldMessenger(
            child: HeroControllerScope.none(
              child: Navigator(
                onGenerateRoute: (_) =>
                    MaterialPageRoute<void>(builder: (_) => child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GalleryPage extends StatelessWidget {
  const _GalleryPage();

  static const List<(String, List<Widget>)> _sections = [
    ('Colour', [ColourTokens()]),
    ('Type', [TypeTokens()]),
    ('Space and shape', [SpaceTokens()]),
    ('Icons', [IconTokens()]),
    ('Status and priority', [StatusSamples()]),
    ('People and workspaces', [PeopleSamples()]),
    ('Metadata', [MetadataSamples()]),
    ('Buttons', [ButtonSamples()]),
    ('Fields', [FieldSamples()]),
    ('Choices', [ChoiceSamples()]),
    ('Rows', [RowSamples()]),
    ('Tabs and menus', [TabSamples()]),
    ('Adaptive scaffold', [ScaffoldSamples()]),
    ('Overlays', [OverlaySamples()]),
    ('Banners', [BannerSamples()]),
    ('Empty, error and loading', [StateSamples()]),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          const TTTopBar.large(
            title: 'Mistara',
            subtitle: 'Every token and component, in every state',
          ),
          for (final (title, children) in _sections)
            SliverMainAxisGroup(
              slivers: [
                TTStickySectionHeader(title: title),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpace.x5),
                  sliver: SliverList.list(children: children),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
