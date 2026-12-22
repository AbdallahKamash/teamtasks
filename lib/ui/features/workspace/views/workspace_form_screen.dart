import 'dart:async';

import 'package:firebase_core/firebase_core.dart' show FirebaseException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/workspace_providers.dart';
import 'package:teamtasks/data/services/firestore_timeouts.dart';
import 'package:teamtasks/domain/models/workspace_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/router/app_routes.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_banner.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_empty_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_page.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_top_bar.dart';
import 'package:teamtasks/ui/core/design_system/components/workspace_plate.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/core/utils/app_haptics.dart';
import 'package:teamtasks/ui/features/workspace/view_models/workspace_form_view_model.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/color_picker/workspace_color_field.dart';
import 'package:teamtasks/ui/features/workspace/views/widgets/color_picker/workspace_palette.dart';

/// Creates a workspace, or edits the one with [workspaceId].
class WorkspaceFormScreen extends StatelessWidget {
  const WorkspaceFormScreen({super.key, this.workspaceId});

  /// Null to create one.
  final String? workspaceId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final id = workspaceId;
    return Scaffold(
      appBar: TTTopBar.small(
        title: id == null ? l10n.wspNewTitle : l10n.editWorkspaceTitle,
        reading: true,
      ),
      body: id == null
          ? const _Form()
          : _Edit(key: ValueKey(id), workspaceId: id),
    );
  }
}

/// The form once the workspace is here and the user may edit it, else why not.
class _Edit extends ConsumerWidget {
  const _Edit({super.key, required this.workspaceId});

  final String workspaceId;

  /// Reading a workspace one is not a member of is refused, whether or not it
  /// exists.
  static bool _isGone(Object? error) =>
      error is NotAWorkspaceMember ||
      error is FirebaseException &&
          const {'permission-denied', 'not-found'}.contains(error.code);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final details = ref.watch(workspaceContextProvider(workspaceId));
    final loaded = details.value;

    Widget message(IconData icon, String title, String message) => TTEmptyState(
      icon: icon,
      title: title,
      message: message,
      actionLabel: l10n.wspGoToWorkspace,
      onAction: () => context.go(AppRoutes.workspace),
    );
    if (_isGone(details.error) || (loaded != null && loaded.me == null)) {
      return message(
        AppIcons.workspace,
        l10n.wspGoneTitle,
        l10n.wspGoneMessage,
      );
    }
    // Before the error: a refresh that fails does not take the form away.
    if (loaded != null) {
      return loaded.permissions.workspace.edit
          ? _Form(workspace: loaded.workspace)
          : message(
              AppIcons.lock,
              l10n.wspReadOnlyTitle,
              l10n.wspReadOnlyMessage,
            );
    }

    void retry() => ref
      ..invalidate(workspacesProvider)
      ..invalidate(workspaceMembersProvider(workspaceId))
      ..invalidate(rolePermissionsProvider(workspaceId))
      ..invalidate(workspaceContextProvider(workspaceId));
    return details.hasError && !details.isLoading
        ? TTErrorState(message: l10n.wspLoadError, onRetry: retry)
        : _Loading(onRetry: retry);
  }
}

/// The fields that can be wrong, in the order they appear.
enum _Field { name, description }

class _Form extends ConsumerStatefulWidget {
  const _Form({this.workspace});

  /// The workspace to edit, live. Null to create one.
  final WorkspaceModel? workspace;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  static const double _plateSize = 48;

  /// Below this height of the page, at 100% text, a pinned button would leave no room for
  /// the field being typed in.
  static const double _minPinnedHeight = 180;
  static final WorkspaceDetails _blank = WorkspaceDetails(
    name: '',
    description: '',
    color: WorkspaceColor.values.first.color,
  );

  final _name = TextEditingController();
  final _description = TextEditingController();
  final _nameFocus = FocusNode();
  final _descriptionFocus = FocusNode();

  /// What the fields started from.
  late WorkspaceDetails _seed;
  late Color _color;

  /// The fields whose mistakes are shown: those the user has left, and both
  /// after an attempt to save.
  final _checked = <_Field>{};
  String? _error;
  bool _wasDirty = false;
  bool _saved = false;

  WorkspaceFormViewModelProvider get _provider =>
      workspaceFormViewModelProvider(widget.workspace?.id);

  WorkspaceDetails get _details => WorkspaceDetails(
    name: _name.text,
    description: _description.text,
    color: _color,
  );

  bool get _isDirty => _details != _seed;

  @override
  void initState() {
    super.initState();
    _fill();
    _name.addListener(_onTyped);
    _description.addListener(_onTyped);
    _nameFocus.addListener(() => _onFocus(_nameFocus, _Field.name));
    _descriptionFocus.addListener(
      () => _onFocus(_descriptionFocus, _Field.description),
    );
  }

  @override
  void didUpdateWidget(_Form old) {
    super.didUpdateWidget(old);
    // Somebody else changed the workspace. A form in which nothing was touched
    // shows that; otherwise what the user typed stays.
    if (old.workspace == widget.workspace || _isDirty || _saved) return;
    if (ref.read(_provider)) return;
    // Not during the build: the text fields listen to the controllers.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_isDirty) setState(_fill);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _nameFocus.dispose();
    _descriptionFocus.dispose();
    super.dispose();
  }

  void _fill() {
    final workspace = widget.workspace;
    final seed = _seed = workspace == null
        ? _blank
        : WorkspaceDetails.of(workspace);
    _color = seed.color;
    _name.text = seed.name;
    _description.text = seed.description;
  }

  /// Whether the back gesture has to ask is decided before it starts, so this
  /// follows every keystroke.
  void _onTyped() {
    if (_checked.isNotEmpty || _isDirty != _wasDirty) setState(() {});
  }

  void _onFocus(FocusNode node, _Field field) {
    if (!node.hasFocus && mounted) setState(() => _checked.add(field));
  }

  String? _errorOf(_Field field) {
    final l10n = context.l10n;
    // Counted as the security rules do, which see an emoji as several.
    String? limit(String text, int max) =>
        text.runes.length > max ? l10n.wspTooLong(max) : null;
    return switch (field) {
      _Field.name when _name.text.trim().isEmpty => l10n.wspNameRequired,
      _Field.name => limit(_name.text.trim(), kWorkspaceNameMaxLength),
      _Field.description => limit(
        _description.text.trim(),
        kWorkspaceDescriptionMaxLength,
      ),
    };
  }

  Future<void> _submit() async {
    if (_saved || ref.read(_provider)) return;
    setState(() {
      _error = null;
      _checked.addAll(_Field.values);
    });
    final invalid = _Field.values
        .where((field) => _errorOf(field) != null)
        .firstOrNull;
    if (invalid != null) {
      unawaited(AppHaptics.light());
      // The field scrolls itself into view.
      switch (invalid) {
        case _Field.name:
          _nameFocus.requestFocus();
        case _Field.description:
          _descriptionFocus.requestFocus();
      }
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    final isNew = widget.workspace == null;
    final viewModel = ref.read(_provider.notifier);
    final result = await (isNew
        ? viewModel.create(_details)
        : viewModel.save(_details, seed: _seed));
    if (!mounted) return;
    if (!result.ok) {
      final feedback = result.feedback;
      if (feedback != null) {
        setState(() => _error = '${feedback.title}. ${feedback.message}');
      }
      return;
    }
    setState(() => _saved = true);
    final l10n = context.l10n;
    if (isNew) {
      unawaited(AppHaptics.medium());
      TTSnackbar.show(
        context,
        l10n.workspaceCreatedToast,
        tone: TTSnackTone.success,
      );
      context.go(AppRoutes.today);
    } else {
      TTSnackbar.success(context, l10n.workspaceUpdatedToast);
      _leave();
    }
  }

  /// A page opened from a link has nothing below it.
  void _leave() =>
      context.canPop() ? context.pop() : context.go(AppRoutes.workspace);

  Future<void> _confirmLeave() async {
    if (ref.read(_provider)) return;
    final l10n = context.l10n;
    final discard = await showTTConfirm(
      context,
      title: l10n.unsavedChangesTitle,
      message: l10n.wspDiscardMessage,
      confirmLabel: l10n.wspDiscard,
      cancelLabel: l10n.wspKeepEditing,
      destructive: true,
    );
    if (discard && mounted) _leave();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isBusy = ref.watch(_provider);
    final isCompact = context.windowClass == WindowClass.compact;
    final isDirty = _wasDirty = _isDirty;
    final submit = TTButton(
      label: widget.workspace == null ? l10n.wspCreate : l10n.wspSave,
      size: isCompact ? TTButtonSize.lg : TTButtonSize.md,
      expand: isCompact,
      loading: isBusy,
      onPressed: () => unawaited(_submit()),
    );
    return PopScope(
      canPop: _saved || (!isDirty && !isBusy),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmLeave());
      },
      // The keyboard has been taken off the height already.
      child: LayoutBuilder(
        builder: (context, constraints) => _page(
          context,
          submit: submit,
          isEnabled: !isBusy,
          isPinned:
              isCompact &&
              constraints.maxHeight >=
                  MediaQuery.textScalerOf(context).scale(_minPinnedHeight),
        ),
      ),
    );
  }

  Widget _page(
    BuildContext context, {
    required Widget submit,
    required bool isEnabled,
    required bool isPinned,
  }) {
    final colors = context.colors;
    final error = _error == null
        ? null
        : TTBanner(message: _error!, tone: TTBannerTone.signal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isPinned) ?error,
        Expanded(
          // The banner changes sides when the keyboard opens: the fields stay.
          key: const ValueKey('fields'),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: TTPage(
              reading: true,
              child: Padding(
                padding: const EdgeInsets.only(
                  top: AppSpace.x4,
                  bottom: AppSpace.x10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ..._fields(context, isEnabled: isEnabled),
                    if (!isPinned) ...[
                      const SizedBox(height: AppSpace.x8),
                      submit,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (isPinned) ...[
          ?error,
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.canvas,
              border: Border(top: BorderSide(color: colors.line)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: AppBreakpoints.margin(context),
                  vertical: AppSpace.x3,
                ),
                child: submit,
              ),
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _fields(BuildContext context, {required bool isEnabled}) {
    final l10n = context.l10n;
    final label = context.type.label;
    final labelHeight = MediaQuery.textScalerOf(
      context,
    ).scale(label.fontSize! * label.height!);
    String? shownError(_Field field) =>
        _checked.contains(field) ? _errorOf(field) : null;

    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            // Beside the field's box, below its label.
            padding: EdgeInsets.only(top: labelHeight + AppSpace.x2),
            child: ExcludeSemantics(
              child: ListenableBuilder(
                listenable: _name,
                builder: (context, _) => WorkspacePlate(
                  name: _name.text,
                  color: _color,
                  logoUrl: widget.workspace?.logoUrl,
                  size: _plateSize,
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpace.x3),
          Expanded(
            child: TTTextField(
              label: l10n.workspaceNameLabel,
              hint: l10n.workspaceNameHint,
              controller: _name,
              focusNode: _nameFocus,
              enabled: isEnabled,
              autofocus: widget.workspace == null,
              errorText: shownError(_Field.name),
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              maxLength: kWorkspaceNameMaxLength,
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpace.x5),
      TTTextField(
        label: l10n.workspaceDescriptionLabel,
        controller: _description,
        focusNode: _descriptionFocus,
        enabled: isEnabled,
        errorText: shownError(_Field.description),
        keyboardType: TextInputType.multiline,
        textInputAction: TextInputAction.newline,
        textCapitalization: TextCapitalization.sentences,
        minLines: 3,
        maxLines: null,
        maxLength: kWorkspaceDescriptionMaxLength,
      ),
      const SizedBox(height: AppSpace.x5),
      WorkspaceColorField(
        value: _color,
        current: widget.workspace == null ? null : _seed.color,
        onChanged: isEnabled ? (color) => setState(() => _color = color) : null,
      ),
    ];
  }
}

/// The outline of the form while it loads. Gives up after a while, so that a
/// request nobody answers does not look like progress for ever.
class _Loading extends StatefulWidget {
  const _Loading({required this.onRetry});

  final VoidCallback onRetry;

  @override
  State<_Loading> createState() => _LoadingState();
}

class _LoadingState extends State<_Loading> {
  static const double _fieldHeight = 48;
  static const double _descriptionHeight = 96;
  static const double _labelWidth = 96;

  Timer? _timer;
  bool _gaveUp = false;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() => _timer = Timer(
    kFirestoreReadTimeout,
    () => setState(() => _gaveUp = true),
  );

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_gaveUp) {
      return TTErrorState(
        message: context.l10n.wspLoadError,
        onRetry: () {
          setState(() => _gaveUp = false);
          _start();
          widget.onRetry();
        },
      );
    }
    return const TTSkeletonGroup(
      child: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: TTPage(
          reading: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpace.x2,
            children: [
              SizedBox(height: AppSpace.x2),
              TTSkeleton.line(width: _labelWidth),
              TTSkeleton.box(height: _fieldHeight, width: double.infinity),
              SizedBox(height: AppSpace.x3),
              TTSkeleton.line(width: _labelWidth),
              TTSkeleton.box(
                height: _descriptionHeight,
                width: double.infinity,
              ),
              SizedBox(height: AppSpace.x3),
              TTSkeleton.line(width: _labelWidth),
              TTSkeleton.box(height: _fieldHeight, width: double.infinity),
            ],
          ),
        ),
      ),
    );
  }
}
