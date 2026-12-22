import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/clock_providers.dart';
import 'package:teamtasks/domain/models/user_model.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_avatar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_button.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_date_field.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_dialog.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_error_state.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_skeleton.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_text_field.dart';
import 'package:teamtasks/ui/core/design_system/tokens/tokens.dart';
import 'package:teamtasks/ui/features/settings/view_models/edit_profile_view_model.dart';
import 'package:teamtasks/ui/features/settings/views/widgets/settings_page.dart';

const double _avatarSize = 72;

/// The user's name, picture and birth date.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final profile = ref.watch(currentUserDataProvider);
    final account = ref.watch(authStateProvider).value;

    // An account without a profile document gets one on the first save.
    final user =
        profile.value ??
        (profile.hasValue && account != null
            ? UserModel(
                uid: account.uid,
                email: account.email ?? '',
                displayName: account.displayName ?? '',
              )
            : null);
    if (user != null) return _ProfileForm(user: user);

    return SettingsPage(
      title: l10n.stgProfile,
      children: [
        if (profile.hasError && !profile.isLoading)
          TTErrorState(
            message: l10n.stgProfileLoadError,
            fill: false,
            onRetry: () => ref.invalidate(currentUserDataProvider),
          )
        else
          const _ProfileSkeleton(),
      ],
    );
  }
}

class _ProfileSkeleton extends StatelessWidget {
  const _ProfileSkeleton();

  static const double _field = 48;

  @override
  Widget build(BuildContext context) => const TTSkeletonGroup(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TTSkeleton.circle(size: _avatarSize),
        SizedBox(height: AppSpace.x6),
        TTSkeleton.box(height: _field),
        SizedBox(height: AppSpace.x6),
        TTSkeleton.box(height: _field),
        SizedBox(height: AppSpace.x6),
        TTSkeleton.box(height: _field),
      ],
    ),
  );
}

/// Filled from the first [user] it gets. Later ones never touch the fields.
class _ProfileForm extends ConsumerStatefulWidget {
  const _ProfileForm({required this.user});

  final UserModel user;

  @override
  ConsumerState<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<_ProfileForm> {
  static final DateTime _earliestBirth = DateTime(1900);

  final _form = GlobalKey<FormState>();
  final _nameFocus = FocusNode();
  final _pictureFocus = FocusNode();
  late final TextEditingController _name;
  late final TextEditingController _picture;

  /// The picture on show. Follows the field with a delay, so that not every
  /// half-typed address is requested.
  late String _preview;
  Timer? _previewTimer;

  EditProfileViewModel get _viewModel =>
      ref.read(editProfileViewModelProvider.notifier);

  @override
  void initState() {
    super.initState();
    final user = widget.user;
    _name = TextEditingController(text: user.displayName);
    _picture = TextEditingController(text: user.pfp ?? '');
    _preview = _picture.text;
    // A provider may not change while widgets build.
    scheduleMicrotask(() {
      if (mounted) _viewModel.initFromUser(user);
    });
  }

  @override
  void dispose() {
    _previewTimer?.cancel();
    _name.dispose();
    _picture.dispose();
    _nameFocus.dispose();
    _pictureFocus.dispose();
    super.dispose();
  }

  void _onPictureChanged(String value) {
    _viewModel.onPfpChanged(value);
    _previewTimer?.cancel();
    _previewTimer = Timer(AppMotion.slow, () {
      if (mounted) setState(() => _preview = value);
    });
  }

  Future<void> _save() async {
    final l10n = context.l10n;
    if (!_form.currentState!.validate()) {
      final nameIsWrong =
          EditProfileViewModel.validateName(_name.text, l10n) != null;
      (nameIsWrong ? _nameFocus : _pictureFocus).requestFocus();
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final result = await _viewModel.save(
      displayName: _name.text,
      pfpUrl: _picture.text,
    );
    final feedback = result.feedback;
    if (!mounted || feedback == null) return;
    if (!result.ok) {
      final reason = feedback.message;
      return TTSnackbar.error(
        context,
        reason == null ? feedback.title : '${feedback.title}. $reason',
      );
    }
    TTSnackbar.success(context, feedback.title);
    final navigator = Navigator.of(context);
    if (navigator.canPop()) navigator.pop();
  }

  Future<void> _confirmDiscard() async {
    final l10n = context.l10n;
    final navigator = Navigator.of(context);
    final discard = await showTTConfirm(
      context,
      title: l10n.unsavedChangesTitle,
      message: l10n.unsavedChangesMessage,
      confirmLabel: l10n.unsavedChangesLeave,
      cancelLabel: l10n.unsavedChangesStay,
      destructive: true,
    );
    if (discard && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = ref.watch(editProfileViewModelProvider);
    final birthDate = state.initialized ? state.selectedDob : widget.user.dob;
    const gap = SizedBox(height: AppSpace.x6);

    return PopScope(
      canPop: !state.hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmDiscard());
      },
      child: Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: SettingsPage(
          title: l10n.stgProfile,
          action: TTButton(
            label: l10n.stgSave,
            size: TTButtonSize.lg,
            loading: state.isSaving,
            onPressed: state.hasChanges ? () => unawaited(_save()) : null,
          ),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: ValueListenableBuilder(
                valueListenable: _name,
                builder: (context, name, _) => TTAvatar(
                  name: name.text,
                  imageUrl: _preview,
                  size: _avatarSize,
                ),
              ),
            ),
            gap,
            TTTextField(
              label: l10n.stgNameLabel,
              controller: _name,
              focusNode: _nameFocus,
              maxLength: EditProfileViewModel.maxNameLength,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              validator: (value) =>
                  EditProfileViewModel.validateName(value, l10n),
              onChanged: _viewModel.onDisplayNameChanged,
            ),
            gap,
            TTTextField(
              label: l10n.stgPictureLabel,
              hint: 'https://',
              helper: l10n.stgPictureHelper,
              controller: _picture,
              focusNode: _pictureFocus,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.done,
              validator: (value) =>
                  EditProfileViewModel.validatePicture(value, l10n),
              onChanged: _onPictureChanged,
            ),
            gap,
            TTDateField(
              label: l10n.profileDobLabel,
              value: birthDate,
              placeholder: l10n.stgDobPlaceholder,
              showShortcuts: false,
              clock: ref.watch(clockProvider),
              firstDate: _earliestBirth,
              lastDate: ref.watch(clockProvider)(),
              onChanged: (date) => date == null
                  ? _viewModel.clearSelectedDob()
                  : _viewModel.setDob(date),
            ),
            gap,
            TTTextField(
              label: l10n.authFieldEmail,
              initialValue: widget.user.email,
              helper: l10n.stgEmailNote,
              enabled: false,
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
      ),
    );
  }
}
