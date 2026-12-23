// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'TeamTasks';

  @override
  String get appTagline => 'Get tasks done, together';

  @override
  String get getStarted => 'Get started';

  @override
  String get switchLanguageArabic => 'العربية';

  @override
  String get switchLanguageEnglish => 'English';

  @override
  String get languageSystem => 'System';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get backTooltip => 'Back';

  @override
  String get closeLabel => 'Close';

  @override
  String get cancelLabel => 'Cancel';

  @override
  String get undoLabel => 'Undo';

  @override
  String get applyLabel => 'Apply';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get retryLabel => 'Retry';

  @override
  String get refreshLabel => 'Refresh';

  @override
  String get refreshShort => 'Retry';

  @override
  String get clearLabel => 'Clear';

  @override
  String get deleteLabel => 'Delete';

  @override
  String get addLabel => 'Add';

  @override
  String get allLabel => 'All';

  @override
  String get filterLabel => 'Filter';

  @override
  String get filterActiveLabel => 'Filter (active)';

  @override
  String get searchClearTooltip => 'Clear search';

  @override
  String get unexpectedErrorTitle => 'Something went wrong';

  @override
  String get unexpectedErrorMessage => 'Please try again in a moment.';

  @override
  String get renderErrorFallback => 'Could not display this section';

  @override
  String get authFieldName => 'Name';

  @override
  String get authFieldEmail => 'Email';

  @override
  String get authFieldPassword => 'Password';

  @override
  String get authFieldConfirmPassword => 'Confirm password';

  @override
  String get authRequiredFieldTitle => 'Required field';

  @override
  String authRequiredFieldMessage(String field) {
    return 'Enter $field to continue.';
  }

  @override
  String get authMissingFieldsTitle => 'Missing fields';

  @override
  String authMissingFieldsMessage(String fields) {
    return 'Complete: $fields.';
  }

  @override
  String get authInvalidEmailTitle => 'Invalid email address';

  @override
  String get authInvalidEmailMessage =>
      'Make sure it looks like name@example.com.';

  @override
  String get authWrongCredentialsTitle => 'Incorrect credentials';

  @override
  String get authWrongCredentialsMessage =>
      'The email or password is incorrect.';

  @override
  String get authUserDisabledTitle => 'Account disabled';

  @override
  String get authUserDisabledMessage =>
      'This account has been disabled. Contact support for help.';

  @override
  String get authEmailInUseTitle => 'Email already in use';

  @override
  String get authEmailInUseMessage =>
      'An account already exists with this email. Try signing in instead.';

  @override
  String get authWeakPasswordTitle => 'Weak password';

  @override
  String get authWeakPasswordMessage =>
      'Use at least 6 characters with a mix of letters and numbers.';

  @override
  String get authTooManyRequestsTitle => 'Too many attempts';

  @override
  String get authTooManyRequestsMessage =>
      'Sign-in is temporarily paused. Please wait a moment and try again.';

  @override
  String get authNoConnectionTitle => 'No connection';

  @override
  String get authNoConnectionMessage =>
      'Check your internet connection and try again.';

  @override
  String get authNotAllowedTitle => 'Unavailable right now';

  @override
  String get authNotAllowedMessage => 'Email sign-in is not currently enabled.';

  @override
  String get authTimeoutTitle => 'Connection timed out';

  @override
  String get authTimeoutMessage =>
      'The connection is unstable right now. Check your network and try again.';

  @override
  String get authPermissionDeniedTitle => 'Access denied';

  @override
  String get authPermissionDeniedMessage =>
      'You do not have permission to access this data.';

  @override
  String get authNetworkUnstableTitle => 'Unstable network';

  @override
  String get authNetworkUnstableMessage =>
      'Could not reach the server. Changes will sync automatically once connection improves.';

  @override
  String get validationNameTooShortTitle => 'Name is too short';

  @override
  String get validationNameTooShortMessage =>
      'Enter your full name so your team recognizes you.';

  @override
  String get validationNameTooLongTitle => 'Name is too long';

  @override
  String get validationPasswordTooShortTitle => 'Password is too short';

  @override
  String get validationPasswordTooShortMessage =>
      'Must be at least 6 characters.';

  @override
  String get validationPasswordsMismatchTitle => 'Passwords do not match';

  @override
  String get validationPasswordsMismatchMessage =>
      'Re-enter the same password in the confirmation field.';

  @override
  String get validationDisplayNameEmpty => 'Please enter your full name';

  @override
  String get validationDisplayNameShort => 'Name must be at least 2 characters';

  @override
  String get validationInvalidHttpUrl =>
      'Enter a valid URL starting with http:// or https://';

  @override
  String get authSignInTitle => 'Welcome back';

  @override
  String get authSignInSubtitle =>
      'Sign in to continue managing your team tasks';

  @override
  String get authSignUpTitle => 'Create account';

  @override
  String get authSignUpSubtitle =>
      'Create your account to organize tasks with your team';

  @override
  String get authFullNameHint => 'Full name';

  @override
  String get authEmailHint => 'Email address';

  @override
  String get authPasswordHint => 'Password';

  @override
  String get authConfirmPasswordHint => 'Confirm password';

  @override
  String get authForgotPasswordLink => 'Forgot password?';

  @override
  String get authSignInButton => 'Sign in';

  @override
  String get authSignUpButton => 'Create account';

  @override
  String get authHaveAccountPrompt => 'Already have an account?';

  @override
  String get authNoAccountPrompt => 'Don\'t have an account?';

  @override
  String get authSwitchToSignIn => 'Sign in';

  @override
  String get authSwitchToSignUp => 'Create account';

  @override
  String get authShowPasswordTooltip => 'Show password';

  @override
  String get authHidePasswordTooltip => 'Hide password';

  @override
  String authFieldEnterHint(String label) {
    return 'Enter $label';
  }

  @override
  String get authVerifyRequiredTitle => 'Verify your email';

  @override
  String authVerifyRequiredMessage(String email) {
    return 'Open the verification link sent to $email to continue.';
  }

  @override
  String get authSignedInTitle => 'Signed in';

  @override
  String authWelcomeBackUser(String name) {
    return 'Welcome back, $name';
  }

  @override
  String get authAccountCreatedTitle => 'Account created';

  @override
  String authVerificationSentMessage(String email) {
    return 'We sent a verification link to $email.';
  }

  @override
  String get forgotPasswordTitle => 'Forgot password?';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email address and we will send you a password reset link.';

  @override
  String get forgotPasswordSendButton => 'Send reset link';

  @override
  String get forgotPasswordBackToLogin => 'Back to sign in';

  @override
  String get forgotPasswordSentTitle => 'Reset link sent';

  @override
  String forgotPasswordSentMessage(String email) {
    return 'Check your inbox at $email.';
  }

  @override
  String get verifyEmailTitle => 'Check your email';

  @override
  String verifyEmailSentTo(String email) {
    return 'Verification email sent to $email';
  }

  @override
  String get verifyEmailInboxFallback =>
      'Check your email inbox to verify your account.';

  @override
  String get verifyEmailAlreadyVerified => 'I\'ve verified';

  @override
  String get verifyEmailResend => 'Resend email';

  @override
  String get verifyEmailSignOutUseAnother => 'Sign out and use another email';

  @override
  String verifyEmailResendCountdown(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get verifyEmailResentTitle => 'Verification resent';

  @override
  String get verifyEmailResentMessage =>
      'We sent a new verification link to your email.';

  @override
  String get verifyEmailSuccessTitle => 'Email verified';

  @override
  String get verifyEmailSuccessMessage => 'Everything is ready, let\'s go!';

  @override
  String get verifyEmailNotYetTitle => 'Not verified yet';

  @override
  String get verifyEmailNotYetMessage =>
      'Open the verification link in your email, then try again.';

  @override
  String get navMyTasks => 'My Tasks';

  @override
  String get navAssignedShort => 'Assigned';

  @override
  String get navAssignedFull => 'Assigned by me';

  @override
  String get navHistoryShort => 'History';

  @override
  String get navHistoryFull => 'Task history';

  @override
  String get navWorkspaceShort => 'Workspace';

  @override
  String get navWorkspaceFull => 'Workspace settings';

  @override
  String get navNotifications => 'Notifications';

  @override
  String get navAddWorkspace => 'Create new workspace';

  @override
  String get navSettings => 'Settings';

  @override
  String get menuTooltip => 'Menu';

  @override
  String get addTaskTooltip => 'Add task';

  @override
  String get defaultUserName => 'User';

  @override
  String get accountLoadError => 'Could not load account info';

  @override
  String get networkOfflineBanner =>
      'No internet connection · Showing saved data';

  @override
  String get networkSyncingBanner => 'Syncing local changes...';

  @override
  String get networkDegradedBanner =>
      'Slow connection · Updates may be delayed';

  @override
  String get workspaceLoadErrorRetry => 'Load failed · Retry';

  @override
  String workspaceSwitchSemantics(String name) {
    return 'Switch workspace: $name';
  }

  @override
  String get workspaceDefaultName => 'Workspace';

  @override
  String get workspacesSheetTitle => 'Workspaces';

  @override
  String get workspaceSearchHint => 'Search workspaces...';

  @override
  String get workspaceNoMatches => 'No matching workspaces';

  @override
  String workspaceRoleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roles',
      one: '1 role',
      zero: 'No roles',
    );
    return '$_temp0';
  }

  @override
  String get noWorkspaceTitle => 'No workspace yet';

  @override
  String get noWorkspaceSubtitle =>
      'Create a new workspace to organize tasks and invite your team.';

  @override
  String get noWorkspaceButton => 'Create workspace';

  @override
  String get unsavedChangesTitle => 'Discard changes?';

  @override
  String get unsavedChangesMessage =>
      'You have unsaved edits. Leave without saving?';

  @override
  String get unsavedChangesStay => 'Stay';

  @override
  String get unsavedChangesLeave => 'Leave';

  @override
  String get tasksSearchHint => 'Search tasks...';

  @override
  String get tasksLoadError => 'Could not load tasks';

  @override
  String get tasksNoFilterMatches => 'No tasks match your search or filter';

  @override
  String get myTasksEmpty => 'No tasks assigned to you right now';

  @override
  String get assignedTasksEmpty => 'You haven\'t assigned any tasks yet';

  @override
  String get taskHistoryEmpty => 'Task history is empty';

  @override
  String get sectionAwaitingReview => 'Awaiting your review';

  @override
  String get sectionInProgress => 'In progress';

  @override
  String get sectionPendingReview => 'Pending review';

  @override
  String get sectionRejected => 'Rejected';

  @override
  String get sectionCompleted => 'Completed';

  @override
  String get untitledTask => 'Untitled task';

  @override
  String get noRole => 'No role';

  @override
  String get memberFallback => 'Member';

  @override
  String get priorityNormal => 'Normal';

  @override
  String get prioritySuggestion => 'Suggestion';

  @override
  String get priorityUrgent => 'Urgent';

  @override
  String get priorityVeryUrgent => 'Very urgent';

  @override
  String get statusAssigned => 'Assigned';

  @override
  String get statusSubmittedForReview => 'Pending review';

  @override
  String get statusUnderReview => 'Under review';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get addTaskTitle => 'New task';

  @override
  String get editTaskTitle => 'Edit task';

  @override
  String get taskSectionDetails => 'Task details';

  @override
  String get taskTitleLabel => 'Task title';

  @override
  String get taskTitleRequired => 'Please enter a task title';

  @override
  String get taskDescriptionLabel => 'Task description';

  @override
  String get taskSectionSettings => 'Settings';

  @override
  String get taskTypeLabel => 'Priority';

  @override
  String get taskAssignToLabel => 'Assign to';

  @override
  String taskAssigneeSelfSuffix(String name) {
    return '$name (You)';
  }

  @override
  String get taskNoEligibleMembers => 'No available members';

  @override
  String get taskSelectMemberHint => 'Select a person';

  @override
  String get taskSelectMemberRequired => 'Please select someone to assign';

  @override
  String get taskSaveButton => 'Save task';

  @override
  String get taskSaveChangesButton => 'Save changes';

  @override
  String get taskMissingAssigneeMessage =>
      'Please select a person to assign the task to.';

  @override
  String get taskCreatedToast => 'Task created';

  @override
  String get taskUpdatedToast => 'Task updated';

  @override
  String get taskCreateErrorToast => 'Could not create task';

  @override
  String get taskUpdateErrorToast => 'Could not update task';

  @override
  String get taskDetailTitleFallback => 'Task details';

  @override
  String get taskDetailUnassigned => 'Not specified';

  @override
  String get taskDetailMemberUnavailable => 'Member unavailable';

  @override
  String get taskDetailRejectionReasonTitle => 'Rejection reason';

  @override
  String get taskDetailSectionDetails => 'Details';

  @override
  String get taskDetailNoDescription => 'No extra description for this task.';

  @override
  String get taskDetailCreator => 'Creator';

  @override
  String get taskDetailCurrentAssignee => 'Current assignee';

  @override
  String get taskDetailCreatedAt => 'Created';

  @override
  String get taskDetailLastSubmitted => 'Last submitted';

  @override
  String get taskDetailRejectedAt => 'Rejected';

  @override
  String get taskDetailCompletedAt => 'Completed';

  @override
  String get taskDetailResubmitReview => 'Resubmit for review';

  @override
  String get taskDetailMarkCompleteReview => 'Mark complete (send for review)';

  @override
  String get taskDetailCompleteTask => 'Complete task';

  @override
  String taskDetailSendTo(String name) {
    return 'Send to $name for review';
  }

  @override
  String taskDetailResubmitTo(String name) {
    return 'Resubmit to $name for review';
  }

  @override
  String get taskDetailReviewerDecision => 'Reviewer decision';

  @override
  String get taskDetailNotesLabel =>
      'Reason for rejection (required to reject)';

  @override
  String get taskDetailRejectReasonRequired =>
      'Add a reason so the assignee knows what to change.';

  @override
  String get taskDetailApproveButton => 'Approve';

  @override
  String get taskDetailRejectButton => 'Reject';

  @override
  String get taskDetailAwaitingReviewerNote =>
      'This task is awaiting a reviewer decision.';

  @override
  String get taskDetailEditTooltip => 'Edit task';

  @override
  String get taskDetailReassignTooltip => 'Reassign task';

  @override
  String get taskDetailDeleteTooltip => 'Delete task';

  @override
  String get taskDetailDeleteTitle => 'Delete task';

  @override
  String get taskDetailDeleteMessage =>
      'Are you sure you want to delete this task? This cannot be undone.';

  @override
  String get taskDetailNoMembersTitle => 'No available members';

  @override
  String get taskDetailNoMembersMessage =>
      'There is no one available to assign this task to.';

  @override
  String get taskDetailReassignTitle => 'Reassign task';

  @override
  String get taskDetailReassignPrompt =>
      'Select who should take over this task:';

  @override
  String get taskDetailAssignAction => 'Assign';

  @override
  String get taskDetailMembersLoadError => 'Could not load members';

  @override
  String get taskCompletedToast => 'Task completed';

  @override
  String get taskSubmittedToast => 'Submitted for review';

  @override
  String get taskApprovedToast => 'Task approved';

  @override
  String get taskApprovalUndoneToast => 'Approval undone';

  @override
  String get taskApproveErrorToast => 'Could not approve task';

  @override
  String get taskRejectedToast => 'Task rejected';

  @override
  String get taskRejectErrorToast => 'Could not reject task';

  @override
  String get taskDeletedToast => 'Task deleted';

  @override
  String get taskDeleteErrorToast => 'Could not delete task';

  @override
  String get taskReassignedToast => 'Task reassigned';

  @override
  String get taskReassignErrorToast => 'Could not reassign task';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsLoadError => 'Could not load notifications right now';

  @override
  String get notificationsEmpty => 'No notifications right now';

  @override
  String get notificationDefaultTitle => 'Notification';

  @override
  String get notificationDefaultBody => 'No additional details';

  @override
  String get notificationViewTask => 'View task';

  @override
  String notificationInviteFrom(String workspace) {
    return 'Invites you to join $workspace';
  }

  @override
  String notificationRoleBadge(String role) {
    return 'Role: $role';
  }

  @override
  String get acceptLabel => 'Accept';

  @override
  String get rejectLabel => 'Decline';

  @override
  String get declineInvitationTitle => 'Decline invitation?';

  @override
  String declineInvitationMessage(String workspace) {
    return 'You won\'t join $workspace. Whoever invited you can send a new invitation.';
  }

  @override
  String get notificationsAllReadToast => 'All notifications marked as read';

  @override
  String get notificationsUpdateErrorToast => 'Could not update notifications';

  @override
  String get invitationAcceptedToast => 'Invitation accepted';

  @override
  String get invitationAcceptErrorToast => 'Could not accept invitation';

  @override
  String get invitationRejectedToast => 'Invitation declined';

  @override
  String get invitationRejectErrorToast => 'Could not decline invitation';

  @override
  String get invitationDetailTitle => 'Invitation details';

  @override
  String get invitationWorkspaceMissing =>
      'Sorry, this workspace no longer exists.';

  @override
  String get invitationSenderLabel => 'Invited by';

  @override
  String get invitationRoleLabel => 'Proposed role';

  @override
  String get invitationAcceptJoin => 'Accept & join';

  @override
  String get invitationRejectAction => 'Decline invitation';

  @override
  String get invitationLoadError => 'Could not load invitation details.';

  @override
  String get invitationInvalidError =>
      'Sorry, this invitation is no longer valid.';

  @override
  String get workspaceSettingsEditWorkspace => 'Edit workspace';

  @override
  String get workspaceSettingsEditScheme => 'Edit organization structure';

  @override
  String get workspaceSettingsMembersPermissions => 'Members & permissions';

  @override
  String get addWorkspaceTitle => 'Create workspace';

  @override
  String get workspaceDetailsHeading => 'Workspace details';

  @override
  String get workspaceNameLabel => 'Workspace name';

  @override
  String get workspaceNameHint => 'e.g. Product Launch';

  @override
  String get workspaceDescriptionLabel => 'Description (optional)';

  @override
  String get workspaceDescriptionHint =>
      'Short description to help the team understand this workspace...';

  @override
  String get workspaceColorLabel => 'Workspace color';

  @override
  String get createButton => 'Create';

  @override
  String get workspaceNameRequiredMessage => 'Please enter a workspace name.';

  @override
  String get workspaceCreatedToast => 'Workspace created';

  @override
  String get workspaceCreateErrorToast => 'Could not create workspace';

  @override
  String get editWorkspaceTitle => 'Edit workspace';

  @override
  String get workspaceDescriptionShortHint => 'Short description...';

  @override
  String get workspaceLogoUrlLabel => 'Logo URL (optional)';

  @override
  String get deleteWorkspaceButton => 'Delete workspace';

  @override
  String get invalidUrlToastTitle => 'Invalid URL';

  @override
  String get workspaceUpdatedToast => 'Workspace updated';

  @override
  String get workspaceUpdateErrorToast => 'Could not update workspace';

  @override
  String get workspaceDeletedToast => 'Workspace deleted';

  @override
  String get workspaceDeleteErrorToast => 'Could not delete workspace';

  @override
  String get deleteConfirmTitle => 'Are you sure?';

  @override
  String get deleteConfirmBody =>
      'This action cannot be undone. This will permanently delete the workspace and all associated data.';

  @override
  String deleteConfirmPrompt(String workspaceName) {
    return 'To confirm, please type \"$workspaceName\" below:';
  }

  @override
  String get deleteForeverButton => 'Delete permanently';

  @override
  String get colorPickerTitle => 'Choose a color';

  @override
  String get colorPickerCustomLabel => 'Pick a custom color';

  @override
  String get schemeScreenTitle => 'Organization structure';

  @override
  String get schemeAddRoleLabel => 'Add a new job title';

  @override
  String get schemeAddRoleHint => 'Enter role title (e.g. Manager)';

  @override
  String get schemeRolesSection => 'Roles & hierarchy';

  @override
  String get schemeEmptyRoles => 'No job titles added yet';

  @override
  String get schemeAdminBadge => 'Admin';

  @override
  String get schemeDeleteRoleTooltip => 'Delete role';

  @override
  String get schemeReportsToLabel => 'Reports to';

  @override
  String get schemeNoManagerOption => '— (None)';

  @override
  String get schemeSelectAllAdmin => 'Select all (Admin)';

  @override
  String get schemeSelectAllAdminSubtitle =>
      'Grant all permissions to this role';

  @override
  String get permCategoryTasks => 'Tasks';

  @override
  String get permCategoryMessages => 'Messages';

  @override
  String get permCategoryWorkspace => 'Workspace';

  @override
  String get permCategoryRoles => 'Roles';

  @override
  String get permCategoryPeople => 'People';

  @override
  String get permActionAdd => 'Add';

  @override
  String get permActionEdit => 'Edit';

  @override
  String get permActionDelete => 'Delete';

  @override
  String get schemeRoleExistsTitle => 'Role already exists';

  @override
  String get schemeRoleExistsMessage =>
      'Choose a different name for this role.';

  @override
  String get schemeCannotDeleteTitle => 'Cannot delete this role';

  @override
  String get schemeKeepOneAdminMessage =>
      'At least one role must keep full admin permissions.';

  @override
  String schemePendingInvitesMessage(int count) {
    return 'There are $count pending invitations for this role.';
  }

  @override
  String schemeActiveMembersMessage(int count) {
    return 'There are $count active members with this role.';
  }

  @override
  String get schemeVerifyRoleError => 'Could not verify role usage';

  @override
  String get schemeCycleWarning =>
      'Circular reporting hierarchy is not allowed';

  @override
  String get schemeCannotRemovePermission => 'Cannot remove this permission';

  @override
  String get schemeCannotRemoveAllPermissions =>
      'Cannot remove all permissions';

  @override
  String get schemeSavedToast => 'Organization structure saved';

  @override
  String get schemeSaveErrorToast => 'Could not save organization structure';

  @override
  String get workspaceUsersTitle => 'Workspace members';

  @override
  String get workspaceNotFound => 'Workspace not found';

  @override
  String get workspaceUsersListTitle => 'Members list';

  @override
  String get workspaceUsersSearchHint => 'Search by name or email...';

  @override
  String get workspaceUsersUnassignedFilter => 'No role';

  @override
  String get workspaceUsersNoneFound => 'No members found';

  @override
  String get workspaceUsersLoadError => 'Could not load members';

  @override
  String get workspaceDataLoadError => 'Could not load workspace data';

  @override
  String get workspaceNoRolesTitle => 'No roles in this workspace';

  @override
  String get workspaceNoRolesSubtitle =>
      'Configure the role hierarchy (e.g. Manager, Member) before inviting people.';

  @override
  String get workspaceSetupRolesButton => 'Configure roles & structure';

  @override
  String get inviteMemberTitle => 'Invite new member';

  @override
  String get inviteRoleLabel => 'Assign role';

  @override
  String get inviteSendButton => 'Send invitation';

  @override
  String get editRoleLabel => 'Change role';

  @override
  String get removeMemberTooltip => 'Remove member';

  @override
  String get changeRoleDialogTitle => 'Change role';

  @override
  String get removeMemberTitle => 'Remove member';

  @override
  String removeMemberConfirm(String name) {
    return 'Are you sure you want to remove $name from this workspace?';
  }

  @override
  String get cannotRemoveSelfTitle => 'Cannot remove yourself';

  @override
  String get cannotRemoveMemberTitle => 'Cannot remove this member';

  @override
  String get onlyAdminSelfMessage =>
      'You are the only admin in this workspace.';

  @override
  String get keepOneAdminMessage =>
      'At least one admin must remain in the workspace.';

  @override
  String get inviteEnterEmailMessage => 'Please enter an email address.';

  @override
  String get inviteValidEmailMessage => 'Please enter a valid email address.';

  @override
  String get inviteSelectRoleMessage => 'Please select a role.';

  @override
  String get inviteSelfWarningTitle => 'Cannot add yourself';

  @override
  String get inviteSelfWarningMessage =>
      'You are already a member of this workspace.';

  @override
  String get inviteAlreadyMemberTitle => 'Already a member';

  @override
  String get inviteAlreadyMemberMessage =>
      'This user is already a member of the workspace.';

  @override
  String get inviteAlreadySentTitle => 'Invitation already sent';

  @override
  String get inviteAlreadySentMessage =>
      'This user already has a pending invitation.';

  @override
  String get inviteUserNotFoundTitle => 'User not found';

  @override
  String get inviteUserNotFoundMessage =>
      'Please check the email address and try again.';

  @override
  String get inviteSuccessTitle => 'Member invited';

  @override
  String get inviteSuccessMessage =>
      'Waiting for them to accept the invitation.';

  @override
  String get inviteErrorTitle => 'Could not invite user';

  @override
  String get cannotChangeRoleTitle => 'Cannot change this role';

  @override
  String get roleUpdatedToast => 'Role updated';

  @override
  String get roleUpdateErrorToast => 'Could not update role';

  @override
  String get memberRemovedToast => 'Member removed';

  @override
  String get memberRemoveErrorToast => 'Could not remove member';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get accountNotFoundMessage => 'Account details could not be found.';

  @override
  String get settingsLoadError => 'Could not load settings data.';

  @override
  String get settingsThemeTitle => 'Appearance';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsStatusAppTitle => 'Status & App';

  @override
  String get statusConnected => 'Connected';

  @override
  String get statusSyncing => 'Syncing...';

  @override
  String get statusOffline => 'Offline (local mode)';

  @override
  String get statusSlow => 'Slow connection';

  @override
  String appVersionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get clearCacheButton => 'Clear cached data';

  @override
  String get clearCacheDialogTitle => 'Clear cached data';

  @override
  String get clearCacheDialogMessage =>
      'Locally cached items will be cleared and reloaded from the server when needed.';

  @override
  String get clearCacheConfirmButton => 'Clear';

  @override
  String get clearCacheSuccessTitle => 'Cache cleared';

  @override
  String get clearCacheSuccessMessage =>
      'Data will refresh automatically while online.';

  @override
  String get editProfileButton => 'Edit account details';

  @override
  String get logoutButton => 'Sign out';

  @override
  String get logoutConfirmTitle => 'Sign out';

  @override
  String get logoutConfirmMessage => 'Are you sure you want to sign out?';

  @override
  String get editProfileTitle => 'Edit profile';

  @override
  String get personalInfoHeading => 'Personal information';

  @override
  String get profileFullNameLabel => 'Full name';

  @override
  String get profileAvatarUrlLabel => 'Avatar URL';

  @override
  String get profileAvatarUrlHint => 'Leave empty to remove photo';

  @override
  String get profileDobLabel => 'Date of birth';

  @override
  String get profileClearDobTooltip => 'Clear date';

  @override
  String get profileSelectDob => 'Select date of birth';

  @override
  String get invalidDataTitle => 'Invalid details';

  @override
  String get profileUpdatedToast => 'Profile updated';

  @override
  String get profileUpdateErrorToast => 'Could not update profile';

  @override
  String get routeMissingDefault => 'The requested page was not found.';

  @override
  String get routeMissingWorkspaceId => 'Invalid workspace ID.';

  @override
  String get routeErrorWorkspaceSettings =>
      'Could not open workspace settings.';

  @override
  String get routeErrorWorkspaceScheme =>
      'Could not open organization structure.';

  @override
  String get routeErrorWorkspaceUsers => 'Could not load workspace members.';

  @override
  String get routeErrorTaskDetail => 'Could not load task details.';

  @override
  String get routeMissingTask => 'This task no longer exists.';

  @override
  String get routeErrorWorkspace => 'Could not load workspace.';

  @override
  String get routeMissingWorkspace => 'Sorry, this workspace no longer exists.';

  @override
  String get tabTitleMyTasks => 'My Tasks · TeamTasks';

  @override
  String get tabTitleAssigned => 'Assigned Tasks · TeamTasks';

  @override
  String get tabTitleHistory => 'Task History · TeamTasks';

  @override
  String get tabTitleWorkspaceSettings => 'Workspace Settings · TeamTasks';

  @override
  String get tabTitleSettings => 'Settings · TeamTasks';

  @override
  String get tabTitleEditProfile => 'Edit Profile · TeamTasks';

  @override
  String get tabTitleAddWorkspace => 'New Workspace · TeamTasks';

  @override
  String get tabTitleNotifications => 'Notifications · TeamTasks';

  @override
  String get tabTitleAddTask => 'New Task · TeamTasks';

  @override
  String get tabTitleAuth => 'Sign In · TeamTasks';

  @override
  String get tabTitleForgotPassword => 'Reset Password · TeamTasks';

  @override
  String get tabTitleVerify => 'Verify Email · TeamTasks';

  @override
  String get tabTitleEditTask => 'Edit Task · TeamTasks';

  @override
  String get tabTitleTaskDetail => 'Task Details · TeamTasks';

  @override
  String get tabTitleMembers => 'Members · TeamTasks';

  @override
  String get tabTitleScheme => 'Organization Structure · TeamTasks';

  @override
  String get tabTitleEditWorkspace => 'Edit Workspace · TeamTasks';

  @override
  String get tabTitleInvitation => 'Invitation Details · TeamTasks';

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int count) {
    return '${count}m ago';
  }

  @override
  String timeHoursAgo(int count) {
    return '${count}h ago';
  }

  @override
  String timeDaysAgo(int count) {
    return '${count}d ago';
  }

  @override
  String get avatarDefaultLabel => 'Avatar';

  @override
  String get avatarFallbackInitial => '?';

  @override
  String get notifTaskAssignedTitle => 'New task';

  @override
  String notifTaskAssignedBody(String title) {
    return '$title';
  }

  @override
  String get notifTaskSubmittedTitle => 'Ready for review';

  @override
  String notifTaskSubmittedBody(String title) {
    return '$title';
  }

  @override
  String get notifTaskApprovedTitle => 'Task approved';

  @override
  String notifTaskApprovedBody(String title) {
    return '$title';
  }

  @override
  String get notifTaskRejectedTitle => 'Task rejected';

  @override
  String notifTaskRejectedBody(String title) {
    return '$title';
  }

  @override
  String notifTaskRejectedBodyWithReason(String title, String reason) {
    return '$title. Reason: $reason';
  }

  @override
  String get dsLayoutTryAgain => 'Try again';

  @override
  String get dsLayoutLoading => 'Loading';

  @override
  String get dsLayoutMore => 'More';

  @override
  String get dsLayoutDismiss => 'Dismiss';

  @override
  String dsLayoutTypeToConfirm(String text) {
    return 'Type $text to confirm';
  }

  @override
  String dsLayoutNewItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new',
      one: '1 new',
    );
    return '$_temp0';
  }

  @override
  String get dsDataDueToday => 'Today';

  @override
  String get dsDataDueTomorrow => 'Tomorrow';

  @override
  String get dsDataOverdueToday => 'Overdue';

  @override
  String dsDataOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days d overdue',
    );
    return '$_temp0';
  }

  @override
  String dsDataOverdueDaysSpoken(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days overdue',
      one: '1 day overdue',
    );
    return '$_temp0';
  }

  @override
  String dsDataDueSpoken(String when) {
    return 'Due $when';
  }

  @override
  String dsDataChainStep(int step, int total, String label) {
    return 'Step $step of $total: $label';
  }

  @override
  String dsDataChainStepWaiting(
    int step,
    int total,
    String label,
    String person,
  ) {
    return 'Step $step of $total: $label, waiting for $person';
  }

  @override
  String dsDataChainStepDone(int step, int total, String label, String person) {
    return 'Step $step of $total: $label, $person';
  }

  @override
  String dsDataPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
      zero: 'No people',
    );
    return '$_temp0';
  }

  @override
  String dsDataUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread',
    );
    return '$_temp0';
  }

  @override
  String get dsInputSearch => 'Search';

  @override
  String get dsInputNoResults => 'No results';

  @override
  String get dsInputNone => 'None';

  @override
  String get dsInputToday => 'Today';

  @override
  String get dsInputTomorrow => 'Tomorrow';

  @override
  String get dsInputNextWeek => 'Next week';

  @override
  String get dsInputNoDate => 'No date';

  @override
  String get dsInputPickDate => 'Pick a date…';

  @override
  String get acctNeedsConnectionMessage =>
      'This needs an internet connection. Connect and try again.';

  @override
  String get acctWrongPasswordTitle => 'Wrong password';

  @override
  String get acctWrongPasswordMessage =>
      'Your current password is not correct.';

  @override
  String get acctPasswordRequiredMessage => 'Enter your current password.';

  @override
  String get acctSamePasswordMessage =>
      'Choose a password that differs from your current one.';

  @override
  String get acctSignInAgainTitle => 'Sign in again';

  @override
  String get acctSignInAgainMessage =>
      'For your security, sign out, sign in again, then retry.';

  @override
  String get acctPasswordChangedToast => 'Password changed';

  @override
  String get acctDeletedToast => 'Account deleted';

  @override
  String get acctDeleteErrorTitle => 'Could not delete account';

  @override
  String get acctPasswordErrorTitle => 'Could not change password';

  @override
  String acctDeleteBlockedMessage(String workspaces) {
    return 'You are an admin in: $workspaces. Ask another admin to remove you, or delete these workspaces first.';
  }

  @override
  String get acctLeftWorkspaceToast => 'You left the workspace';

  @override
  String get acctLeaveErrorTitle => 'Could not leave the workspace';

  @override
  String get acctLeaveLastAdminMessage =>
      'You are the only admin. Make someone else an admin and ask them to remove you, or delete the workspace.';

  @override
  String get acctLeaveAdminMessage =>
      'Admins cannot leave on their own. Ask another admin to remove you, or delete the workspace.';

  @override
  String get acctInviteRevokedToast => 'Invitation withdrawn';

  @override
  String get acctInviteRevokeErrorTitle => 'Could not withdraw the invitation';

  @override
  String get acctOwnRoleMessage => 'You cannot change your own role.';

  @override
  String get acctRoleExceedsYoursMessage =>
      'This role has permissions you do not have.';

  @override
  String get acctMemberProtectedMessage =>
      'This member is an admin with permissions you do not have.';

  @override
  String get acctRolesNeedAddMessage =>
      'You do not have permission to add roles.';

  @override
  String get acctRolesNeedEditMessage =>
      'You do not have permission to edit roles.';

  @override
  String get acctRolesNeedDeleteMessage =>
      'You do not have permission to delete roles.';

  @override
  String get acctRolesGrantMessage =>
      'You can only grant permissions you have yourself.';

  @override
  String get acctRolesOwnRoleMessage =>
      'You cannot change or delete your own role.';

  @override
  String get acctRolesWeakensAdminMessage =>
      'You cannot limit an admin role that has permissions you do not have.';

  @override
  String get acctRolesTooManyMessage =>
      'Only a full admin can change permissions when there are more than 12 roles.';

  @override
  String get acctRolesTooManyChangesMessage =>
      'Change the permissions of at most 4 roles at a time, then save.';

  @override
  String get acctUnsyncedDiscardedMessage =>
      'Some changes made offline were not saved before you signed out.';

  @override
  String get acctStartupFailedTitle => 'Can\'t start TeamTasks';

  @override
  String get acctStartupFailedMessage =>
      'Something went wrong while starting. Check your connection and try again.';

  @override
  String get acctStartupRetryButton => 'Try again';

  @override
  String get shellToday => 'Today';

  @override
  String get shellTasks => 'Tasks';

  @override
  String get shellInbox => 'Inbox';

  @override
  String get shellWorkspace => 'Workspace';

  @override
  String get shellRoles => 'Roles';

  @override
  String get shellGetStarted => 'Get started';

  @override
  String get shellChangePassword => 'Change password';

  @override
  String get shellDeleteAccount => 'Delete account';

  @override
  String get shellWorkspacesError =>
      'Your workspaces did not load. Check your connection and try again.';

  @override
  String get shellLateWriteError =>
      'A recent change was not saved. Check it and try again.';

  @override
  String shellAccountSemantics(String name) {
    return '$name, account and settings';
  }

  @override
  String get shellNotFoundAction => 'Go to the start page';

  @override
  String shellTaskPriority(String priority) {
    return 'Priority: $priority';
  }

  @override
  String shellTaskChecklist(int done, int total) {
    return '$done of $total steps done';
  }

  @override
  String shellTaskAssignee(String name) {
    return 'Assigned to $name';
  }

  @override
  String get shellSemanticSeparator => ', ';

  @override
  String tdyDate(String weekday, String day) {
    return '$weekday, $day';
  }

  @override
  String get tdyOverdue => 'Overdue';

  @override
  String get tdyDueToday => 'Due today';

  @override
  String get tdyToReview => 'To review';

  @override
  String get tdyNeedsReview => 'Needs your review';

  @override
  String get tdyReturned => 'Returned to you';

  @override
  String get tdyUpcoming => 'Upcoming';

  @override
  String tdyOverdueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overdue',
      zero: 'None overdue',
    );
    return '$_temp0';
  }

  @override
  String tdyDueTodayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count due today',
      zero: 'None due today',
    );
    return '$_temp0';
  }

  @override
  String tdyToReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count to review',
      zero: 'None to review',
    );
    return '$_temp0';
  }

  @override
  String tdySubmittedBy(String name) {
    return 'Submitted by $name';
  }

  @override
  String get tdyAllClear => 'All clear';

  @override
  String get tdyAllClearMessage => 'Tasks that need you show up here.';

  @override
  String tslOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open tasks',
      one: '1 open task',
      zero: 'No open tasks',
    );
    return '$_temp0';
  }

  @override
  String get tslTabMine => 'Mine';

  @override
  String get tslTabAssigned => 'Assigned by me';

  @override
  String get tslTabDone => 'Done';

  @override
  String get tslThisWeek => 'This week';

  @override
  String get tslLater => 'Later';

  @override
  String get tslNoDate => 'No date';

  @override
  String get tslSortTitle => 'Sort by';

  @override
  String tslSortButton(String order) {
    return 'Sort: $order';
  }

  @override
  String get tslSortDue => 'Due date';

  @override
  String get tslSortNewest => 'Newest';

  @override
  String get tslSortByTitle => 'Title';

  @override
  String get tslStatus => 'Status';

  @override
  String get tslPriority => 'Priority';

  @override
  String get tslDue => 'Due';

  @override
  String get tslAssignee => 'Assignee';

  @override
  String get tslAnyone => 'Anyone';

  @override
  String get tslApply => 'Apply';

  @override
  String get tslReset => 'Reset';

  @override
  String get tslFilterTitle => 'Filter tasks';

  @override
  String tslRemoveFilter(String name) {
    return 'Remove filter: $name';
  }

  @override
  String tslSearchChip(String text) {
    return '“$text”';
  }

  @override
  String tslResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count matching tasks',
      one: '1 matching task',
      zero: 'No matching tasks',
    );
    return '$_temp0';
  }

  @override
  String get tslCloseSearch => 'Close search';

  @override
  String get tslEmptyMine => 'Nothing assigned to you';

  @override
  String get tslEmptyAssigned => 'You have not assigned any tasks';

  @override
  String get tslEmptyDone => 'Nothing finished yet';

  @override
  String get tslNoMatch => 'No tasks match';

  @override
  String get tslClearFilters => 'Clear filters';

  @override
  String get tslOpen => 'Open';

  @override
  String get tslSubmitReview => 'Submit for review';

  @override
  String get tslSwipeSubmit => 'Submit';

  @override
  String get tslSwipeComplete => 'Complete';

  @override
  String tslActionsFor(String title) {
    return 'Actions for $title';
  }

  @override
  String get tslNoReviewer =>
      'Not submitted: nobody holds the role that reviews your work. Ask an admin to fill it.';

  @override
  String get tslDeleteTitle => 'Delete this task?';

  @override
  String tslDeleteMessage(String title) {
    return '“$title” will be deleted for everyone. This cannot be undone.';
  }

  @override
  String get tslSelectTask => 'Select a task';

  @override
  String get tslSelectTaskHint => 'It opens here, beside the list.';

  @override
  String get tslLoadingMore => 'Loading older tasks';

  @override
  String get tslLoadMoreError => 'Older tasks did not load';

  @override
  String get tdtTaskOptions => 'Task options';

  @override
  String get tdtFormerMember => 'Former member';

  @override
  String get tdtUnassigned => 'No one';

  @override
  String get tdtUnknownPerson => 'Unknown';

  @override
  String get tdtNoReview => 'No review needed';

  @override
  String tdtRoleVacant(String role) {
    return '$role (no one yet)';
  }

  @override
  String get tdtChainAssigned => 'Assigned';

  @override
  String get tdtChainSubmitted => 'Submitted';

  @override
  String get tdtChainReview => 'Review';

  @override
  String get tdtChainReviewed => 'Reviewed';

  @override
  String get tdtChainRejected => 'Rejected';

  @override
  String get tdtChainDone => 'Done';

  @override
  String tdtChainRejectedSemantics(int step, int total, String name) {
    return 'Step $step of $total: rejected, back with $name';
  }

  @override
  String get tdtAssignee => 'Assignee';

  @override
  String get tdtReviewer => 'Reviewer';

  @override
  String get tdtDue => 'Due';

  @override
  String get tdtCreatedBy => 'Created by';

  @override
  String get tdtCreatedOn => 'Created on';

  @override
  String get tdtDescription => 'Description';

  @override
  String get tdtAddDescription => 'Add a description';

  @override
  String tdtRejectedByBecause(String name, String reason) {
    return '$name rejected this: $reason';
  }

  @override
  String tdtRejectedBecause(String reason) {
    return 'Rejected: $reason';
  }

  @override
  String tdtRejectedBy(String name) {
    return '$name rejected this without giving a reason.';
  }

  @override
  String get tdtRejectedNoReason => 'This was rejected without a reason.';

  @override
  String get tdtChecklist => 'Checklist';

  @override
  String tdtChecklistCount(int done, int total) {
    return '$done of $total';
  }

  @override
  String get tdtAddStep => 'Add a step';

  @override
  String get tdtStepLabel => 'Step';

  @override
  String get tdtSaveStep => 'Save step';

  @override
  String tdtStepOptions(String title) {
    return 'Options for $title';
  }

  @override
  String get tdtEditStep => 'Edit';

  @override
  String get tdtMoveUp => 'Move up';

  @override
  String get tdtMoveDown => 'Move down';

  @override
  String get tdtStepEmpty => 'Write what the step is.';

  @override
  String tdtStepTooLong(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters',
      one: '1 character',
    );
    return '$_temp0 too long. A step holds up to $max.';
  }

  @override
  String tdtStepsFull(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'A checklist holds up to $max steps. Delete one to add another.',
    );
    return '$_temp0';
  }

  @override
  String get tdtActivity => 'Activity';

  @override
  String get tdtActivityEmpty => 'No comments yet.';

  @override
  String get tdtActivityError => 'The activity did not load.';

  @override
  String tdtEventCreated(String name) {
    return '$name created this task';
  }

  @override
  String tdtEventSubmitted(String name) {
    return '$name submitted it for review';
  }

  @override
  String tdtEventApproved(String name) {
    return '$name approved it';
  }

  @override
  String tdtEventCompleted(String name) {
    return '$name marked it as done';
  }

  @override
  String tdtEventRejected(String name) {
    return '$name rejected it';
  }

  @override
  String tdtEventReassigned(String name) {
    return '$name reassigned it';
  }

  @override
  String tdtEventEdited(String name) {
    return '$name edited it';
  }

  @override
  String get tdtCommentLabel => 'Comment';

  @override
  String get tdtCommentHint => 'Write a comment';

  @override
  String get tdtSendComment => 'Send comment';

  @override
  String get tdtCommentOptions => 'Comment options';

  @override
  String get tdtDeleteComment => 'Delete comment';

  @override
  String get tdtCommentEmpty => 'Write something first.';

  @override
  String tdtCommentTooLong(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count characters',
      one: '1 character',
    );
    return '$_temp0 too long. A comment holds up to $max.';
  }

  @override
  String get tdtSubmit => 'Submit for review';

  @override
  String get tdtMarkDone => 'Mark as done';

  @override
  String get tdtPickReviewer => 'Who should review this?';

  @override
  String get tdtNoReviewerTitle => 'No one can review this yet';

  @override
  String get tdtNoReviewerMessage =>
      'No one holds the reviewing role. Ask an admin to assign it.';

  @override
  String get tdtRejectTitle => 'Reject this task';

  @override
  String get tdtRejectReasonLabel => 'What needs to change?';

  @override
  String get tdtRejectFailed =>
      'The task was not rejected. Check your connection and try again.';

  @override
  String get tdtUndoExpired => 'It is too late to undo this approval.';

  @override
  String get tdtDeletedTitle => 'This task was deleted';

  @override
  String get tdtDeletedMessage => 'It is no longer in the workspace.';

  @override
  String get tdtDeletedUnseenMessage =>
      'If you expected to see it, ask an admin whether you still have access.';

  @override
  String get tdtBackToTasks => 'Back to tasks';

  @override
  String get tdtNoAccessTitle => 'You no longer have access';

  @override
  String get tdtNoAccessMessage =>
      'You are not a member of this task\'s workspace.';

  @override
  String get tdtLoadError =>
      'The task did not load. Check your connection and try again.';

  @override
  String get stgAccount => 'Account';

  @override
  String get stgProfile => 'Profile';

  @override
  String get stgAppIcon => 'App icon';

  @override
  String get stgAppIconNote => 'The icon on your home screen.';

  @override
  String get stgAppIconConfirmTitle => 'Change the app icon?';

  @override
  String get stgAppIconConfirmMessage =>
      'TeamTasks closes to change its icon. Open it again from your home screen.';

  @override
  String get stgAppIconConfirm => 'Change icon';

  @override
  String get stgAppIconFailed => 'The icon could not be changed. Try again.';

  @override
  String get stgOffline => 'Offline';

  @override
  String get stgOfflineNote =>
      'What you have opened stays on this device, so you can read and change it offline. Changes are sent when you reconnect.';

  @override
  String get stgAbout => 'About';

  @override
  String get stgVersion => 'Version';

  @override
  String get stgLicences => 'Open-source licences';

  @override
  String get stgGallery => 'Design gallery';

  @override
  String get stgUnsyncedTitle => 'Some changes are not synced';

  @override
  String get stgUnsyncedMessage =>
      'They have not reached the server. If you sign out now, they are lost. Reconnect first to keep them.';

  @override
  String get stgSignOutAnyway => 'Sign out anyway';

  @override
  String get stgNameLabel => 'Display name';

  @override
  String stgTooLong(int max) {
    return 'Use $max characters or fewer.';
  }

  @override
  String get stgPictureLabel => 'Picture link';

  @override
  String get stgPictureHelper =>
      'The web address of an image. Without a picture, your initials are shown.';

  @override
  String get stgDobPlaceholder => 'Not set';

  @override
  String get stgEmailNote => 'Your email cannot be changed here.';

  @override
  String get stgSave => 'Save';

  @override
  String get stgProfileLoadError =>
      'Your profile did not load. Check your connection and try again.';

  @override
  String get stgCurrentPassword => 'Current password';

  @override
  String get stgNewPassword => 'New password';

  @override
  String get stgPasswordRule =>
      'At least 6 characters. Mixing letters and numbers makes it stronger.';

  @override
  String get stgNoPasswordTitle => 'This account has no password';

  @override
  String get stgNoPasswordMessage =>
      'You sign in another way, so there is nothing to change here.';

  @override
  String get stgNoPasswordDelete =>
      'Deleting an account is confirmed with its password. This account signs in another way, so it cannot be deleted here.';

  @override
  String get stgDeleteIntro =>
      'This is permanent. Nobody can bring the account back.';

  @override
  String get stgDeleteGoneTitle => 'What is deleted';

  @override
  String get stgDeleteGoneProfile =>
      'Your name, picture, birth date and sign-in';

  @override
  String get stgDeleteGoneMemberships => 'Your place in every workspace';

  @override
  String get stgDeleteGoneInbox =>
      'Your notifications and the invitations sent to you';

  @override
  String get stgDeleteStaysTitle => 'What stays';

  @override
  String get stgDeleteStaysTasks =>
      'Your tasks stay in their workspaces, under “Former member”';

  @override
  String get stgDeleteStaysComments =>
      'Your comments stay, with the name you wrote them under';

  @override
  String get stgBlockedTitle => 'Hand these over first';

  @override
  String get stgBlockedMessage =>
      'Your account can be deleted once you are no longer an admin here. Make someone else an admin and ask them to remove you, or delete the workspace.';

  @override
  String get stgBlockedOnlyAdmin => 'You are the only admin';

  @override
  String get stgBlockedAdmin => 'You are an admin';

  @override
  String get stgCheckAgain => 'Check again';

  @override
  String get stgDeleteConfirmTitle => 'Confirm it is you';

  @override
  String get stgDeleteWord => 'DELETE';

  @override
  String get tfmNewTask => 'New task';

  @override
  String get tfmTitleLabel => 'Title';

  @override
  String get tfmTitleHint => 'What needs doing?';

  @override
  String get tfmTitleEmpty => 'Give the task a title';

  @override
  String tfmTitleTooLong(int max) {
    return 'Keep the title to $max characters';
  }

  @override
  String get tfmDescriptionLabel => 'Description';

  @override
  String tfmDescriptionTooLong(int max) {
    return 'Keep the description to $max characters';
  }

  @override
  String get tfmAssigneeLabel => 'Assignee';

  @override
  String get tfmAssigneeMissing => 'Choose who does this task';

  @override
  String get tfmAssigneeReviewHelper =>
      'This task is in review, so this is the reviewer.';

  @override
  String get tfmMe => 'Me';

  @override
  String get tfmDueLabel => 'Due date';

  @override
  String get tfmPriorityLabel => 'Priority';

  @override
  String tfmFieldValue(String field, String value) {
    return '$field: $value';
  }

  @override
  String get tfmCreate => 'Create';

  @override
  String get tfmMoreOptions => 'More options';

  @override
  String get tfmOpen => 'Open';

  @override
  String get tfmSave => 'Save';

  @override
  String get tfmSavedOffline => 'Saved. It will sync when you are back online';

  @override
  String get tfmChecklistLabel => 'Checklist';

  @override
  String get tfmStepAdd => 'Add a step';

  @override
  String get tfmStepAddAction => 'Add step';

  @override
  String tfmStepLabel(int number) {
    return 'Step $number';
  }

  @override
  String get tfmStepDone => 'Done';

  @override
  String get tfmStepEmpty => 'Describe this step or delete it';

  @override
  String tfmStepTooLong(int max) {
    return 'Keep the step to $max characters';
  }

  @override
  String tfmStepCount(int count, int max) {
    return '$count of $max steps';
  }

  @override
  String tfmStepLimit(int max) {
    return 'A checklist holds up to $max steps. Delete one to add another.';
  }

  @override
  String tfmStepOptions(int number) {
    return 'Options for step $number';
  }

  @override
  String tfmStepReorder(int number) {
    return 'Drag to reorder step $number';
  }

  @override
  String get tfmStepMoveUp => 'Move up';

  @override
  String get tfmStepMoveDown => 'Move down';

  @override
  String get tfmStepDelete => 'Delete step';

  @override
  String get tfmGoBack => 'Go back';

  @override
  String get tfmGoneMessage =>
      'It was deleted, or you no longer have access to it.';

  @override
  String get tfmReadOnlyTitle => 'You cannot edit this task';

  @override
  String get tfmReadOnlyMessage =>
      'Your role in this workspace does not allow it. A workspace admin can change that.';

  @override
  String get tfmCannotAddTitle => 'You cannot add tasks here';

  @override
  String get tfmNoWorkspaceTitle => 'No workspace yet';

  @override
  String get tfmNoWorkspaceMessage =>
      'Tasks live in a workspace. Create or join one first.';

  @override
  String get tfmLoadError => 'Could not load this form';

  @override
  String get tfmUpdatedElsewhere => 'This task was updated by someone else';

  @override
  String get tfmDiscardMessage => 'What you changed will not be saved.';

  @override
  String get tfmDiscard => 'Discard';

  @override
  String get tfmKeepEditing => 'Keep editing';

  @override
  String inbUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread',
      zero: 'All caught up',
    );
    return '$_temp0';
  }

  @override
  String get inbInvitations => 'Invitations';

  @override
  String get inbEarlier => 'Earlier';

  @override
  String inbInvitedAs(String name, String role) {
    return '$name invited you as $role';
  }

  @override
  String inbInvitedBy(String name) {
    return '$name invited you';
  }

  @override
  String get inbJoin => 'Join';

  @override
  String inbJoinSpoken(String workspace) {
    return 'Join $workspace';
  }

  @override
  String inbDeclineSpoken(String workspace) {
    return 'Decline the invitation to $workspace';
  }

  @override
  String inbJoined(String workspace) {
    return 'You joined $workspace';
  }

  @override
  String get inbOpen => 'Open';

  @override
  String get inbInvalid => 'This invitation is no longer valid';

  @override
  String get inbRemove => 'Remove';

  @override
  String inbRemoveSpoken(String name) {
    return 'Remove the invitation from $name';
  }

  @override
  String get inbRemoved => 'Invitation removed';

  @override
  String get inbRemoveError => 'The invitation was not removed';

  @override
  String get inbWorkspaceError => 'The workspace did not load';

  @override
  String get inbUnread => 'Unread';

  @override
  String get inbMarkRead => 'Mark as read';

  @override
  String get inbNow => 'Now';

  @override
  String inbMinutes(int count) {
    return '$count min';
  }

  @override
  String inbHours(int count) {
    return '$count h';
  }

  @override
  String inbDays(int count) {
    return '$count d';
  }

  @override
  String get inbError =>
      'The inbox did not load. Check your connection and try again.';

  @override
  String get inbInvitationsError => 'Invitations did not load';

  @override
  String get inbNotificationsError => 'Notifications did not load';

  @override
  String get inbEmpty => 'Nothing new';

  @override
  String get inbEmptyMessage =>
      'Invitations and updates on your tasks appear here.';

  @override
  String inbLatest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Showing the latest $count',
    );
    return '$_temp0';
  }

  @override
  String wspSwitchSemantics(String name) {
    return 'Workspace: $name. Switch workspace';
  }

  @override
  String wspSwitchedTo(String name) {
    return 'Switched to $name';
  }

  @override
  String get wspCreateRow => 'Create a workspace';

  @override
  String get wspMembers => 'Members';

  @override
  String get wspMyOpenTasks => 'My open tasks';

  @override
  String get wspDone => 'Done';

  @override
  String wspMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String wspOpenTasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count open tasks for you',
      one: '1 open task for you',
      zero: 'No open tasks for you',
    );
    return '$_temp0';
  }

  @override
  String wspDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks done',
      one: '1 task done',
      zero: 'No tasks done',
    );
    return '$_temp0';
  }

  @override
  String wspDoneCountMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'More than $count tasks done',
    );
    return '$_temp0';
  }

  @override
  String get wspNoRole => 'No role';

  @override
  String get wspShowMore => 'Show more';

  @override
  String get wspShowLess => 'Show less';

  @override
  String get wspRolesPermissions => 'Roles and permissions';

  @override
  String get wspDetailsError => 'Members and permissions did not load.';

  @override
  String get wspRefreshError =>
      'Could not refresh. Check your connection and try again.';

  @override
  String get wspLeave => 'Leave workspace';

  @override
  String wspLeaveTitle(String name) {
    return 'Leave “$name”?';
  }

  @override
  String get wspLeaveMessage =>
      'You lose access to its tasks and members. To come back you need a new invitation.';

  @override
  String get wspLeaveConfirm => 'Leave';

  @override
  String wspDeleteTitle(String name) {
    return 'Delete “$name”?';
  }

  @override
  String get wspDeleteMessage =>
      'Its tasks are deleted and all members removed, for everyone. This cannot be undone.';

  @override
  String get wspDeleteConfirm => 'Delete';

  @override
  String get wspNewTitle => 'New workspace';

  @override
  String get wspCreate => 'Create';

  @override
  String get wspSave => 'Save';

  @override
  String get wspNameRequired => 'Enter a name';

  @override
  String wspTooLong(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'Use $max characters or fewer',
    );
    return '$_temp0';
  }

  @override
  String get wspDiscardMessage => 'What you changed will not be saved.';

  @override
  String get wspDiscard => 'Discard';

  @override
  String get wspKeepEditing => 'Keep editing';

  @override
  String get wspGoneTitle => 'This workspace no longer exists';

  @override
  String get wspGoneMessage =>
      'It was deleted, or you are no longer a member of it.';

  @override
  String get wspGoToWorkspace => 'Go to my workspace';

  @override
  String get wspReadOnlyTitle => 'You cannot edit this workspace';

  @override
  String get wspReadOnlyMessage =>
      'Your role does not allow it. An admin can change that.';

  @override
  String get wspLoadError =>
      'The workspace did not load. Check your connection and try again.';

  @override
  String get wspColorCurrent => 'Current color';

  @override
  String get wspColorBlue => 'Blue';

  @override
  String get wspColorIndigo => 'Indigo';

  @override
  String get wspColorPurple => 'Purple';

  @override
  String get wspColorRose => 'Rose';

  @override
  String get wspColorBrown => 'Brown';

  @override
  String get wspColorAmber => 'Amber';

  @override
  String get wspColorOlive => 'Olive';

  @override
  String get wspColorGreen => 'Green';

  @override
  String get wspColorTeal => 'Teal';

  @override
  String get wspColorSlate => 'Slate';

  @override
  String get onbPromise =>
      'Give your team clear tasks, follow them through review, and see what needs you.';

  @override
  String onbSwitchLanguage(String language) {
    return 'Switch language to $language';
  }

  @override
  String get onbNameRequired => 'Enter your name.';

  @override
  String get onbEmailRequired => 'Enter your email.';

  @override
  String get onbPasswordRequired => 'Enter your password.';

  @override
  String get onbNewPasswordRequired => 'Choose a password.';

  @override
  String get onbPasswordRule => 'At least 6 characters. Longer is safer.';

  @override
  String onbResetSentMessage(String email) {
    return 'If $email has an account, a link to reset its password is on the way.';
  }

  @override
  String get onbResendLink => 'Resend link';

  @override
  String onbResendIn(String time) {
    return 'You can resend in $time.';
  }

  @override
  String get onbResentNotice => 'Request sent again.';

  @override
  String get onbUseOtherEmail => 'Use another email';

  @override
  String onbVerifyMessage(String email) {
    return 'We sent a link to $email. Open it to confirm this address.';
  }

  @override
  String get onbVerifyAuto => 'This page continues on its own once you do.';

  @override
  String get onbVerifyContinue => 'I\'ve verified — continue';

  @override
  String get onbVerifySpam => 'Nothing yet? Look in your spam or junk folder.';

  @override
  String get onbUseOtherAccount => 'Use another account';

  @override
  String onbWelcomeName(String name) {
    return 'Welcome, $name';
  }

  @override
  String get onbWelcome => 'Welcome';

  @override
  String get onbStartMessage =>
      'Create a workspace for your team, or join one when you are invited.';

  @override
  String get onbStartInvitedMessage =>
      'Join a workspace you were invited to, or create your own.';

  @override
  String get onbInvitations => 'Invitations';

  @override
  String get onbInvitationsError => 'Your invitations did not load.';

  @override
  String onbInvitedBy(String name) {
    return 'Invited by $name';
  }

  @override
  String onbInvitedRole(String role) {
    return 'Role: $role';
  }

  @override
  String get onbJoin => 'Join';

  @override
  String onbJoinNamed(String workspace) {
    return 'Join $workspace';
  }

  @override
  String get onbDecline => 'Decline';

  @override
  String onbDeclineNamed(String workspace) {
    return 'Decline the invitation to $workspace';
  }

  @override
  String get onbCreateWorkspace => 'Create a workspace';

  @override
  String get onbWorkspaceGone => 'This workspace no longer exists.';

  @override
  String get onbWorkspaceUnknown => 'A workspace';

  @override
  String get pplMembersTitle => 'Members';

  @override
  String pplPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
      zero: 'No one',
    );
    return '$_temp0';
  }

  @override
  String pplPeopleIn(String workspace, String people) {
    return '$people in $workspace';
  }

  @override
  String get pplSearch => 'Search by name or email';

  @override
  String get pplYou => 'You';

  @override
  String get pplNoMatch => 'No one matches';

  @override
  String get pplNoMatchHint => 'Try another name, or show everyone.';

  @override
  String get pplShowEveryone => 'Show everyone';

  @override
  String pplActionsFor(String name) {
    return 'Actions for $name';
  }

  @override
  String get pplChangeRole => 'Change role';

  @override
  String pplRoleFor(String name) {
    return 'Role for $name';
  }

  @override
  String get pplRemove => 'Remove from workspace';

  @override
  String pplRemoveTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String pplRemoveMessage(String workspace) {
    return 'They lose access to $workspace right away. Tasks they worked on stay.';
  }

  @override
  String get pplRemoveConfirm => 'Remove';

  @override
  String get pplInvite => 'Invite';

  @override
  String get pplInviteTitle => 'Invite someone';

  @override
  String get pplRole => 'Role';

  @override
  String get pplRoleHint => 'Choose a role';

  @override
  String get pplRolesLimited =>
      'Only roles whose permissions you all have yourself are listed.';

  @override
  String pplInviteSent(String email) {
    return 'Invitation sent to $email';
  }

  @override
  String get pplErrEmailEmpty => 'Enter an email address.';

  @override
  String get pplErrEmailInvalid => 'This email address is not complete.';

  @override
  String get pplErrSelf => 'This is your own address.';

  @override
  String get pplErrMember => 'This person is already a member.';

  @override
  String get pplErrInvited => 'This person already has an open invitation.';

  @override
  String get pplErrNoAccount =>
      'No TeamTasks account uses this email. Ask them to sign up, then invite them.';

  @override
  String get pplErrRole => 'Choose a role.';

  @override
  String get pplPendingTitle => 'Pending invitations';

  @override
  String get pplPendingError => 'Invitations did not load';

  @override
  String pplPendingLine(String role, String when) {
    return '$role · $when';
  }

  @override
  String get pplRevoke => 'Revoke';

  @override
  String pplRevokeFor(String email) {
    return 'Revoke the invitation for $email';
  }

  @override
  String get pplRevokeTitle => 'Revoke this invitation?';

  @override
  String pplRevokeMessage(String email) {
    return '$email can no longer join with it. You can send a new one later.';
  }

  @override
  String get pplLoadError => 'This workspace did not load';

  @override
  String get pplRolesTitle => 'Roles and permissions';

  @override
  String get pplRolesSection => 'Roles';

  @override
  String get pplNoRoles => 'No roles yet';

  @override
  String get pplNoRolesHint =>
      'A role decides what someone may do and who reviews their work.';

  @override
  String get pplChainTitle => 'Who reviews whom';

  @override
  String pplChainLink(String role, String manager) {
    return '$role reports to $manager';
  }

  @override
  String pplChainTop(String role) {
    return '$role completes work directly';
  }

  @override
  String pplReportsTo(String role) {
    return 'Reports to $role';
  }

  @override
  String get pplCompletesDirectly => 'Completes work directly';

  @override
  String pplRoleSummary(String people, String line) {
    return '$people · $line';
  }

  @override
  String get pplYourRole => 'Your role';

  @override
  String get pplReportsToLabel => 'Reports to';

  @override
  String get pplReportsToNone => 'No one: completes work directly';

  @override
  String get pplReportsToHelp => 'This role reviews their finished work.';

  @override
  String get pplRoleName => 'Role name';

  @override
  String get pplNameEmpty => 'Enter a name.';

  @override
  String get pplNameTaken => 'Another role has this name.';

  @override
  String pplCycle(String role, String manager) {
    return '$manager already reports to $role, so $role cannot report to $manager.';
  }

  @override
  String get pplCycleSave =>
      'Some roles report to each other in a circle. Change who one of them reports to, then save.';

  @override
  String get pplAddRole => 'Add role';

  @override
  String get pplAddRoleHint => 'For example, Designer';

  @override
  String get pplDeleteRole => 'Delete role';

  @override
  String pplDeleteTitle(String role) {
    return 'Delete $role?';
  }

  @override
  String get pplDeleteMessage =>
      'Roles that report to it will complete work directly. It is deleted when you save.';

  @override
  String pplDeleteMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people have this role. Give them another role first.',
      one: '1 person has this role. Give them another role first.',
    );
    return '$_temp0';
  }

  @override
  String pplDeleteInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending invitations use this role. Revoke them first.',
      one: '1 pending invitation uses this role. Revoke it first.',
    );
    return '$_temp0';
  }

  @override
  String get pplUnsaved => 'Unsaved changes';

  @override
  String get pplSave => 'Save';

  @override
  String get pplDiscard => 'Discard';

  @override
  String get pplDiscardMessage => 'Every role goes back to what is saved.';

  @override
  String get pplKeepEditing => 'Keep editing';

  @override
  String pplConflict(String roles) {
    return 'Someone else also changed $roles. Your version stays until you save or discard.';
  }

  @override
  String pplConflictDeleted(String roles) {
    return 'Someone else deleted $roles, so your edits to it are gone.';
  }

  @override
  String get pplLockOwn =>
      'This is your own role. Someone else has to change its permissions.';

  @override
  String get pplLockNotHeld =>
      'You do not have this permission, so you cannot change it for others.';

  @override
  String get pplLockAdmin =>
      'This admin role has permissions you do not have, so you cannot limit it.';

  @override
  String get pplReadOnly => 'You can view roles, but not change them.';

  @override
  String get pplAllowed => 'Allowed';

  @override
  String get pplNotAllowed => 'Not allowed';

  @override
  String get pplPermissions => 'Permissions';

  @override
  String get pplMatrixNote =>
      'A lock marks what you cannot change: your own role, and permissions you do not have yourself.';

  @override
  String pplCellOn(String role, String permission) {
    return '$role: $permission, on';
  }

  @override
  String pplCellOff(String role, String permission) {
    return '$role: $permission, off';
  }

  @override
  String get pplPermWorkspaceEdit => 'Edit workspace details';

  @override
  String get pplPermWorkspaceEditDesc =>
      'Can change the name, description and color.';

  @override
  String get pplPermWorkspaceDelete => 'Delete the workspace';

  @override
  String get pplPermWorkspaceDeleteDesc =>
      'Can delete the workspace with everything in it. This makes the role an admin role.';

  @override
  String get pplPermTasksAdd => 'Create tasks';

  @override
  String get pplPermTasksAddDesc =>
      'Can create tasks and assign them to people who report to them.';

  @override
  String get pplPermTasksEdit => 'Edit tasks';

  @override
  String get pplPermTasksEditDesc =>
      'Can change any task: its title, details, due date and assignee.';

  @override
  String get pplPermTasksDelete => 'Delete tasks';

  @override
  String get pplPermTasksDeleteDesc => 'Can delete any task for everyone.';

  @override
  String get pplPermRolesAdd => 'Add roles';

  @override
  String get pplPermRolesAddDesc =>
      'Can create roles with permissions they have themselves.';

  @override
  String get pplPermRolesEdit => 'Edit roles';

  @override
  String get pplPermRolesEditDesc =>
      'Can rename roles, change their permissions and choose who reports to whom.';

  @override
  String get pplPermRolesDelete => 'Delete roles';

  @override
  String get pplPermRolesDeleteDesc => 'Can delete roles that nobody has.';

  @override
  String get pplPermPeopleAdd => 'Invite people';

  @override
  String get pplPermPeopleAddDesc =>
      'Can invite people and revoke invitations.';

  @override
  String get pplPermPeopleEdit => 'Change people\'s roles';

  @override
  String get pplPermPeopleEditDesc =>
      'Can give other members a different role.';

  @override
  String get pplPermPeopleDelete => 'Remove people';

  @override
  String get pplPermPeopleDeleteDesc =>
      'Can remove other members from the workspace.';

  @override
  String get tdtPriority => 'Priority';

  @override
  String tdtMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
    );
    return '$_temp0';
  }

  @override
  String tdtHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count h ago',
    );
    return '$_temp0';
  }

  @override
  String tdtDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count d ago',
    );
    return '$_temp0';
  }

  @override
  String stgDeleteTypeWord(String word) {
    return 'Type “$word” to confirm';
  }

  @override
  String get polBCompletedReadOnly =>
      'It is completed. A completed task can only be read and discussed.';

  @override
  String polCInvitation(String workspace, String person, String role) {
    return 'Invitation to $workspace from $person as $role';
  }

  @override
  String polCInvitationPlain(String workspace, String person) {
    return 'Invitation to $workspace from $person';
  }

  @override
  String polCDeleteNeeds(String word) {
    return 'To delete the account, enter your password and type $word.';
  }

  @override
  String get polCDeleteBlocked =>
      'Not available while you are an admin of a workspace.';

  @override
  String polCCellLocked(String cell, String reason) {
    return '$cell, locked. $reason';
  }

  @override
  String polBStep(String title, int index, int total) {
    return '$title, item $index of $total';
  }

  @override
  String polBStepDone(String title, int index, int total) {
    return '$title, item $index of $total, done';
  }

  @override
  String polBSection(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
      zero: 'no tasks',
    );
    return '$title, $_temp0';
  }

  @override
  String polDCountAtLeast(int count) {
    return '$count or more';
  }
}
