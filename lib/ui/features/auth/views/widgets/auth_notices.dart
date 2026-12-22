import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/auth/view_models/action_result.dart';

String _textOf(ActionFeedback feedback) =>
    [feedback.title, ?feedback.message].join('\n');

/// For feedback that must survive its screen.
void showFeedbackSnack(ActionFeedback? feedback) {
  if (feedback == null) return;
  final failed = feedback.tone == FeedbackTone.error;
  TTSnackbar.showGlobal(
    failed ? _textOf(feedback) : feedback.title,
    tone: switch (feedback.tone) {
      FeedbackTone.success => TTSnackTone.success,
      FeedbackTone.error => TTSnackTone.error,
      FeedbackTone.info || FeedbackTone.warning => TTSnackTone.neutral,
    },
  );
}

/// The one banner of a screen: what its last action reported.
mixin AuthNotices<W extends StatefulWidget> on State<W> {
  final _noticeKey = GlobalKey();
  ActionFeedback? _notice;
  String? _language;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = context.l10n.localeName;
    // Its text is in the language it was reported in.
    if (_language != null && _language != language) _notice = null;
    _language = language;
  }

  void showNotice(ActionFeedback? feedback) {
    setState(() => _notice = feedback);
    if (feedback == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final banner = _noticeKey.currentContext;
      if (banner == null || !banner.mounted) return;
      Scrollable.ensureVisible(
        banner,
        duration: AppMotion.resolve(banner, AppMotion.base),
        curve: AppMotion.enter,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      ).ignore();
    });
  }

  Widget? get noticeBanner => switch (_notice) {
    null => null,
    final notice => _NoticeEntrance(
      key: _noticeKey,
      child: TTBanner(
        message: _textOf(notice),
        tone: switch (notice.tone) {
          FeedbackTone.success => TTBannerTone.positive,
          FeedbackTone.info => TTBannerTone.info,
          FeedbackTone.warning => TTBannerTone.caution,
          FeedbackTone.error => TTBannerTone.signal,
        },
      ),
    ),
  };
}

/// Slides a banner in once. It has its full height from the start, so that it
/// can be scrolled to right away; it leaves without motion.
class _NoticeEntrance extends StatelessWidget {
  const _NoticeEntrance({super.key, required this.child});

  static const double _distance = AppSpace.x2;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final distance = AppMotion.reduced(context) ? 0.0 : _distance;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: AppMotion.resolve(context, AppMotion.base),
      curve: AppMotion.enter,
      builder: (context, shown, child) => Transform.translate(
        offset: Offset(0, (shown - 1) * distance),
        child: Opacity(
          opacity: shown,
          // Announced when it appears, not when it has arrived.
          alwaysIncludeSemantics: true,
          child: child,
        ),
      ),
      child: child,
    );
  }
}
