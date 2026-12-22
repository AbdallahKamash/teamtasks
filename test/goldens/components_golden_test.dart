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
const _sections = <(String, Widget)>[
  ('colour', ColourTokens()),
  ('type', TypeTokens()),
  ('space', SpaceTokens()),
  ('icons', IconTokens()),
  ('status', StatusSamples()),
  ('people', PeopleSamples()),
  ('metadata', MetadataSamples()),
  ('buttons', ButtonSamples()),
  ('fields', FieldSamples()),
  ('choices', ChoiceSamples()),
  ('rows', RowSamples()),
  ('tabs', TabSamples()),
  ('scaffold', ScaffoldSamples()),
  ('overlays', OverlaySamples()),
  ('banners', BannerSamples()),
  ('states', StateSamples()),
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
