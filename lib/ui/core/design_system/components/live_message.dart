import 'dart:async';

import 'package:flutter/semantics.dart' show Assertiveness, SemanticsService;
import 'package:material_ui/material_ui.dart';

/// Has [message] read out when it appears and when it changes. [child] draws
/// it, and nothing else that could be read.
///
/// A normal message waits for the screen reader to finish its sentence. An
/// [assertive] one interrupts, where the platform lets it; only errors should.
class LiveMessage extends StatefulWidget {
  const LiveMessage({
    super.key,
    required this.message,
    this.assertive = false,
    required this.child,
  });

  final String message;
  final bool assertive;
  final Widget child;

  @override
  State<LiveMessage> createState() => _LiveMessageState();
}

class _LiveMessageState extends State<LiveMessage> {
  String? _announced;

  @override
  Widget build(BuildContext context) {
    // One of the two, or the message would be read twice.
    final announces =
        widget.assertive && MediaQuery.supportsAnnounceOf(context);
    if (announces && _announced != widget.message) {
      _announced = widget.message;
      unawaited(
        SemanticsService.sendAnnouncement(
          View.of(context),
          widget.message,
          Directionality.of(context),
          assertiveness: Assertiveness.assertive,
        ),
      );
    }
    return Semantics(
      container: true,
      liveRegion: !announces,
      child: widget.child,
    );
  }
}
