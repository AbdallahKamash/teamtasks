import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

/// Picks the sample text for the gallery's current language.
String sample(BuildContext context, String english, String arabic) =>
    context.isRtl ? arabic : english;

/// Names a group of samples.
class GalleryGroup extends StatelessWidget {
  const GalleryGroup(
    this.name, {
    super.key,
    required this.children,
    this.fullWidth = false,
  });

  final String name;
  final List<Widget> children;

  /// Whether the samples bring their own page margin.
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final margin = EdgeInsets.symmetric(
      horizontal: AppBreakpoints.margin(context),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.x6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: margin,
            child: Text(name, style: context.type.caption),
          ),
          const SizedBox(height: AppSpace.x2),
          if (fullWidth)
            ...children
          else
            Padding(
              padding: margin,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (i, child) in children.indexed) ...[
                    if (i > 0) const SizedBox(height: AppSpace.x3),
                    child,
                  ],
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Samples side by side, wrapping.
class GalleryWrap extends StatelessWidget {
  const GalleryWrap({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpace.x4,
    runSpacing: AppSpace.x3,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: children,
  );
}

/// Holds the value of an interactive sample.
class GalleryState<T> extends StatefulWidget {
  const GalleryState({super.key, required this.initial, required this.builder});

  final T initial;
  final Widget Function(T value, ValueChanged<T> onChanged) builder;

  @override
  State<GalleryState<T>> createState() => _GalleryStateState<T>();
}

class _GalleryStateState<T> extends State<GalleryState<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(_value, (value) => setState(() => _value = value));
}
