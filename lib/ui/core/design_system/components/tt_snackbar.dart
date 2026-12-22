import 'dart:async';

import 'package:flutter/semantics.dart' show Assertiveness, SemanticsService;
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/adaptive_scaffold.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';

enum TTSnackTone { neutral, success, error }

/// The app's one transient message: a strip above the bottom bar.
///
/// Messages queue and show one at a time. They outlive navigation, because the
/// root messenger holds them.
abstract final class TTSnackbar {
  /// Install as `MaterialApp.scaffoldMessengerKey`. Once it is there, every
  /// message goes through it, and [showGlobal] works.
  static final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>(debugLabel: 'TTSnackbar');

  static const Duration _plain = Duration(seconds: 4);
  static const Duration _error = Duration(seconds: 6);

  /// Long enough to read the message, decide and reach the button.
  static const Duration _withAction = Duration(seconds: 8);

  static void show(
    BuildContext context,
    String message, {
    TTSnackTone tone = TTSnackTone.neutral,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) => _enqueue(
    messengerKey.currentState ?? ScaffoldMessenger.of(context),
    message,
    tone: tone,
    actionLabel: actionLabel,
    onAction: onAction,
    duration: duration,
  );

  static void success(BuildContext context, String message) =>
      show(context, message, tone: TTSnackTone.success);

  static void error(
    BuildContext context,
    String message, {
    String? actionLabel,
    VoidCallback? onAction,
  }) => show(
    context,
    message,
    tone: TTSnackTone.error,
    actionLabel: actionLabel,
    onAction: onAction,
  );

  /// Offers to take back what was just done.
  static void undo(
    BuildContext context,
    String message, {
    required VoidCallback onUndo,
  }) => show(
    context,
    message,
    actionLabel: context.l10n.undoLabel,
    onAction: onUndo,
  );

  /// Shows a message from code that has no [BuildContext], such as a view model
  /// or a late async error. Returns false when [messengerKey] is not installed.
  static bool showGlobal(
    String message, {
    TTSnackTone tone = TTSnackTone.neutral,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    final messenger = messengerKey.currentState;
    if (messenger == null) return false;
    _enqueue(
      messenger,
      message,
      tone: tone,
      actionLabel: actionLabel,
      onAction: onAction,
      duration: duration,
    );
    return true;
  }

  static void _enqueue(
    ScaffoldMessengerState messenger,
    String message, {
    required TTSnackTone tone,
    required String? actionLabel,
    required VoidCallback? onAction,
    required Duration? duration,
  }) {
    assert(
      (actionLabel == null) == (onAction == null),
      'An action needs both a label and a callback.',
    );
    final hasAction = actionLabel != null;
    messenger.showSnackBar(
      SnackBar(
        // The content draws the strip, so that its colours follow the theme it
        // is shown in, not the one it was queued in.
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        margin: EdgeInsets.zero,
        behavior: SnackBarBehavior.floating,
        dismissDirection: DismissDirection.horizontal,
        duration:
            duration ??
            (hasAction
                ? _withAction
                : tone == TTSnackTone.error
                ? _error
                : _plain),
        // Flutter keeps a snackbar with an action until it is dismissed, which
        // would block the queue. Keep it only for assistive navigation, where
        // a timed button may be out of reach.
        persist:
            hasAction && MediaQuery.accessibleNavigationOf(messenger.context),
        content: _SnackStrip(
          message: message,
          tone: tone,
          actionLabel: actionLabel,
          onAction: onAction,
          announcement: _Announcement(),
        ),
      ),
      snackBarAnimationStyle: AppMotion.reduced(messenger.context)
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: AppMotion.base,
              reverseDuration: AppMotion.fast,
            ),
    );
  }
}

/// Every mounted [Scaffold] builds the current snackbar; only the first one
/// may announce it.
class _Announcement {
  bool done = false;
}

class _SnackStrip extends StatefulWidget {
  const _SnackStrip({
    required this.message,
    required this.tone,
    required this.actionLabel,
    required this.onAction,
    required this.announcement,
  });

  static const double _maxWidth = 560;
  static const double _minHeight = 48;

  final String message;
  final TTSnackTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;
  final _Announcement announcement;

  @override
  State<_SnackStrip> createState() => _SnackStripState();
}

class _SnackStripState extends State<_SnackStrip> {
  bool _acted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _announce();
  }

  /// The snackbar is a live region, which Android reads by itself. Platforms
  /// without live regions support announcements instead.
  void _announce() {
    if (widget.announcement.done || !MediaQuery.supportsAnnounceOf(context)) {
      return;
    }
    widget.announcement.done = true;
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        widget.message,
        Directionality.of(context),
        assertiveness: widget.tone == TTSnackTone.error
            ? Assertiveness.assertive
            : Assertiveness.polite,
      ),
    );
  }

  void _act() {
    if (_acted) return;
    _acted = true;
    ScaffoldMessenger.of(
      context,
    ).hideCurrentSnackBar(reason: SnackBarClosedReason.action);
    widget.onAction!();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final type = context.type;
    final margin = AppBreakpoints.margin(context);
    final (background, foreground, icon) = switch (widget.tone) {
      TTSnackTone.neutral => (colors.textPrimary, colors.canvas, null),
      TTSnackTone.success => (
        colors.textPrimary,
        colors.canvas,
        AppIcons.check,
      ),
      TTSnackTone.error => (colors.signal, colors.onSignal, AppIcons.error),
    };

    final strip = Material(
      color: background,
      borderRadius: AppShape.controlRadius,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _SnackStrip._minHeight),
        child: Padding(
          padding: EdgeInsetsDirectional.only(
            start: AppSpace.x4,
            end: widget.actionLabel == null ? AppSpace.x4 : AppSpace.x1,
          ),
          child: OverflowBar(
            alignment: MainAxisAlignment.spaceBetween,
            overflowAlignment: OverflowBarAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpace.x3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: AppIconSizes.md, color: foreground),
                      const SizedBox(width: AppSpace.x3),
                    ],
                    Flexible(
                      child: Text(
                        widget.message,
                        style: type.body.copyWith(color: foreground),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.actionLabel != null)
                TextButton(
                  onPressed: withSelectionHaptic(_act),
                  style: ButtonStyle(
                    foregroundColor: WidgetStatePropertyAll(foreground),
                    overlayColor: ttOverlay(foreground),
                    splashFactory: NoSplash.splashFactory,
                    tapTargetSize: MaterialTapTargetSize.padded,
                    side: WidgetStateProperty.resolveWith(
                      (states) => states.contains(WidgetState.focused)
                          ? BorderSide(
                              color: foreground,
                              width: TTFocusRing.width,
                            )
                          : BorderSide.none,
                    ),
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: AppSpace.x3),
                    ),
                  ),
                  child: Text(widget.actionLabel!),
                ),
            ],
          ),
        ),
      ),
    );

    return Padding(
      // Lines the strip up with the page, not with the side navigation.
      padding: EdgeInsetsDirectional.only(
        start: AdaptiveScaffold.sideWidthOf(context) + margin,
        end: margin,
        bottom: AppSpace.x3,
      ),
      child: Align(
        alignment: AlignmentDirectional.bottomStart,
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _SnackStrip._maxWidth),
          child: context.windowClass == WindowClass.compact
              ? SizedBox(width: double.infinity, child: strip)
              : strip,
        ),
      ),
    );
  }
}
