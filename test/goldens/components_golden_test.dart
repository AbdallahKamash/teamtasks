@Tags(['golden'])
@TestOn('mac-os')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_data.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_feedback.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_inputs.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_structure.dart';
import 'package:teamtasks/ui/features/design_gallery/views/widgets/gallery_tokens.dart';

import 'golden.dart';

/// Every section of the design gallery, which shows every component in every
/// state.
final _sections = <(String, Widget)>[
  ('colour', const ColourTokens()),
  ('type', const TypeTokens()),
  ('space', const SpaceTokens()),
  ('icons', const IconTokens()),
  ('status', const StatusSamples()),
  ('people', const PeopleSamples()),
  ('metadata', MetadataSamples(now: DateTime(2026, 12, 22, 12))),
  ('buttons', const ButtonSamples()),
  ('fields', const FieldSamples()),
  ('choices', const ChoiceSamples()),
  ('rows', const RowSamples()),
  ('tabs', const TabSamples()),
  ('scaffold', const ScaffoldSamples()),
  ('overlays', const OverlaySamples()),
  ('banners', const BannerSamples()),
  ('states', const StateSamples()),
];

void main() {
  for (final (name, section) in _sections) {
    for (final v in kGoldenVariants) {
      testWidgets('$name: ${v.name}', (tester) async {
        await tester.pumpGolden(
          section,
          locale: v.locale,
          brightness: v.brightness,
        );
        await tester.expectGolden('components/${name}_${v.name}');
      });
    }
  }
}
