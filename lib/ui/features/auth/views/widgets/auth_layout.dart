import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/ui/core/design_system/brand/brand_mark.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_icon_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_language_button.dart';
import 'package:teamtasks/ui/features/auth/views/widgets/auth_navigation.dart';

/// The page every sign-in and onboarding screen is set on: the mark and the
/// language switch at the top, then one column flush to its start edge.
///
/// Everything scrolls together, so that the keyboard and large text leave no
/// part out of reach.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    this.title,
    this.message,
    this.notice,
    this.backTo,
    this.showMark = true,
    this.footer,
    required this.children,
  });

  static const double maxWidth = 440;

  /// The share of a large window left blank above the column.
  static const double _topShare = 0.12;

  final String? title;
  final String? message;

  /// A banner between the heading and the content. It reaches past the column,
  /// so that its own margin lines its text up with the rest.
  final Widget? notice;

  /// Shows a back button. The route to fall back on when there is nothing to
  /// go back to; system back follows it too.
  final String? backTo;
  final bool showMark;

  /// Kept at the bottom of a phone screen, and under [children] on larger ones.
  final Widget? footer;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final page = Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: _content(context, constraints.maxHeight),
            ),
          ),
        ),
      ),
    );

    final back = backTo;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value:
          Theme.of(context).appBarTheme.systemOverlayStyle ??
          (Theme.of(context).brightness == Brightness.dark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark),
      child: back == null
          ? page
          : PopScope(
              canPop: context.canPop(),
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) leaveAuthScreen(context, fallback: back);
              },
              child: page,
            ),
    );
  }

  Widget _content(BuildContext context, double height) {
    final compact = context.windowClass == WindowClass.compact;
    final top = compact
        ? AppSpace.x8
        : math.max(AppSpace.x8, height * _topShare);

    final main = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Header(backTo: backTo, showMark: showMark),
        SizedBox(height: top),
        if (title != null || message != null)
          _column(context, [
            if (title != null)
              Semantics(
                header: true,
                child: Text(title!, style: context.type.display),
              ),
            if (message != null) ...[
              const SizedBox(height: AppSpace.x2),
              Text(
                message!,
                style: context.type.body.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
          ]),
        if (notice != null)
          Padding(
            padding: const EdgeInsets.only(top: AppSpace.x5),
            child: _capped(context, notice!),
          ),
        if (title != null || message != null || notice != null)
          const SizedBox(height: AppSpace.x6),
        _column(context, children),
      ],
    );

    final end = footer == null
        ? null
        : Padding(
            padding: EdgeInsets.only(top: compact ? AppSpace.x8 : AppSpace.x10),
            child: _column(context, [footer!]),
          );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.x6),
      child: Column(
        mainAxisAlignment: compact
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [main, ?end],
      ),
    );
  }

  Widget _column(BuildContext context, List<Widget> children) => _capped(
    context,
    Padding(
      padding: EdgeInsets.symmetric(horizontal: AppBreakpoints.margin(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    ),
  );

  /// The width of the column with the page margins on either side of it.
  Widget _capped(BuildContext context, Widget child) => Align(
    alignment: Alignment.topCenter,
    heightFactor: 1,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: maxWidth + 2 * AppBreakpoints.margin(context),
      ),
      child: SizedBox(width: double.infinity, child: child),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.backTo, required this.showMark});

  static const double _markSize = 24;

  final String? backTo;
  final bool showMark;

  @override
  Widget build(BuildContext context) {
    final margin = AppBreakpoints.margin(context);
    final back = backTo;
    return Padding(
      padding: EdgeInsetsDirectional.only(
        // The glyphs, not their targets, sit on the margins.
        start: back == null ? margin : margin - TTTopBar.iconInset,
        end: margin - AuthLanguageButton.inset,
        top: AppSpace.x1,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: TTTopBar.minHeight),
        child: Row(
          children: [
            if (back != null) ...[
              TTIconButton(
                icon: AppIcons.back,
                label: MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: () => leaveAuthScreen(context, fallback: back),
              ),
              const SizedBox(width: AppSpace.x1),
            ],
            if (showMark) const BrandMark(size: _markSize),
            const Spacer(),
            const Flexible(flex: 0, child: AuthLanguageButton()),
          ],
        ),
      ),
    );
  }
}
