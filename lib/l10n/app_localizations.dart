import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'TeamTasks'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Get tasks done, together'**
  String get appTagline;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @switchLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get switchLanguageArabic;

  /// No description provided for @switchLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get switchLanguageEnglish;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get languageSystem;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSectionTitle;

  /// No description provided for @backTooltip.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backTooltip;

  /// No description provided for @closeLabel.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get closeLabel;

  /// No description provided for @cancelLabel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelLabel;

  /// No description provided for @undoLabel.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undoLabel;

  /// No description provided for @applyLabel.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyLabel;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @retryLabel.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retryLabel;

  /// No description provided for @refreshLabel.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshLabel;

  /// No description provided for @refreshShort.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get refreshShort;

  /// No description provided for @clearLabel.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearLabel;

  /// No description provided for @deleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteLabel;

  /// No description provided for @addLabel.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addLabel;

  /// No description provided for @allLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allLabel;

  /// No description provided for @filterLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterLabel;

  /// No description provided for @filterActiveLabel.
  ///
  /// In en, this message translates to:
  /// **'Filter (active)'**
  String get filterActiveLabel;

  /// No description provided for @searchClearTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get searchClearTooltip;

  /// No description provided for @unexpectedErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get unexpectedErrorTitle;

  /// No description provided for @unexpectedErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'Please try again in a moment.'**
  String get unexpectedErrorMessage;

  /// No description provided for @renderErrorFallback.
  ///
  /// In en, this message translates to:
  /// **'Could not display this section'**
  String get renderErrorFallback;

  /// No description provided for @authFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get authFieldName;

  /// No description provided for @authFieldEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authFieldEmail;

  /// No description provided for @authFieldPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authFieldPassword;

  /// No description provided for @authFieldConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authFieldConfirmPassword;

  /// No description provided for @authRequiredFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Required field'**
  String get authRequiredFieldTitle;

  /// No description provided for @authRequiredFieldMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter {field} to continue.'**
  String authRequiredFieldMessage(String field);

  /// No description provided for @authMissingFieldsTitle.
  ///
  /// In en, this message translates to:
  /// **'Missing fields'**
  String get authMissingFieldsTitle;

  /// No description provided for @authMissingFieldsMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete: {fields}.'**
  String authMissingFieldsMessage(String fields);

  /// No description provided for @authInvalidEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid email address'**
  String get authInvalidEmailTitle;

  /// No description provided for @authInvalidEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'Make sure it looks like name@example.com.'**
  String get authInvalidEmailMessage;

  /// No description provided for @authWrongCredentialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Incorrect credentials'**
  String get authWrongCredentialsTitle;

  /// No description provided for @authWrongCredentialsMessage.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get authWrongCredentialsMessage;

  /// No description provided for @authUserDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'Account disabled'**
  String get authUserDisabledTitle;

  /// No description provided for @authUserDisabledMessage.
  ///
  /// In en, this message translates to:
  /// **'This account has been disabled. Contact support for help.'**
  String get authUserDisabledMessage;

  /// No description provided for @authEmailInUseTitle.
  ///
  /// In en, this message translates to:
  /// **'Email already in use'**
  String get authEmailInUseTitle;

  /// No description provided for @authEmailInUseMessage.
  ///
  /// In en, this message translates to:
  /// **'An account already exists with this email. Try signing in instead.'**
  String get authEmailInUseMessage;

  /// No description provided for @authWeakPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Weak password'**
  String get authWeakPasswordTitle;

  /// No description provided for @authWeakPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Use at least 6 characters with a mix of letters and numbers.'**
  String get authWeakPasswordMessage;

  /// No description provided for @authTooManyRequestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts'**
  String get authTooManyRequestsTitle;

  /// No description provided for @authTooManyRequestsMessage.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is temporarily paused. Please wait a moment and try again.'**
  String get authTooManyRequestsMessage;

  /// No description provided for @authNoConnectionTitle.
  ///
  /// In en, this message translates to:
  /// **'No connection'**
  String get authNoConnectionTitle;

  /// No description provided for @authNoConnectionMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your internet connection and try again.'**
  String get authNoConnectionMessage;

  /// No description provided for @authNotAllowedTitle.
  ///
  /// In en, this message translates to:
  /// **'Unavailable right now'**
  String get authNotAllowedTitle;

  /// No description provided for @authNotAllowedMessage.
  ///
  /// In en, this message translates to:
  /// **'Email sign-in is not currently enabled.'**
  String get authNotAllowedMessage;

  /// No description provided for @authTimeoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out'**
  String get authTimeoutTitle;

  /// No description provided for @authTimeoutMessage.
  ///
  /// In en, this message translates to:
  /// **'The connection is unstable right now. Check your network and try again.'**
  String get authTimeoutMessage;

  /// No description provided for @authPermissionDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Access denied'**
  String get authPermissionDeniedTitle;

  /// No description provided for @authPermissionDeniedMessage.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to access this data.'**
  String get authPermissionDeniedMessage;

  /// No description provided for @authNetworkUnstableTitle.
  ///
  /// In en, this message translates to:
  /// **'Unstable network'**
  String get authNetworkUnstableTitle;

  /// No description provided for @authNetworkUnstableMessage.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Changes will sync automatically once connection improves.'**
  String get authNetworkUnstableMessage;

  /// No description provided for @validationNameTooShortTitle.
  ///
  /// In en, this message translates to:
  /// **'Name is too short'**
  String get validationNameTooShortTitle;

  /// No description provided for @validationNameTooShortMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name so your team recognizes you.'**
  String get validationNameTooShortMessage;

  /// No description provided for @validationNameTooLongTitle.
  ///
  /// In en, this message translates to:
  /// **'Name is too long'**
  String get validationNameTooLongTitle;

  /// No description provided for @validationPasswordTooShortTitle.
  ///
  /// In en, this message translates to:
  /// **'Password is too short'**
  String get validationPasswordTooShortTitle;

  /// No description provided for @validationPasswordTooShortMessage.
  ///
  /// In en, this message translates to:
  /// **'Must be at least 6 characters.'**
  String get validationPasswordTooShortMessage;

  /// No description provided for @validationPasswordsMismatchTitle.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get validationPasswordsMismatchTitle;

  /// No description provided for @validationPasswordsMismatchMessage.
  ///
  /// In en, this message translates to:
  /// **'Re-enter the same password in the confirmation field.'**
  String get validationPasswordsMismatchMessage;

  /// No description provided for @validationDisplayNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name'**
  String get validationDisplayNameEmpty;

  /// No description provided for @validationDisplayNameShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters'**
  String get validationDisplayNameShort;

  /// No description provided for @validationInvalidHttpUrl.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid URL starting with http:// or https://'**
  String get validationInvalidHttpUrl;

  /// No description provided for @authSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get authSignInTitle;

  /// No description provided for @authSignInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue managing your team tasks'**
  String get authSignInSubtitle;

  /// No description provided for @authSignUpTitle.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSignUpTitle;

  /// No description provided for @authSignUpSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account to organize tasks with your team'**
  String get authSignUpSubtitle;

  /// No description provided for @authFullNameHint.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get authFullNameHint;

  /// No description provided for @authEmailHint.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get authEmailHint;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordHint;

  /// No description provided for @authConfirmPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get authConfirmPasswordHint;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPasswordLink;

  /// No description provided for @authSignInButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignInButton;

  /// No description provided for @authSignUpButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSignUpButton;

  /// No description provided for @authHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccountPrompt;

  /// No description provided for @authNoAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get authNoAccountPrompt;

  /// No description provided for @authSwitchToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSwitchToSignIn;

  /// No description provided for @authSwitchToSignUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authSwitchToSignUp;

  /// No description provided for @authShowPasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPasswordTooltip;

  /// No description provided for @authHidePasswordTooltip.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePasswordTooltip;

  /// No description provided for @authFieldEnterHint.
  ///
  /// In en, this message translates to:
  /// **'Enter {label}'**
  String authFieldEnterHint(String label);

  /// No description provided for @authVerifyRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get authVerifyRequiredTitle;

  /// No description provided for @authVerifyRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Open the verification link sent to {email} to continue.'**
  String authVerifyRequiredMessage(String email);

  /// No description provided for @authSignedInTitle.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get authSignedInTitle;

  /// No description provided for @authWelcomeBackUser.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}'**
  String authWelcomeBackUser(String name);

  /// No description provided for @authAccountCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Account created'**
  String get authAccountCreatedTitle;

  /// No description provided for @authVerificationSentMessage.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification link to {email}.'**
  String authVerificationSentMessage(String email);

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address and we will send you a password reset link.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @forgotPasswordSendButton.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get forgotPasswordSendButton;

  /// No description provided for @forgotPasswordBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get forgotPasswordBackToLogin;

  /// No description provided for @forgotPasswordSentTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset link sent'**
  String get forgotPasswordSentTitle;

  /// No description provided for @forgotPasswordSentMessage.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox at {email}.'**
  String forgotPasswordSentMessage(String email);

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailSentTo.
  ///
  /// In en, this message translates to:
  /// **'Verification email sent to {email}'**
  String verifyEmailSentTo(String email);

  /// No description provided for @verifyEmailInboxFallback.
  ///
  /// In en, this message translates to:
  /// **'Check your email inbox to verify your account.'**
  String get verifyEmailInboxFallback;

  /// No description provided for @verifyEmailAlreadyVerified.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified'**
  String get verifyEmailAlreadyVerified;

  /// No description provided for @verifyEmailResend.
  ///
  /// In en, this message translates to:
  /// **'Resend email'**
  String get verifyEmailResend;

  /// No description provided for @verifyEmailSignOutUseAnother.
  ///
  /// In en, this message translates to:
  /// **'Sign out and use another email'**
  String get verifyEmailSignOutUseAnother;

  /// No description provided for @verifyEmailResendCountdown.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String verifyEmailResendCountdown(int seconds);

  /// No description provided for @verifyEmailResentTitle.
  ///
  /// In en, this message translates to:
  /// **'Verification resent'**
  String get verifyEmailResentTitle;

  /// No description provided for @verifyEmailResentMessage.
  ///
  /// In en, this message translates to:
  /// **'We sent a new verification link to your email.'**
  String get verifyEmailResentMessage;

  /// No description provided for @verifyEmailSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Email verified'**
  String get verifyEmailSuccessTitle;

  /// No description provided for @verifyEmailSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Everything is ready, let\'s go!'**
  String get verifyEmailSuccessMessage;

  /// No description provided for @verifyEmailNotYetTitle.
  ///
  /// In en, this message translates to:
  /// **'Not verified yet'**
  String get verifyEmailNotYetTitle;

  /// No description provided for @verifyEmailNotYetMessage.
  ///
  /// In en, this message translates to:
  /// **'Open the verification link in your email, then try again.'**
  String get verifyEmailNotYetMessage;

  /// No description provided for @navMyTasks.
  ///
  /// In en, this message translates to:
  /// **'My Tasks'**
  String get navMyTasks;

  /// No description provided for @navAssignedShort.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get navAssignedShort;

  /// No description provided for @navAssignedFull.
  ///
  /// In en, this message translates to:
  /// **'Assigned by me'**
  String get navAssignedFull;

  /// No description provided for @navHistoryShort.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistoryShort;

  /// No description provided for @navHistoryFull.
  ///
  /// In en, this message translates to:
  /// **'Task history'**
  String get navHistoryFull;

  /// No description provided for @navWorkspaceShort.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get navWorkspaceShort;

  /// No description provided for @navWorkspaceFull.
  ///
  /// In en, this message translates to:
  /// **'Workspace settings'**
  String get navWorkspaceFull;

  /// No description provided for @navNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get navNotifications;

  /// No description provided for @navAddWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Create new workspace'**
  String get navAddWorkspace;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @menuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menuTooltip;

  /// No description provided for @addTaskTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get addTaskTooltip;

  /// No description provided for @defaultUserName.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get defaultUserName;

  /// No description provided for @accountLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load account info'**
  String get accountLoadError;

  /// No description provided for @networkOfflineBanner.
  ///
  /// In en, this message translates to:
  /// **'No internet connection · Showing saved data'**
  String get networkOfflineBanner;

  /// No description provided for @networkSyncingBanner.
  ///
  /// In en, this message translates to:
  /// **'Syncing local changes...'**
  String get networkSyncingBanner;

  /// No description provided for @networkDegradedBanner.
  ///
  /// In en, this message translates to:
  /// **'Slow connection · Updates may be delayed'**
  String get networkDegradedBanner;

  /// No description provided for @workspaceLoadErrorRetry.
  ///
  /// In en, this message translates to:
  /// **'Load failed · Retry'**
  String get workspaceLoadErrorRetry;

  /// No description provided for @workspaceSwitchSemantics.
  ///
  /// In en, this message translates to:
  /// **'Switch workspace: {name}'**
  String workspaceSwitchSemantics(String name);

  /// No description provided for @workspaceDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get workspaceDefaultName;

  /// No description provided for @workspacesSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Workspaces'**
  String get workspacesSheetTitle;

  /// No description provided for @workspaceSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search workspaces...'**
  String get workspaceSearchHint;

  /// No description provided for @workspaceNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matching workspaces'**
  String get workspaceNoMatches;

  /// No description provided for @workspaceRoleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No roles} =1{1 role} other{{count} roles}}'**
  String workspaceRoleCount(int count);

  /// No description provided for @noWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'No workspace yet'**
  String get noWorkspaceTitle;

  /// No description provided for @noWorkspaceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create a new workspace to organize tasks and invite your team.'**
  String get noWorkspaceSubtitle;

  /// No description provided for @noWorkspaceButton.
  ///
  /// In en, this message translates to:
  /// **'Create workspace'**
  String get noWorkspaceButton;

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get unsavedChangesTitle;

  /// No description provided for @unsavedChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved edits. Leave without saving?'**
  String get unsavedChangesMessage;

  /// No description provided for @unsavedChangesStay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get unsavedChangesStay;

  /// No description provided for @unsavedChangesLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get unsavedChangesLeave;

  /// No description provided for @tasksSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search tasks...'**
  String get tasksSearchHint;

  /// No description provided for @tasksLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load tasks'**
  String get tasksLoadError;

  /// No description provided for @tasksNoFilterMatches.
  ///
  /// In en, this message translates to:
  /// **'No tasks match your search or filter'**
  String get tasksNoFilterMatches;

  /// No description provided for @myTasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks assigned to you right now'**
  String get myTasksEmpty;

  /// No description provided for @assignedTasksEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t assigned any tasks yet'**
  String get assignedTasksEmpty;

  /// No description provided for @taskHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Task history is empty'**
  String get taskHistoryEmpty;

  /// No description provided for @sectionAwaitingReview.
  ///
  /// In en, this message translates to:
  /// **'Awaiting your review'**
  String get sectionAwaitingReview;

  /// No description provided for @sectionInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get sectionInProgress;

  /// No description provided for @sectionPendingReview.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get sectionPendingReview;

  /// No description provided for @sectionRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get sectionRejected;

  /// No description provided for @sectionCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get sectionCompleted;

  /// No description provided for @untitledTask.
  ///
  /// In en, this message translates to:
  /// **'Untitled task'**
  String get untitledTask;

  /// No description provided for @noRole.
  ///
  /// In en, this message translates to:
  /// **'No role'**
  String get noRole;

  /// No description provided for @memberFallback.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get memberFallback;

  /// No description provided for @priorityNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get priorityNormal;

  /// No description provided for @prioritySuggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get prioritySuggestion;

  /// No description provided for @priorityUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get priorityUrgent;

  /// No description provided for @priorityVeryUrgent.
  ///
  /// In en, this message translates to:
  /// **'Very urgent'**
  String get priorityVeryUrgent;

  /// No description provided for @statusAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get statusAssigned;

  /// No description provided for @statusSubmittedForReview.
  ///
  /// In en, this message translates to:
  /// **'Pending review'**
  String get statusSubmittedForReview;

  /// No description provided for @statusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get statusUnderReview;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @addTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get addTaskTitle;

  /// No description provided for @editTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get editTaskTitle;

  /// No description provided for @taskSectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Task details'**
  String get taskSectionDetails;

  /// No description provided for @taskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Task title'**
  String get taskTitleLabel;

  /// No description provided for @taskTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a task title'**
  String get taskTitleRequired;

  /// No description provided for @taskDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Task description'**
  String get taskDescriptionLabel;

  /// No description provided for @taskSectionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get taskSectionSettings;

  /// No description provided for @taskTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get taskTypeLabel;

  /// No description provided for @taskAssignToLabel.
  ///
  /// In en, this message translates to:
  /// **'Assign to'**
  String get taskAssignToLabel;

  /// No description provided for @taskAssigneeSelfSuffix.
  ///
  /// In en, this message translates to:
  /// **'{name} (You)'**
  String taskAssigneeSelfSuffix(String name);

  /// No description provided for @taskNoEligibleMembers.
  ///
  /// In en, this message translates to:
  /// **'No available members'**
  String get taskNoEligibleMembers;

  /// No description provided for @taskSelectMemberHint.
  ///
  /// In en, this message translates to:
  /// **'Select a person'**
  String get taskSelectMemberHint;

  /// No description provided for @taskSelectMemberRequired.
  ///
  /// In en, this message translates to:
  /// **'Please select someone to assign'**
  String get taskSelectMemberRequired;

  /// No description provided for @taskSaveButton.
  ///
  /// In en, this message translates to:
  /// **'Save task'**
  String get taskSaveButton;

  /// No description provided for @taskSaveChangesButton.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get taskSaveChangesButton;

  /// No description provided for @taskMissingAssigneeMessage.
  ///
  /// In en, this message translates to:
  /// **'Please select a person to assign the task to.'**
  String get taskMissingAssigneeMessage;

  /// No description provided for @taskCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Task created'**
  String get taskCreatedToast;

  /// No description provided for @taskUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Task updated'**
  String get taskUpdatedToast;

  /// No description provided for @taskCreateErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not create task'**
  String get taskCreateErrorToast;

  /// No description provided for @taskUpdateErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not update task'**
  String get taskUpdateErrorToast;

  /// No description provided for @taskDetailTitleFallback.
  ///
  /// In en, this message translates to:
  /// **'Task details'**
  String get taskDetailTitleFallback;

  /// No description provided for @taskDetailUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Not specified'**
  String get taskDetailUnassigned;

  /// No description provided for @taskDetailMemberUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Member unavailable'**
  String get taskDetailMemberUnavailable;

  /// No description provided for @taskDetailRejectionReasonTitle.
  ///
  /// In en, this message translates to:
  /// **'Rejection reason'**
  String get taskDetailRejectionReasonTitle;

  /// No description provided for @taskDetailSectionDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get taskDetailSectionDetails;

  /// No description provided for @taskDetailNoDescription.
  ///
  /// In en, this message translates to:
  /// **'No extra description for this task.'**
  String get taskDetailNoDescription;

  /// No description provided for @taskDetailCreator.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get taskDetailCreator;

  /// No description provided for @taskDetailCurrentAssignee.
  ///
  /// In en, this message translates to:
  /// **'Current assignee'**
  String get taskDetailCurrentAssignee;

  /// No description provided for @taskDetailCreatedAt.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get taskDetailCreatedAt;

  /// No description provided for @taskDetailLastSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Last submitted'**
  String get taskDetailLastSubmitted;

  /// No description provided for @taskDetailRejectedAt.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get taskDetailRejectedAt;

  /// No description provided for @taskDetailCompletedAt.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get taskDetailCompletedAt;

  /// No description provided for @taskDetailResubmitReview.
  ///
  /// In en, this message translates to:
  /// **'Resubmit for review'**
  String get taskDetailResubmitReview;

  /// No description provided for @taskDetailMarkCompleteReview.
  ///
  /// In en, this message translates to:
  /// **'Mark complete (send for review)'**
  String get taskDetailMarkCompleteReview;

  /// No description provided for @taskDetailCompleteTask.
  ///
  /// In en, this message translates to:
  /// **'Complete task'**
  String get taskDetailCompleteTask;

  /// No description provided for @taskDetailSendTo.
  ///
  /// In en, this message translates to:
  /// **'Send to {name} for review'**
  String taskDetailSendTo(String name);

  /// No description provided for @taskDetailResubmitTo.
  ///
  /// In en, this message translates to:
  /// **'Resubmit to {name} for review'**
  String taskDetailResubmitTo(String name);

  /// No description provided for @taskDetailReviewerDecision.
  ///
  /// In en, this message translates to:
  /// **'Reviewer decision'**
  String get taskDetailReviewerDecision;

  /// No description provided for @taskDetailNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason for rejection (required to reject)'**
  String get taskDetailNotesLabel;

  /// No description provided for @taskDetailRejectReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a reason so the assignee knows what to change.'**
  String get taskDetailRejectReasonRequired;

  /// No description provided for @taskDetailApproveButton.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get taskDetailApproveButton;

  /// No description provided for @taskDetailRejectButton.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get taskDetailRejectButton;

  /// No description provided for @taskDetailAwaitingReviewerNote.
  ///
  /// In en, this message translates to:
  /// **'This task is awaiting a reviewer decision.'**
  String get taskDetailAwaitingReviewerNote;

  /// No description provided for @taskDetailEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get taskDetailEditTooltip;

  /// No description provided for @taskDetailReassignTooltip.
  ///
  /// In en, this message translates to:
  /// **'Reassign task'**
  String get taskDetailReassignTooltip;

  /// No description provided for @taskDetailDeleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get taskDetailDeleteTooltip;

  /// No description provided for @taskDetailDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get taskDetailDeleteTitle;

  /// No description provided for @taskDetailDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this task? This cannot be undone.'**
  String get taskDetailDeleteMessage;

  /// No description provided for @taskDetailNoMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'No available members'**
  String get taskDetailNoMembersTitle;

  /// No description provided for @taskDetailNoMembersMessage.
  ///
  /// In en, this message translates to:
  /// **'There is no one available to assign this task to.'**
  String get taskDetailNoMembersMessage;

  /// No description provided for @taskDetailReassignTitle.
  ///
  /// In en, this message translates to:
  /// **'Reassign task'**
  String get taskDetailReassignTitle;

  /// No description provided for @taskDetailReassignPrompt.
  ///
  /// In en, this message translates to:
  /// **'Select who should take over this task:'**
  String get taskDetailReassignPrompt;

  /// No description provided for @taskDetailAssignAction.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get taskDetailAssignAction;

  /// No description provided for @taskDetailMembersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load members'**
  String get taskDetailMembersLoadError;

  /// No description provided for @taskCompletedToast.
  ///
  /// In en, this message translates to:
  /// **'Task completed'**
  String get taskCompletedToast;

  /// No description provided for @taskSubmittedToast.
  ///
  /// In en, this message translates to:
  /// **'Submitted for review'**
  String get taskSubmittedToast;

  /// No description provided for @taskApprovedToast.
  ///
  /// In en, this message translates to:
  /// **'Task approved'**
  String get taskApprovedToast;

  /// No description provided for @taskApprovalUndoneToast.
  ///
  /// In en, this message translates to:
  /// **'Approval undone'**
  String get taskApprovalUndoneToast;

  /// No description provided for @taskApproveErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not approve task'**
  String get taskApproveErrorToast;

  /// No description provided for @taskRejectedToast.
  ///
  /// In en, this message translates to:
  /// **'Task rejected'**
  String get taskRejectedToast;

  /// No description provided for @taskRejectErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not reject task'**
  String get taskRejectErrorToast;

  /// No description provided for @taskDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Task deleted'**
  String get taskDeletedToast;

  /// No description provided for @taskDeleteErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not delete task'**
  String get taskDeleteErrorToast;

  /// No description provided for @taskReassignedToast.
  ///
  /// In en, this message translates to:
  /// **'Task reassigned'**
  String get taskReassignedToast;

  /// No description provided for @taskReassignErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not reassign task'**
  String get taskReassignErrorToast;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load notifications right now'**
  String get notificationsLoadError;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications right now'**
  String get notificationsEmpty;

  /// No description provided for @notificationDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get notificationDefaultTitle;

  /// No description provided for @notificationDefaultBody.
  ///
  /// In en, this message translates to:
  /// **'No additional details'**
  String get notificationDefaultBody;

  /// No description provided for @notificationViewTask.
  ///
  /// In en, this message translates to:
  /// **'View task'**
  String get notificationViewTask;

  /// No description provided for @notificationInviteFrom.
  ///
  /// In en, this message translates to:
  /// **'Invites you to join {workspace}'**
  String notificationInviteFrom(String workspace);

  /// No description provided for @notificationRoleBadge.
  ///
  /// In en, this message translates to:
  /// **'Role: {role}'**
  String notificationRoleBadge(String role);

  /// No description provided for @acceptLabel.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get acceptLabel;

  /// No description provided for @rejectLabel.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get rejectLabel;

  /// No description provided for @declineInvitationTitle.
  ///
  /// In en, this message translates to:
  /// **'Decline invitation?'**
  String get declineInvitationTitle;

  /// No description provided for @declineInvitationMessage.
  ///
  /// In en, this message translates to:
  /// **'You won\'t join {workspace}. Whoever invited you can send a new invitation.'**
  String declineInvitationMessage(String workspace);

  /// No description provided for @notificationsAllReadToast.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read'**
  String get notificationsAllReadToast;

  /// No description provided for @notificationsUpdateErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not update notifications'**
  String get notificationsUpdateErrorToast;

  /// No description provided for @invitationAcceptedToast.
  ///
  /// In en, this message translates to:
  /// **'Invitation accepted'**
  String get invitationAcceptedToast;

  /// No description provided for @invitationAcceptErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not accept invitation'**
  String get invitationAcceptErrorToast;

  /// No description provided for @invitationRejectedToast.
  ///
  /// In en, this message translates to:
  /// **'Invitation declined'**
  String get invitationRejectedToast;

  /// No description provided for @invitationRejectErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not decline invitation'**
  String get invitationRejectErrorToast;

  /// No description provided for @invitationDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation details'**
  String get invitationDetailTitle;

  /// No description provided for @invitationWorkspaceMissing.
  ///
  /// In en, this message translates to:
  /// **'Sorry, this workspace no longer exists.'**
  String get invitationWorkspaceMissing;

  /// No description provided for @invitationSenderLabel.
  ///
  /// In en, this message translates to:
  /// **'Invited by'**
  String get invitationSenderLabel;

  /// No description provided for @invitationRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Proposed role'**
  String get invitationRoleLabel;

  /// No description provided for @invitationAcceptJoin.
  ///
  /// In en, this message translates to:
  /// **'Accept & join'**
  String get invitationAcceptJoin;

  /// No description provided for @invitationRejectAction.
  ///
  /// In en, this message translates to:
  /// **'Decline invitation'**
  String get invitationRejectAction;

  /// No description provided for @invitationLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load invitation details.'**
  String get invitationLoadError;

  /// No description provided for @invitationInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Sorry, this invitation is no longer valid.'**
  String get invitationInvalidError;

  /// No description provided for @workspaceSettingsEditWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Edit workspace'**
  String get workspaceSettingsEditWorkspace;

  /// No description provided for @workspaceSettingsEditScheme.
  ///
  /// In en, this message translates to:
  /// **'Edit organization structure'**
  String get workspaceSettingsEditScheme;

  /// No description provided for @workspaceSettingsMembersPermissions.
  ///
  /// In en, this message translates to:
  /// **'Members & permissions'**
  String get workspaceSettingsMembersPermissions;

  /// No description provided for @addWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Create workspace'**
  String get addWorkspaceTitle;

  /// No description provided for @workspaceDetailsHeading.
  ///
  /// In en, this message translates to:
  /// **'Workspace details'**
  String get workspaceDetailsHeading;

  /// No description provided for @workspaceNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Workspace name'**
  String get workspaceNameLabel;

  /// No description provided for @workspaceNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Product Launch'**
  String get workspaceNameHint;

  /// No description provided for @workspaceDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get workspaceDescriptionLabel;

  /// No description provided for @workspaceDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Short description to help the team understand this workspace...'**
  String get workspaceDescriptionHint;

  /// No description provided for @workspaceColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Workspace color'**
  String get workspaceColorLabel;

  /// No description provided for @createButton.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createButton;

  /// No description provided for @workspaceNameRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a workspace name.'**
  String get workspaceNameRequiredMessage;

  /// No description provided for @workspaceCreatedToast.
  ///
  /// In en, this message translates to:
  /// **'Workspace created'**
  String get workspaceCreatedToast;

  /// No description provided for @workspaceCreateErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not create workspace'**
  String get workspaceCreateErrorToast;

  /// No description provided for @editWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit workspace'**
  String get editWorkspaceTitle;

  /// No description provided for @workspaceDescriptionShortHint.
  ///
  /// In en, this message translates to:
  /// **'Short description...'**
  String get workspaceDescriptionShortHint;

  /// No description provided for @workspaceLogoUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Logo URL (optional)'**
  String get workspaceLogoUrlLabel;

  /// No description provided for @deleteWorkspaceButton.
  ///
  /// In en, this message translates to:
  /// **'Delete workspace'**
  String get deleteWorkspaceButton;

  /// No description provided for @invalidUrlToastTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid URL'**
  String get invalidUrlToastTitle;

  /// No description provided for @workspaceUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Workspace updated'**
  String get workspaceUpdatedToast;

  /// No description provided for @workspaceUpdateErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not update workspace'**
  String get workspaceUpdateErrorToast;

  /// No description provided for @workspaceDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Workspace deleted'**
  String get workspaceDeletedToast;

  /// No description provided for @workspaceDeleteErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not delete workspace'**
  String get workspaceDeleteErrorToast;

  /// No description provided for @deleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Are you sure?'**
  String get deleteConfirmTitle;

  /// No description provided for @deleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. This will permanently delete the workspace and all associated data.'**
  String get deleteConfirmBody;

  /// No description provided for @deleteConfirmPrompt.
  ///
  /// In en, this message translates to:
  /// **'To confirm, please type \"{workspaceName}\" below:'**
  String deleteConfirmPrompt(String workspaceName);

  /// No description provided for @deleteForeverButton.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deleteForeverButton;

  /// No description provided for @colorPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a color'**
  String get colorPickerTitle;

  /// No description provided for @colorPickerCustomLabel.
  ///
  /// In en, this message translates to:
  /// **'Pick a custom color'**
  String get colorPickerCustomLabel;

  /// No description provided for @schemeScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Organization structure'**
  String get schemeScreenTitle;

  /// No description provided for @schemeAddRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Add a new job title'**
  String get schemeAddRoleLabel;

  /// No description provided for @schemeAddRoleHint.
  ///
  /// In en, this message translates to:
  /// **'Enter role title (e.g. Manager)'**
  String get schemeAddRoleHint;

  /// No description provided for @schemeRolesSection.
  ///
  /// In en, this message translates to:
  /// **'Roles & hierarchy'**
  String get schemeRolesSection;

  /// No description provided for @schemeEmptyRoles.
  ///
  /// In en, this message translates to:
  /// **'No job titles added yet'**
  String get schemeEmptyRoles;

  /// No description provided for @schemeAdminBadge.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get schemeAdminBadge;

  /// No description provided for @schemeDeleteRoleTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete role'**
  String get schemeDeleteRoleTooltip;

  /// No description provided for @schemeReportsToLabel.
  ///
  /// In en, this message translates to:
  /// **'Reports to'**
  String get schemeReportsToLabel;

  /// No description provided for @schemeNoManagerOption.
  ///
  /// In en, this message translates to:
  /// **'— (None)'**
  String get schemeNoManagerOption;

  /// No description provided for @schemeSelectAllAdmin.
  ///
  /// In en, this message translates to:
  /// **'Select all (Admin)'**
  String get schemeSelectAllAdmin;

  /// No description provided for @schemeSelectAllAdminSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Grant all permissions to this role'**
  String get schemeSelectAllAdminSubtitle;

  /// No description provided for @permCategoryTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get permCategoryTasks;

  /// No description provided for @permCategoryMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get permCategoryMessages;

  /// No description provided for @permCategoryWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get permCategoryWorkspace;

  /// No description provided for @permCategoryRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get permCategoryRoles;

  /// No description provided for @permCategoryPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get permCategoryPeople;

  /// No description provided for @permActionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get permActionAdd;

  /// No description provided for @permActionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get permActionEdit;

  /// No description provided for @permActionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get permActionDelete;

  /// No description provided for @schemeRoleExistsTitle.
  ///
  /// In en, this message translates to:
  /// **'Role already exists'**
  String get schemeRoleExistsTitle;

  /// No description provided for @schemeRoleExistsMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a different name for this role.'**
  String get schemeRoleExistsMessage;

  /// No description provided for @schemeCannotDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete this role'**
  String get schemeCannotDeleteTitle;

  /// No description provided for @schemeKeepOneAdminMessage.
  ///
  /// In en, this message translates to:
  /// **'At least one role must keep full admin permissions.'**
  String get schemeKeepOneAdminMessage;

  /// No description provided for @schemePendingInvitesMessage.
  ///
  /// In en, this message translates to:
  /// **'There are {count} pending invitations for this role.'**
  String schemePendingInvitesMessage(int count);

  /// No description provided for @schemeActiveMembersMessage.
  ///
  /// In en, this message translates to:
  /// **'There are {count} active members with this role.'**
  String schemeActiveMembersMessage(int count);

  /// No description provided for @schemeVerifyRoleError.
  ///
  /// In en, this message translates to:
  /// **'Could not verify role usage'**
  String get schemeVerifyRoleError;

  /// No description provided for @schemeCycleWarning.
  ///
  /// In en, this message translates to:
  /// **'Circular reporting hierarchy is not allowed'**
  String get schemeCycleWarning;

  /// No description provided for @schemeCannotRemovePermission.
  ///
  /// In en, this message translates to:
  /// **'Cannot remove this permission'**
  String get schemeCannotRemovePermission;

  /// No description provided for @schemeCannotRemoveAllPermissions.
  ///
  /// In en, this message translates to:
  /// **'Cannot remove all permissions'**
  String get schemeCannotRemoveAllPermissions;

  /// No description provided for @schemeSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Organization structure saved'**
  String get schemeSavedToast;

  /// No description provided for @schemeSaveErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not save organization structure'**
  String get schemeSaveErrorToast;

  /// No description provided for @workspaceUsersTitle.
  ///
  /// In en, this message translates to:
  /// **'Workspace members'**
  String get workspaceUsersTitle;

  /// No description provided for @workspaceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Workspace not found'**
  String get workspaceNotFound;

  /// No description provided for @workspaceUsersListTitle.
  ///
  /// In en, this message translates to:
  /// **'Members list'**
  String get workspaceUsersListTitle;

  /// No description provided for @workspaceUsersSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email...'**
  String get workspaceUsersSearchHint;

  /// No description provided for @workspaceUsersUnassignedFilter.
  ///
  /// In en, this message translates to:
  /// **'No role'**
  String get workspaceUsersUnassignedFilter;

  /// No description provided for @workspaceUsersNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No members found'**
  String get workspaceUsersNoneFound;

  /// No description provided for @workspaceUsersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load members'**
  String get workspaceUsersLoadError;

  /// No description provided for @workspaceDataLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load workspace data'**
  String get workspaceDataLoadError;

  /// No description provided for @workspaceNoRolesTitle.
  ///
  /// In en, this message translates to:
  /// **'No roles in this workspace'**
  String get workspaceNoRolesTitle;

  /// No description provided for @workspaceNoRolesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure the role hierarchy (e.g. Manager, Member) before inviting people.'**
  String get workspaceNoRolesSubtitle;

  /// No description provided for @workspaceSetupRolesButton.
  ///
  /// In en, this message translates to:
  /// **'Configure roles & structure'**
  String get workspaceSetupRolesButton;

  /// No description provided for @inviteMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite new member'**
  String get inviteMemberTitle;

  /// No description provided for @inviteRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Assign role'**
  String get inviteRoleLabel;

  /// No description provided for @inviteSendButton.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get inviteSendButton;

  /// No description provided for @editRoleLabel.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get editRoleLabel;

  /// No description provided for @removeMemberTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get removeMemberTooltip;

  /// No description provided for @changeRoleDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get changeRoleDialogTitle;

  /// No description provided for @removeMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove member'**
  String get removeMemberTitle;

  /// No description provided for @removeMemberConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove {name} from this workspace?'**
  String removeMemberConfirm(String name);

  /// No description provided for @cannotRemoveSelfTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot remove yourself'**
  String get cannotRemoveSelfTitle;

  /// No description provided for @cannotRemoveMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot remove this member'**
  String get cannotRemoveMemberTitle;

  /// No description provided for @onlyAdminSelfMessage.
  ///
  /// In en, this message translates to:
  /// **'You are the only admin in this workspace.'**
  String get onlyAdminSelfMessage;

  /// No description provided for @keepOneAdminMessage.
  ///
  /// In en, this message translates to:
  /// **'At least one admin must remain in the workspace.'**
  String get keepOneAdminMessage;

  /// No description provided for @inviteEnterEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter an email address.'**
  String get inviteEnterEmailMessage;

  /// No description provided for @inviteValidEmailMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address.'**
  String get inviteValidEmailMessage;

  /// No description provided for @inviteSelectRoleMessage.
  ///
  /// In en, this message translates to:
  /// **'Please select a role.'**
  String get inviteSelectRoleMessage;

  /// No description provided for @inviteSelfWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot add yourself'**
  String get inviteSelfWarningTitle;

  /// No description provided for @inviteSelfWarningMessage.
  ///
  /// In en, this message translates to:
  /// **'You are already a member of this workspace.'**
  String get inviteSelfWarningMessage;

  /// No description provided for @inviteAlreadyMemberTitle.
  ///
  /// In en, this message translates to:
  /// **'Already a member'**
  String get inviteAlreadyMemberTitle;

  /// No description provided for @inviteAlreadyMemberMessage.
  ///
  /// In en, this message translates to:
  /// **'This user is already a member of the workspace.'**
  String get inviteAlreadyMemberMessage;

  /// No description provided for @inviteAlreadySentTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation already sent'**
  String get inviteAlreadySentTitle;

  /// No description provided for @inviteAlreadySentMessage.
  ///
  /// In en, this message translates to:
  /// **'This user already has a pending invitation.'**
  String get inviteAlreadySentMessage;

  /// No description provided for @inviteUserNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'User not found'**
  String get inviteUserNotFoundTitle;

  /// No description provided for @inviteUserNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check the email address and try again.'**
  String get inviteUserNotFoundMessage;

  /// No description provided for @inviteSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Member invited'**
  String get inviteSuccessTitle;

  /// No description provided for @inviteSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Waiting for them to accept the invitation.'**
  String get inviteSuccessMessage;

  /// No description provided for @inviteErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not invite user'**
  String get inviteErrorTitle;

  /// No description provided for @cannotChangeRoleTitle.
  ///
  /// In en, this message translates to:
  /// **'Cannot change this role'**
  String get cannotChangeRoleTitle;

  /// No description provided for @roleUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Role updated'**
  String get roleUpdatedToast;

  /// No description provided for @roleUpdateErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not update role'**
  String get roleUpdateErrorToast;

  /// No description provided for @memberRemovedToast.
  ///
  /// In en, this message translates to:
  /// **'Member removed'**
  String get memberRemovedToast;

  /// No description provided for @memberRemoveErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not remove member'**
  String get memberRemoveErrorToast;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @accountNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'Account details could not be found.'**
  String get accountNotFoundMessage;

  /// No description provided for @settingsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load settings data.'**
  String get settingsLoadError;

  /// No description provided for @settingsThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsThemeTitle;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @settingsStatusAppTitle.
  ///
  /// In en, this message translates to:
  /// **'Status & App'**
  String get settingsStatusAppTitle;

  /// No description provided for @statusConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get statusConnected;

  /// No description provided for @statusSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get statusSyncing;

  /// No description provided for @statusOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline (local mode)'**
  String get statusOffline;

  /// No description provided for @statusSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow connection'**
  String get statusSlow;

  /// No description provided for @appVersionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String appVersionLabel(String version);

  /// No description provided for @clearCacheButton.
  ///
  /// In en, this message translates to:
  /// **'Clear cached data'**
  String get clearCacheButton;

  /// No description provided for @clearCacheDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear cached data'**
  String get clearCacheDialogTitle;

  /// No description provided for @clearCacheDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Locally cached items will be cleared and reloaded from the server when needed.'**
  String get clearCacheDialogMessage;

  /// No description provided for @clearCacheConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearCacheConfirmButton;

  /// No description provided for @clearCacheSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Cache cleared'**
  String get clearCacheSuccessTitle;

  /// No description provided for @clearCacheSuccessMessage.
  ///
  /// In en, this message translates to:
  /// **'Data will refresh automatically while online.'**
  String get clearCacheSuccessMessage;

  /// No description provided for @editProfileButton.
  ///
  /// In en, this message translates to:
  /// **'Edit account details'**
  String get editProfileButton;

  /// No description provided for @logoutButton.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logoutButton;

  /// No description provided for @logoutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get logoutConfirmTitle;

  /// No description provided for @logoutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get logoutConfirmMessage;

  /// No description provided for @editProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileTitle;

  /// No description provided for @personalInfoHeading.
  ///
  /// In en, this message translates to:
  /// **'Personal information'**
  String get personalInfoHeading;

  /// No description provided for @profileFullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get profileFullNameLabel;

  /// No description provided for @profileAvatarUrlLabel.
  ///
  /// In en, this message translates to:
  /// **'Avatar URL'**
  String get profileAvatarUrlLabel;

  /// No description provided for @profileAvatarUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to remove photo'**
  String get profileAvatarUrlHint;

  /// No description provided for @profileDobLabel.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get profileDobLabel;

  /// No description provided for @profileClearDobTooltip.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get profileClearDobTooltip;

  /// No description provided for @profileSelectDob.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth'**
  String get profileSelectDob;

  /// No description provided for @invalidDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid details'**
  String get invalidDataTitle;

  /// No description provided for @profileUpdatedToast.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profileUpdatedToast;

  /// No description provided for @profileUpdateErrorToast.
  ///
  /// In en, this message translates to:
  /// **'Could not update profile'**
  String get profileUpdateErrorToast;

  /// No description provided for @routeMissingDefault.
  ///
  /// In en, this message translates to:
  /// **'The requested page was not found.'**
  String get routeMissingDefault;

  /// No description provided for @routeMissingWorkspaceId.
  ///
  /// In en, this message translates to:
  /// **'Invalid workspace ID.'**
  String get routeMissingWorkspaceId;

  /// No description provided for @routeErrorWorkspaceSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not open workspace settings.'**
  String get routeErrorWorkspaceSettings;

  /// No description provided for @routeErrorWorkspaceScheme.
  ///
  /// In en, this message translates to:
  /// **'Could not open organization structure.'**
  String get routeErrorWorkspaceScheme;

  /// No description provided for @routeErrorWorkspaceUsers.
  ///
  /// In en, this message translates to:
  /// **'Could not load workspace members.'**
  String get routeErrorWorkspaceUsers;

  /// No description provided for @routeErrorTaskDetail.
  ///
  /// In en, this message translates to:
  /// **'Could not load task details.'**
  String get routeErrorTaskDetail;

  /// No description provided for @routeMissingTask.
  ///
  /// In en, this message translates to:
  /// **'This task no longer exists.'**
  String get routeMissingTask;

  /// No description provided for @routeErrorWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Could not load workspace.'**
  String get routeErrorWorkspace;

  /// No description provided for @routeMissingWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Sorry, this workspace no longer exists.'**
  String get routeMissingWorkspace;

  /// No description provided for @tabTitleMyTasks.
  ///
  /// In en, this message translates to:
  /// **'My Tasks · TeamTasks'**
  String get tabTitleMyTasks;

  /// No description provided for @tabTitleAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned Tasks · TeamTasks'**
  String get tabTitleAssigned;

  /// No description provided for @tabTitleHistory.
  ///
  /// In en, this message translates to:
  /// **'Task History · TeamTasks'**
  String get tabTitleHistory;

  /// No description provided for @tabTitleWorkspaceSettings.
  ///
  /// In en, this message translates to:
  /// **'Workspace Settings · TeamTasks'**
  String get tabTitleWorkspaceSettings;

  /// No description provided for @tabTitleSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings · TeamTasks'**
  String get tabTitleSettings;

  /// No description provided for @tabTitleEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile · TeamTasks'**
  String get tabTitleEditProfile;

  /// No description provided for @tabTitleAddWorkspace.
  ///
  /// In en, this message translates to:
  /// **'New Workspace · TeamTasks'**
  String get tabTitleAddWorkspace;

  /// No description provided for @tabTitleNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications · TeamTasks'**
  String get tabTitleNotifications;

  /// No description provided for @tabTitleAddTask.
  ///
  /// In en, this message translates to:
  /// **'New Task · TeamTasks'**
  String get tabTitleAddTask;

  /// No description provided for @tabTitleAuth.
  ///
  /// In en, this message translates to:
  /// **'Sign In · TeamTasks'**
  String get tabTitleAuth;

  /// No description provided for @tabTitleForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password · TeamTasks'**
  String get tabTitleForgotPassword;

  /// No description provided for @tabTitleVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify Email · TeamTasks'**
  String get tabTitleVerify;

  /// No description provided for @tabTitleEditTask.
  ///
  /// In en, this message translates to:
  /// **'Edit Task · TeamTasks'**
  String get tabTitleEditTask;

  /// No description provided for @tabTitleTaskDetail.
  ///
  /// In en, this message translates to:
  /// **'Task Details · TeamTasks'**
  String get tabTitleTaskDetail;

  /// No description provided for @tabTitleMembers.
  ///
  /// In en, this message translates to:
  /// **'Members · TeamTasks'**
  String get tabTitleMembers;

  /// No description provided for @tabTitleScheme.
  ///
  /// In en, this message translates to:
  /// **'Organization Structure · TeamTasks'**
  String get tabTitleScheme;

  /// No description provided for @tabTitleEditWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Edit Workspace · TeamTasks'**
  String get tabTitleEditWorkspace;

  /// No description provided for @tabTitleInvitation.
  ///
  /// In en, this message translates to:
  /// **'Invitation Details · TeamTasks'**
  String get tabTitleInvitation;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}m ago'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}h ago'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count}d ago'**
  String timeDaysAgo(int count);

  /// No description provided for @avatarDefaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Avatar'**
  String get avatarDefaultLabel;

  /// No description provided for @avatarFallbackInitial.
  ///
  /// In en, this message translates to:
  /// **'?'**
  String get avatarFallbackInitial;

  /// No description provided for @notifTaskAssignedTitle.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get notifTaskAssignedTitle;

  /// No description provided for @notifTaskAssignedBody.
  ///
  /// In en, this message translates to:
  /// **'{title}'**
  String notifTaskAssignedBody(String title);

  /// No description provided for @notifTaskSubmittedTitle.
  ///
  /// In en, this message translates to:
  /// **'Ready for review'**
  String get notifTaskSubmittedTitle;

  /// No description provided for @notifTaskSubmittedBody.
  ///
  /// In en, this message translates to:
  /// **'{title}'**
  String notifTaskSubmittedBody(String title);

  /// No description provided for @notifTaskApprovedTitle.
  ///
  /// In en, this message translates to:
  /// **'Task approved'**
  String get notifTaskApprovedTitle;

  /// No description provided for @notifTaskApprovedBody.
  ///
  /// In en, this message translates to:
  /// **'{title}'**
  String notifTaskApprovedBody(String title);

  /// No description provided for @notifTaskRejectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Task rejected'**
  String get notifTaskRejectedTitle;

  /// No description provided for @notifTaskRejectedBody.
  ///
  /// In en, this message translates to:
  /// **'{title}'**
  String notifTaskRejectedBody(String title);

  /// No description provided for @notifTaskRejectedBodyWithReason.
  ///
  /// In en, this message translates to:
  /// **'{title}. Reason: {reason}'**
  String notifTaskRejectedBodyWithReason(String title, String reason);

  /// No description provided for @dsLayoutTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get dsLayoutTryAgain;

  /// No description provided for @dsLayoutLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get dsLayoutLoading;

  /// No description provided for @dsLayoutMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get dsLayoutMore;

  /// No description provided for @dsLayoutDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dsLayoutDismiss;

  /// No description provided for @dsLayoutTypeToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type {text} to confirm'**
  String dsLayoutTypeToConfirm(String text);

  /// Read by screen readers after a navigation destination that shows a counter.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 new} other{{count} new}}'**
  String dsLayoutNewItems(int count);

  /// No description provided for @dsDataDueToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dsDataDueToday;

  /// No description provided for @dsDataDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dsDataDueTomorrow;

  /// No description provided for @dsDataOverdueToday.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get dsDataOverdueToday;

  /// No description provided for @dsDataOverdueDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, other{{days} d overdue}}'**
  String dsDataOverdueDays(int days);

  /// No description provided for @dsDataOverdueDaysSpoken.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{1 day overdue} other{{days} days overdue}}'**
  String dsDataOverdueDaysSpoken(int days);

  /// No description provided for @dsDataDueSpoken.
  ///
  /// In en, this message translates to:
  /// **'Due {when}'**
  String dsDataDueSpoken(String when);

  /// No description provided for @dsDataChainStep.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}: {label}'**
  String dsDataChainStep(int step, int total, String label);

  /// No description provided for @dsDataChainStepWaiting.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}: {label}, waiting for {person}'**
  String dsDataChainStepWaiting(
    int step,
    int total,
    String label,
    String person,
  );

  /// No description provided for @dsDataChainStepDone.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}: {label}, {person}'**
  String dsDataChainStepDone(int step, int total, String label, String person);

  /// No description provided for @dsDataPeopleCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No people} =1{1 person} other{{count} people}}'**
  String dsDataPeopleCount(int count);

  /// No description provided for @dsDataUnreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} unread}}'**
  String dsDataUnreadCount(int count);

  /// No description provided for @dsInputSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get dsInputSearch;

  /// No description provided for @dsInputNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results'**
  String get dsInputNoResults;

  /// No description provided for @dsInputNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get dsInputNone;

  /// No description provided for @dsInputToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dsInputToday;

  /// No description provided for @dsInputTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dsInputTomorrow;

  /// No description provided for @dsInputNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get dsInputNextWeek;

  /// No description provided for @dsInputNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get dsInputNoDate;

  /// No description provided for @dsInputPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date…'**
  String get dsInputPickDate;

  /// No description provided for @acctNeedsConnectionMessage.
  ///
  /// In en, this message translates to:
  /// **'This needs an internet connection. Connect and try again.'**
  String get acctNeedsConnectionMessage;

  /// No description provided for @acctWrongPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Wrong password'**
  String get acctWrongPasswordTitle;

  /// No description provided for @acctWrongPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Your current password is not correct.'**
  String get acctWrongPasswordMessage;

  /// No description provided for @acctPasswordRequiredMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password.'**
  String get acctPasswordRequiredMessage;

  /// No description provided for @acctSamePasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Choose a password that differs from your current one.'**
  String get acctSamePasswordMessage;

  /// No description provided for @acctSignInAgainTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get acctSignInAgainTitle;

  /// No description provided for @acctSignInAgainMessage.
  ///
  /// In en, this message translates to:
  /// **'For your security, sign out, sign in again, then retry.'**
  String get acctSignInAgainMessage;

  /// No description provided for @acctPasswordChangedToast.
  ///
  /// In en, this message translates to:
  /// **'Password changed'**
  String get acctPasswordChangedToast;

  /// No description provided for @acctDeletedToast.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get acctDeletedToast;

  /// No description provided for @acctDeleteErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not delete account'**
  String get acctDeleteErrorTitle;

  /// No description provided for @acctPasswordErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not change password'**
  String get acctPasswordErrorTitle;

  /// No description provided for @acctDeleteBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'You are an admin in: {workspaces}. Ask another admin to remove you, or delete these workspaces first.'**
  String acctDeleteBlockedMessage(String workspaces);

  /// No description provided for @acctLeftWorkspaceToast.
  ///
  /// In en, this message translates to:
  /// **'You left the workspace'**
  String get acctLeftWorkspaceToast;

  /// No description provided for @acctLeaveErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not leave the workspace'**
  String get acctLeaveErrorTitle;

  /// No description provided for @acctLeaveLastAdminMessage.
  ///
  /// In en, this message translates to:
  /// **'You are the only admin. Make someone else an admin and ask them to remove you, or delete the workspace.'**
  String get acctLeaveLastAdminMessage;

  /// No description provided for @acctLeaveAdminMessage.
  ///
  /// In en, this message translates to:
  /// **'Admins cannot leave on their own. Ask another admin to remove you, or delete the workspace.'**
  String get acctLeaveAdminMessage;

  /// No description provided for @acctInviteRevokedToast.
  ///
  /// In en, this message translates to:
  /// **'Invitation withdrawn'**
  String get acctInviteRevokedToast;

  /// No description provided for @acctInviteRevokeErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not withdraw the invitation'**
  String get acctInviteRevokeErrorTitle;

  /// No description provided for @acctOwnRoleMessage.
  ///
  /// In en, this message translates to:
  /// **'You cannot change your own role.'**
  String get acctOwnRoleMessage;

  /// No description provided for @acctRoleExceedsYoursMessage.
  ///
  /// In en, this message translates to:
  /// **'This role has permissions you do not have.'**
  String get acctRoleExceedsYoursMessage;

  /// No description provided for @acctMemberProtectedMessage.
  ///
  /// In en, this message translates to:
  /// **'This member is an admin with permissions you do not have.'**
  String get acctMemberProtectedMessage;

  /// No description provided for @acctRolesNeedAddMessage.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to add roles.'**
  String get acctRolesNeedAddMessage;

  /// No description provided for @acctRolesNeedEditMessage.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to edit roles.'**
  String get acctRolesNeedEditMessage;

  /// No description provided for @acctRolesNeedDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to delete roles.'**
  String get acctRolesNeedDeleteMessage;

  /// No description provided for @acctRolesGrantMessage.
  ///
  /// In en, this message translates to:
  /// **'You can only grant permissions you have yourself.'**
  String get acctRolesGrantMessage;

  /// No description provided for @acctRolesOwnRoleMessage.
  ///
  /// In en, this message translates to:
  /// **'You cannot change or delete your own role.'**
  String get acctRolesOwnRoleMessage;

  /// No description provided for @acctRolesWeakensAdminMessage.
  ///
  /// In en, this message translates to:
  /// **'You cannot limit an admin role that has permissions you do not have.'**
  String get acctRolesWeakensAdminMessage;

  /// No description provided for @acctRolesTooManyMessage.
  ///
  /// In en, this message translates to:
  /// **'Only a full admin can change permissions when there are more than 12 roles.'**
  String get acctRolesTooManyMessage;

  /// No description provided for @acctRolesTooManyChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'Change the permissions of at most 4 roles at a time, then save.'**
  String get acctRolesTooManyChangesMessage;

  /// No description provided for @acctUnsyncedDiscardedMessage.
  ///
  /// In en, this message translates to:
  /// **'Some changes made offline were not saved before you signed out.'**
  String get acctUnsyncedDiscardedMessage;

  /// No description provided for @acctStartupFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t start TeamTasks'**
  String get acctStartupFailedTitle;

  /// No description provided for @acctStartupFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong while starting. Check your connection and try again.'**
  String get acctStartupFailedMessage;

  /// No description provided for @acctStartupRetryButton.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get acctStartupRetryButton;

  /// No description provided for @shellToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get shellToday;

  /// No description provided for @shellTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get shellTasks;

  /// No description provided for @shellInbox.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get shellInbox;

  /// No description provided for @shellWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Workspace'**
  String get shellWorkspace;

  /// No description provided for @shellRoles.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get shellRoles;

  /// No description provided for @shellGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get shellGetStarted;

  /// No description provided for @shellChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get shellChangePassword;

  /// No description provided for @shellDeleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get shellDeleteAccount;

  /// No description provided for @shellWorkspacesError.
  ///
  /// In en, this message translates to:
  /// **'Your workspaces did not load. Check your connection and try again.'**
  String get shellWorkspacesError;

  /// No description provided for @shellLateWriteError.
  ///
  /// In en, this message translates to:
  /// **'A recent change was not saved. Check it and try again.'**
  String get shellLateWriteError;

  /// No description provided for @shellAccountSemantics.
  ///
  /// In en, this message translates to:
  /// **'{name}, account and settings'**
  String shellAccountSemantics(String name);

  /// No description provided for @shellNotFoundAction.
  ///
  /// In en, this message translates to:
  /// **'Go to the start page'**
  String get shellNotFoundAction;

  /// No description provided for @shellTaskPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority: {priority}'**
  String shellTaskPriority(String priority);

  /// No description provided for @shellTaskChecklist.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} steps done'**
  String shellTaskChecklist(int done, int total);

  /// No description provided for @shellTaskAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {name}'**
  String shellTaskAssignee(String name);

  /// No description provided for @shellSemanticSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get shellSemanticSeparator;

  /// Today's date under the title: Tuesday, 22 December
  ///
  /// In en, this message translates to:
  /// **'{weekday}, {day}'**
  String tdyDate(String weekday, String day);

  /// No description provided for @tdyOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get tdyOverdue;

  /// No description provided for @tdyDueToday.
  ///
  /// In en, this message translates to:
  /// **'Due today'**
  String get tdyDueToday;

  /// No description provided for @tdyToReview.
  ///
  /// In en, this message translates to:
  /// **'To review'**
  String get tdyToReview;

  /// No description provided for @tdyNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs your review'**
  String get tdyNeedsReview;

  /// No description provided for @tdyReturned.
  ///
  /// In en, this message translates to:
  /// **'Returned to you'**
  String get tdyReturned;

  /// No description provided for @tdyUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get tdyUpcoming;

  /// No description provided for @tdyOverdueCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None overdue} other{{count} overdue}}'**
  String tdyOverdueCount(int count);

  /// No description provided for @tdyDueTodayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None due today} other{{count} due today}}'**
  String tdyDueTodayCount(int count);

  /// No description provided for @tdyToReviewCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None to review} other{{count} to review}}'**
  String tdyToReviewCount(int count);

  /// No description provided for @tdySubmittedBy.
  ///
  /// In en, this message translates to:
  /// **'Submitted by {name}'**
  String tdySubmittedBy(String name);

  /// No description provided for @tdyAllClear.
  ///
  /// In en, this message translates to:
  /// **'All clear'**
  String get tdyAllClear;

  /// No description provided for @tdyAllClearMessage.
  ///
  /// In en, this message translates to:
  /// **'Tasks that need you show up here.'**
  String get tdyAllClearMessage;

  /// No description provided for @tslOpenCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No open tasks} =1{1 open task} other{{count} open tasks}}'**
  String tslOpenCount(int count);

  /// No description provided for @tslTabMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get tslTabMine;

  /// No description provided for @tslTabAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned by me'**
  String get tslTabAssigned;

  /// No description provided for @tslTabDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tslTabDone;

  /// No description provided for @tslThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get tslThisWeek;

  /// No description provided for @tslLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get tslLater;

  /// No description provided for @tslNoDate.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get tslNoDate;

  /// No description provided for @tslSortTitle.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get tslSortTitle;

  /// No description provided for @tslSortButton.
  ///
  /// In en, this message translates to:
  /// **'Sort: {order}'**
  String tslSortButton(String order);

  /// No description provided for @tslSortDue.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get tslSortDue;

  /// No description provided for @tslSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get tslSortNewest;

  /// No description provided for @tslSortByTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get tslSortByTitle;

  /// No description provided for @tslStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get tslStatus;

  /// No description provided for @tslPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get tslPriority;

  /// No description provided for @tslDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get tslDue;

  /// No description provided for @tslAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get tslAssignee;

  /// No description provided for @tslAnyone.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get tslAnyone;

  /// No description provided for @tslApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get tslApply;

  /// No description provided for @tslReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get tslReset;

  /// No description provided for @tslFilterTitle.
  ///
  /// In en, this message translates to:
  /// **'Filter tasks'**
  String get tslFilterTitle;

  /// No description provided for @tslRemoveFilter.
  ///
  /// In en, this message translates to:
  /// **'Remove filter: {name}'**
  String tslRemoveFilter(String name);

  /// No description provided for @tslSearchChip.
  ///
  /// In en, this message translates to:
  /// **'“{text}”'**
  String tslSearchChip(String text);

  /// No description provided for @tslResults.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No matching tasks} =1{1 matching task} other{{count} matching tasks}}'**
  String tslResults(int count);

  /// No description provided for @tslCloseSearch.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get tslCloseSearch;

  /// No description provided for @tslEmptyMine.
  ///
  /// In en, this message translates to:
  /// **'Nothing assigned to you'**
  String get tslEmptyMine;

  /// No description provided for @tslEmptyAssigned.
  ///
  /// In en, this message translates to:
  /// **'You have not assigned any tasks'**
  String get tslEmptyAssigned;

  /// No description provided for @tslEmptyDone.
  ///
  /// In en, this message translates to:
  /// **'Nothing finished yet'**
  String get tslEmptyDone;

  /// No description provided for @tslNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No tasks match'**
  String get tslNoMatch;

  /// No description provided for @tslClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get tslClearFilters;

  /// No description provided for @tslOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tslOpen;

  /// No description provided for @tslSubmitReview.
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get tslSubmitReview;

  /// No description provided for @tslSwipeSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get tslSwipeSubmit;

  /// No description provided for @tslSwipeComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get tslSwipeComplete;

  /// No description provided for @tslActionsFor.
  ///
  /// In en, this message translates to:
  /// **'Actions for {title}'**
  String tslActionsFor(String title);

  /// No description provided for @tslNoReviewer.
  ///
  /// In en, this message translates to:
  /// **'Not submitted: nobody holds the role that reviews your work. Ask an admin to fill it.'**
  String get tslNoReviewer;

  /// No description provided for @tslDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this task?'**
  String get tslDeleteTitle;

  /// No description provided for @tslDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'“{title}” will be deleted for everyone. This cannot be undone.'**
  String tslDeleteMessage(String title);

  /// No description provided for @tslSelectTask.
  ///
  /// In en, this message translates to:
  /// **'Select a task'**
  String get tslSelectTask;

  /// No description provided for @tslSelectTaskHint.
  ///
  /// In en, this message translates to:
  /// **'It opens here, beside the list.'**
  String get tslSelectTaskHint;

  /// No description provided for @tslLoadingMore.
  ///
  /// In en, this message translates to:
  /// **'Loading older tasks'**
  String get tslLoadingMore;

  /// No description provided for @tslLoadMoreError.
  ///
  /// In en, this message translates to:
  /// **'Older tasks did not load'**
  String get tslLoadMoreError;

  /// No description provided for @tdtTaskOptions.
  ///
  /// In en, this message translates to:
  /// **'Task options'**
  String get tdtTaskOptions;

  /// No description provided for @tdtFormerMember.
  ///
  /// In en, this message translates to:
  /// **'Former member'**
  String get tdtFormerMember;

  /// No description provided for @tdtUnassigned.
  ///
  /// In en, this message translates to:
  /// **'No one'**
  String get tdtUnassigned;

  /// No description provided for @tdtUnknownPerson.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get tdtUnknownPerson;

  /// No description provided for @tdtNoReview.
  ///
  /// In en, this message translates to:
  /// **'No review needed'**
  String get tdtNoReview;

  /// No description provided for @tdtRoleVacant.
  ///
  /// In en, this message translates to:
  /// **'{role} (no one yet)'**
  String tdtRoleVacant(String role);

  /// No description provided for @tdtChainAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get tdtChainAssigned;

  /// No description provided for @tdtChainSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get tdtChainSubmitted;

  /// No description provided for @tdtChainReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get tdtChainReview;

  /// No description provided for @tdtChainReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get tdtChainReviewed;

  /// No description provided for @tdtChainRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get tdtChainRejected;

  /// No description provided for @tdtChainDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tdtChainDone;

  /// No description provided for @tdtChainRejectedSemantics.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}: rejected, back with {name}'**
  String tdtChainRejectedSemantics(int step, int total, String name);

  /// No description provided for @tdtAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get tdtAssignee;

  /// No description provided for @tdtReviewer.
  ///
  /// In en, this message translates to:
  /// **'Reviewer'**
  String get tdtReviewer;

  /// No description provided for @tdtDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get tdtDue;

  /// No description provided for @tdtCreatedBy.
  ///
  /// In en, this message translates to:
  /// **'Created by'**
  String get tdtCreatedBy;

  /// No description provided for @tdtCreatedOn.
  ///
  /// In en, this message translates to:
  /// **'Created on'**
  String get tdtCreatedOn;

  /// No description provided for @tdtDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get tdtDescription;

  /// No description provided for @tdtAddDescription.
  ///
  /// In en, this message translates to:
  /// **'Add a description'**
  String get tdtAddDescription;

  /// No description provided for @tdtRejectedByBecause.
  ///
  /// In en, this message translates to:
  /// **'{name} rejected this: {reason}'**
  String tdtRejectedByBecause(String name, String reason);

  /// No description provided for @tdtRejectedBecause.
  ///
  /// In en, this message translates to:
  /// **'Rejected: {reason}'**
  String tdtRejectedBecause(String reason);

  /// No description provided for @tdtRejectedBy.
  ///
  /// In en, this message translates to:
  /// **'{name} rejected this without giving a reason.'**
  String tdtRejectedBy(String name);

  /// No description provided for @tdtRejectedNoReason.
  ///
  /// In en, this message translates to:
  /// **'This was rejected without a reason.'**
  String get tdtRejectedNoReason;

  /// No description provided for @tdtChecklist.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get tdtChecklist;

  /// No description provided for @tdtChecklistCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String tdtChecklistCount(int done, int total);

  /// No description provided for @tdtAddStep.
  ///
  /// In en, this message translates to:
  /// **'Add a step'**
  String get tdtAddStep;

  /// No description provided for @tdtStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get tdtStepLabel;

  /// No description provided for @tdtSaveStep.
  ///
  /// In en, this message translates to:
  /// **'Save step'**
  String get tdtSaveStep;

  /// No description provided for @tdtStepOptions.
  ///
  /// In en, this message translates to:
  /// **'Options for {title}'**
  String tdtStepOptions(String title);

  /// No description provided for @tdtEditStep.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get tdtEditStep;

  /// No description provided for @tdtMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get tdtMoveUp;

  /// No description provided for @tdtMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get tdtMoveDown;

  /// No description provided for @tdtStepEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write what the step is.'**
  String get tdtStepEmpty;

  /// No description provided for @tdtStepTooLong.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 character} other{{count} characters}} too long. A step holds up to {max}.'**
  String tdtStepTooLong(int count, int max);

  /// No description provided for @tdtStepsFull.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, other{A checklist holds up to {max} steps. Delete one to add another.}}'**
  String tdtStepsFull(int max);

  /// No description provided for @tdtActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get tdtActivity;

  /// No description provided for @tdtActivityEmpty.
  ///
  /// In en, this message translates to:
  /// **'No comments yet.'**
  String get tdtActivityEmpty;

  /// No description provided for @tdtActivityError.
  ///
  /// In en, this message translates to:
  /// **'The activity did not load.'**
  String get tdtActivityError;

  /// No description provided for @tdtEventCreated.
  ///
  /// In en, this message translates to:
  /// **'{name} created this task'**
  String tdtEventCreated(String name);

  /// No description provided for @tdtEventSubmitted.
  ///
  /// In en, this message translates to:
  /// **'{name} submitted it for review'**
  String tdtEventSubmitted(String name);

  /// No description provided for @tdtEventApproved.
  ///
  /// In en, this message translates to:
  /// **'{name} approved it'**
  String tdtEventApproved(String name);

  /// No description provided for @tdtEventCompleted.
  ///
  /// In en, this message translates to:
  /// **'{name} marked it as done'**
  String tdtEventCompleted(String name);

  /// No description provided for @tdtEventRejected.
  ///
  /// In en, this message translates to:
  /// **'{name} rejected it'**
  String tdtEventRejected(String name);

  /// No description provided for @tdtEventReassigned.
  ///
  /// In en, this message translates to:
  /// **'{name} reassigned it'**
  String tdtEventReassigned(String name);

  /// No description provided for @tdtEventEdited.
  ///
  /// In en, this message translates to:
  /// **'{name} edited it'**
  String tdtEventEdited(String name);

  /// No description provided for @tdtCommentLabel.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get tdtCommentLabel;

  /// No description provided for @tdtCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment'**
  String get tdtCommentHint;

  /// No description provided for @tdtSendComment.
  ///
  /// In en, this message translates to:
  /// **'Send comment'**
  String get tdtSendComment;

  /// No description provided for @tdtCommentOptions.
  ///
  /// In en, this message translates to:
  /// **'Comment options'**
  String get tdtCommentOptions;

  /// No description provided for @tdtDeleteComment.
  ///
  /// In en, this message translates to:
  /// **'Delete comment'**
  String get tdtDeleteComment;

  /// No description provided for @tdtCommentEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write something first.'**
  String get tdtCommentEmpty;

  /// No description provided for @tdtCommentTooLong.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 character} other{{count} characters}} too long. A comment holds up to {max}.'**
  String tdtCommentTooLong(int count, int max);

  /// No description provided for @tdtSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit for review'**
  String get tdtSubmit;

  /// No description provided for @tdtMarkDone.
  ///
  /// In en, this message translates to:
  /// **'Mark as done'**
  String get tdtMarkDone;

  /// No description provided for @tdtPickReviewer.
  ///
  /// In en, this message translates to:
  /// **'Who should review this?'**
  String get tdtPickReviewer;

  /// No description provided for @tdtNoReviewerTitle.
  ///
  /// In en, this message translates to:
  /// **'No one can review this yet'**
  String get tdtNoReviewerTitle;

  /// No description provided for @tdtNoReviewerMessage.
  ///
  /// In en, this message translates to:
  /// **'No one holds the reviewing role. Ask an admin to assign it.'**
  String get tdtNoReviewerMessage;

  /// No description provided for @tdtRejectTitle.
  ///
  /// In en, this message translates to:
  /// **'Reject this task'**
  String get tdtRejectTitle;

  /// No description provided for @tdtRejectReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'What needs to change?'**
  String get tdtRejectReasonLabel;

  /// No description provided for @tdtRejectFailed.
  ///
  /// In en, this message translates to:
  /// **'The task was not rejected. Check your connection and try again.'**
  String get tdtRejectFailed;

  /// No description provided for @tdtUndoExpired.
  ///
  /// In en, this message translates to:
  /// **'It is too late to undo this approval.'**
  String get tdtUndoExpired;

  /// No description provided for @tdtDeletedTitle.
  ///
  /// In en, this message translates to:
  /// **'This task was deleted'**
  String get tdtDeletedTitle;

  /// No description provided for @tdtDeletedMessage.
  ///
  /// In en, this message translates to:
  /// **'It is no longer in the workspace.'**
  String get tdtDeletedMessage;

  /// No description provided for @tdtDeletedUnseenMessage.
  ///
  /// In en, this message translates to:
  /// **'If you expected to see it, ask an admin whether you still have access.'**
  String get tdtDeletedUnseenMessage;

  /// No description provided for @tdtBackToTasks.
  ///
  /// In en, this message translates to:
  /// **'Back to tasks'**
  String get tdtBackToTasks;

  /// No description provided for @tdtNoAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'You no longer have access'**
  String get tdtNoAccessTitle;

  /// No description provided for @tdtNoAccessMessage.
  ///
  /// In en, this message translates to:
  /// **'You are not a member of this task\'s workspace.'**
  String get tdtNoAccessMessage;

  /// No description provided for @tdtLoadError.
  ///
  /// In en, this message translates to:
  /// **'The task did not load. Check your connection and try again.'**
  String get tdtLoadError;

  /// No description provided for @stgAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get stgAccount;

  /// No description provided for @stgProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get stgProfile;

  /// No description provided for @stgAppIcon.
  ///
  /// In en, this message translates to:
  /// **'App icon'**
  String get stgAppIcon;

  /// No description provided for @stgAppIconNote.
  ///
  /// In en, this message translates to:
  /// **'The icon on your home screen.'**
  String get stgAppIconNote;

  /// No description provided for @stgAppIconConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the app icon?'**
  String get stgAppIconConfirmTitle;

  /// No description provided for @stgAppIconConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'TeamTasks closes to change its icon. Open it again from your home screen.'**
  String get stgAppIconConfirmMessage;

  /// No description provided for @stgAppIconConfirm.
  ///
  /// In en, this message translates to:
  /// **'Change icon'**
  String get stgAppIconConfirm;

  /// No description provided for @stgAppIconFailed.
  ///
  /// In en, this message translates to:
  /// **'The icon could not be changed. Try again.'**
  String get stgAppIconFailed;

  /// No description provided for @stgOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get stgOffline;

  /// No description provided for @stgOfflineNote.
  ///
  /// In en, this message translates to:
  /// **'What you have opened stays on this device, so you can read and change it offline. Changes are sent when you reconnect.'**
  String get stgOfflineNote;

  /// No description provided for @stgAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get stgAbout;

  /// No description provided for @stgVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get stgVersion;

  /// No description provided for @stgLicences.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get stgLicences;

  /// No description provided for @stgGallery.
  ///
  /// In en, this message translates to:
  /// **'Design gallery'**
  String get stgGallery;

  /// No description provided for @stgUnsyncedTitle.
  ///
  /// In en, this message translates to:
  /// **'Some changes are not synced'**
  String get stgUnsyncedTitle;

  /// No description provided for @stgUnsyncedMessage.
  ///
  /// In en, this message translates to:
  /// **'They have not reached the server. If you sign out now, they are lost. Reconnect first to keep them.'**
  String get stgUnsyncedMessage;

  /// No description provided for @stgSignOutAnyway.
  ///
  /// In en, this message translates to:
  /// **'Sign out anyway'**
  String get stgSignOutAnyway;

  /// No description provided for @stgNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get stgNameLabel;

  /// No description provided for @stgTooLong.
  ///
  /// In en, this message translates to:
  /// **'Use {max} characters or fewer.'**
  String stgTooLong(int max);

  /// No description provided for @stgPictureLabel.
  ///
  /// In en, this message translates to:
  /// **'Picture link'**
  String get stgPictureLabel;

  /// No description provided for @stgPictureHelper.
  ///
  /// In en, this message translates to:
  /// **'The web address of an image. Without a picture, your initials are shown.'**
  String get stgPictureHelper;

  /// No description provided for @stgDobPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get stgDobPlaceholder;

  /// No description provided for @stgEmailNote.
  ///
  /// In en, this message translates to:
  /// **'Your email cannot be changed here.'**
  String get stgEmailNote;

  /// No description provided for @stgSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get stgSave;

  /// No description provided for @stgProfileLoadError.
  ///
  /// In en, this message translates to:
  /// **'Your profile did not load. Check your connection and try again.'**
  String get stgProfileLoadError;

  /// No description provided for @stgCurrentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get stgCurrentPassword;

  /// No description provided for @stgNewPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get stgNewPassword;

  /// No description provided for @stgPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters. Mixing letters and numbers makes it stronger.'**
  String get stgPasswordRule;

  /// No description provided for @stgNoPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'This account has no password'**
  String get stgNoPasswordTitle;

  /// No description provided for @stgNoPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'You sign in another way, so there is nothing to change here.'**
  String get stgNoPasswordMessage;

  /// No description provided for @stgNoPasswordDelete.
  ///
  /// In en, this message translates to:
  /// **'Deleting an account is confirmed with its password. This account signs in another way, so it cannot be deleted here.'**
  String get stgNoPasswordDelete;

  /// No description provided for @stgDeleteIntro.
  ///
  /// In en, this message translates to:
  /// **'This is permanent. Nobody can bring the account back.'**
  String get stgDeleteIntro;

  /// No description provided for @stgDeleteGoneTitle.
  ///
  /// In en, this message translates to:
  /// **'What is deleted'**
  String get stgDeleteGoneTitle;

  /// No description provided for @stgDeleteGoneProfile.
  ///
  /// In en, this message translates to:
  /// **'Your name, picture, birth date and sign-in'**
  String get stgDeleteGoneProfile;

  /// No description provided for @stgDeleteGoneMemberships.
  ///
  /// In en, this message translates to:
  /// **'Your place in every workspace'**
  String get stgDeleteGoneMemberships;

  /// No description provided for @stgDeleteGoneInbox.
  ///
  /// In en, this message translates to:
  /// **'Your notifications and the invitations sent to you'**
  String get stgDeleteGoneInbox;

  /// No description provided for @stgDeleteStaysTitle.
  ///
  /// In en, this message translates to:
  /// **'What stays'**
  String get stgDeleteStaysTitle;

  /// No description provided for @stgDeleteStaysTasks.
  ///
  /// In en, this message translates to:
  /// **'Your tasks stay in their workspaces, under “Former member”'**
  String get stgDeleteStaysTasks;

  /// No description provided for @stgDeleteStaysComments.
  ///
  /// In en, this message translates to:
  /// **'Your comments stay, with the name you wrote them under'**
  String get stgDeleteStaysComments;

  /// No description provided for @stgBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Hand these over first'**
  String get stgBlockedTitle;

  /// No description provided for @stgBlockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Your account can be deleted once you are no longer an admin here. Make someone else an admin and ask them to remove you, or delete the workspace.'**
  String get stgBlockedMessage;

  /// No description provided for @stgBlockedOnlyAdmin.
  ///
  /// In en, this message translates to:
  /// **'You are the only admin'**
  String get stgBlockedOnlyAdmin;

  /// No description provided for @stgBlockedAdmin.
  ///
  /// In en, this message translates to:
  /// **'You are an admin'**
  String get stgBlockedAdmin;

  /// No description provided for @stgCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get stgCheckAgain;

  /// No description provided for @stgDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm it is you'**
  String get stgDeleteConfirmTitle;

  /// No description provided for @stgDeleteWord.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get stgDeleteWord;

  /// No description provided for @tfmNewTask.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get tfmNewTask;

  /// No description provided for @tfmTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get tfmTitleLabel;

  /// No description provided for @tfmTitleHint.
  ///
  /// In en, this message translates to:
  /// **'What needs doing?'**
  String get tfmTitleHint;

  /// No description provided for @tfmTitleEmpty.
  ///
  /// In en, this message translates to:
  /// **'Give the task a title'**
  String get tfmTitleEmpty;

  /// No description provided for @tfmTitleTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the title to {max} characters'**
  String tfmTitleTooLong(int max);

  /// No description provided for @tfmDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get tfmDescriptionLabel;

  /// No description provided for @tfmDescriptionTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the description to {max} characters'**
  String tfmDescriptionTooLong(int max);

  /// No description provided for @tfmAssigneeLabel.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get tfmAssigneeLabel;

  /// No description provided for @tfmAssigneeMissing.
  ///
  /// In en, this message translates to:
  /// **'Choose who does this task'**
  String get tfmAssigneeMissing;

  /// No description provided for @tfmAssigneeReviewHelper.
  ///
  /// In en, this message translates to:
  /// **'This task is in review, so this is the reviewer.'**
  String get tfmAssigneeReviewHelper;

  /// No description provided for @tfmMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get tfmMe;

  /// No description provided for @tfmDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get tfmDueLabel;

  /// No description provided for @tfmPriorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get tfmPriorityLabel;

  /// No description provided for @tfmFieldValue.
  ///
  /// In en, this message translates to:
  /// **'{field}: {value}'**
  String tfmFieldValue(String field, String value);

  /// No description provided for @tfmCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get tfmCreate;

  /// No description provided for @tfmMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get tfmMoreOptions;

  /// No description provided for @tfmOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tfmOpen;

  /// No description provided for @tfmSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get tfmSave;

  /// No description provided for @tfmSavedOffline.
  ///
  /// In en, this message translates to:
  /// **'Saved. It will sync when you are back online'**
  String get tfmSavedOffline;

  /// No description provided for @tfmChecklistLabel.
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get tfmChecklistLabel;

  /// No description provided for @tfmStepAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a step'**
  String get tfmStepAdd;

  /// No description provided for @tfmStepAddAction.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get tfmStepAddAction;

  /// No description provided for @tfmStepLabel.
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String tfmStepLabel(int number);

  /// No description provided for @tfmStepDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tfmStepDone;

  /// No description provided for @tfmStepEmpty.
  ///
  /// In en, this message translates to:
  /// **'Describe this step or delete it'**
  String get tfmStepEmpty;

  /// No description provided for @tfmStepTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the step to {max} characters'**
  String tfmStepTooLong(int max);

  /// No description provided for @tfmStepCount.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max} steps'**
  String tfmStepCount(int count, int max);

  /// No description provided for @tfmStepLimit.
  ///
  /// In en, this message translates to:
  /// **'A checklist holds up to {max} steps. Delete one to add another.'**
  String tfmStepLimit(int max);

  /// No description provided for @tfmStepOptions.
  ///
  /// In en, this message translates to:
  /// **'Options for step {number}'**
  String tfmStepOptions(int number);

  /// No description provided for @tfmStepReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder step {number}'**
  String tfmStepReorder(int number);

  /// No description provided for @tfmStepMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get tfmStepMoveUp;

  /// No description provided for @tfmStepMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get tfmStepMoveDown;

  /// No description provided for @tfmStepDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete step'**
  String get tfmStepDelete;

  /// No description provided for @tfmGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get tfmGoBack;

  /// No description provided for @tfmGoneMessage.
  ///
  /// In en, this message translates to:
  /// **'It was deleted, or you no longer have access to it.'**
  String get tfmGoneMessage;

  /// No description provided for @tfmReadOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'You cannot edit this task'**
  String get tfmReadOnlyTitle;

  /// No description provided for @tfmReadOnlyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your role in this workspace does not allow it. A workspace admin can change that.'**
  String get tfmReadOnlyMessage;

  /// No description provided for @tfmCannotAddTitle.
  ///
  /// In en, this message translates to:
  /// **'You cannot add tasks here'**
  String get tfmCannotAddTitle;

  /// No description provided for @tfmNoWorkspaceTitle.
  ///
  /// In en, this message translates to:
  /// **'No workspace yet'**
  String get tfmNoWorkspaceTitle;

  /// No description provided for @tfmNoWorkspaceMessage.
  ///
  /// In en, this message translates to:
  /// **'Tasks live in a workspace. Create or join one first.'**
  String get tfmNoWorkspaceMessage;

  /// No description provided for @tfmLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load this form'**
  String get tfmLoadError;

  /// No description provided for @tfmUpdatedElsewhere.
  ///
  /// In en, this message translates to:
  /// **'This task was updated by someone else'**
  String get tfmUpdatedElsewhere;

  /// No description provided for @tfmDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'What you changed will not be saved.'**
  String get tfmDiscardMessage;

  /// No description provided for @tfmDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get tfmDiscard;

  /// No description provided for @tfmKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get tfmKeepEditing;

  /// No description provided for @inbUnreadCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All caught up} other{{count} unread}}'**
  String inbUnreadCount(int count);

  /// No description provided for @inbInvitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get inbInvitations;

  /// No description provided for @inbEarlier.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get inbEarlier;

  /// No description provided for @inbInvitedAs.
  ///
  /// In en, this message translates to:
  /// **'{name} invited you as {role}'**
  String inbInvitedAs(String name, String role);

  /// No description provided for @inbInvitedBy.
  ///
  /// In en, this message translates to:
  /// **'{name} invited you'**
  String inbInvitedBy(String name);

  /// No description provided for @inbJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get inbJoin;

  /// No description provided for @inbJoinSpoken.
  ///
  /// In en, this message translates to:
  /// **'Join {workspace}'**
  String inbJoinSpoken(String workspace);

  /// No description provided for @inbDeclineSpoken.
  ///
  /// In en, this message translates to:
  /// **'Decline the invitation to {workspace}'**
  String inbDeclineSpoken(String workspace);

  /// No description provided for @inbJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined {workspace}'**
  String inbJoined(String workspace);

  /// No description provided for @inbOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get inbOpen;

  /// No description provided for @inbInvalid.
  ///
  /// In en, this message translates to:
  /// **'This invitation is no longer valid'**
  String get inbInvalid;

  /// No description provided for @inbRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get inbRemove;

  /// No description provided for @inbRemoveSpoken.
  ///
  /// In en, this message translates to:
  /// **'Remove the invitation from {name}'**
  String inbRemoveSpoken(String name);

  /// No description provided for @inbRemoved.
  ///
  /// In en, this message translates to:
  /// **'Invitation removed'**
  String get inbRemoved;

  /// No description provided for @inbRemoveError.
  ///
  /// In en, this message translates to:
  /// **'The invitation was not removed'**
  String get inbRemoveError;

  /// No description provided for @inbWorkspaceError.
  ///
  /// In en, this message translates to:
  /// **'The workspace did not load'**
  String get inbWorkspaceError;

  /// No description provided for @inbUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get inbUnread;

  /// No description provided for @inbMarkRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get inbMarkRead;

  /// No description provided for @inbNow.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get inbNow;

  /// No description provided for @inbMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String inbMinutes(int count);

  /// No description provided for @inbHours.
  ///
  /// In en, this message translates to:
  /// **'{count} h'**
  String inbHours(int count);

  /// No description provided for @inbDays.
  ///
  /// In en, this message translates to:
  /// **'{count} d'**
  String inbDays(int count);

  /// No description provided for @inbError.
  ///
  /// In en, this message translates to:
  /// **'The inbox did not load. Check your connection and try again.'**
  String get inbError;

  /// No description provided for @inbInvitationsError.
  ///
  /// In en, this message translates to:
  /// **'Invitations did not load'**
  String get inbInvitationsError;

  /// No description provided for @inbNotificationsError.
  ///
  /// In en, this message translates to:
  /// **'Notifications did not load'**
  String get inbNotificationsError;

  /// No description provided for @inbEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing new'**
  String get inbEmpty;

  /// No description provided for @inbEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Invitations and updates on your tasks appear here.'**
  String get inbEmptyMessage;

  /// No description provided for @inbLatest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{Showing the latest {count}}}'**
  String inbLatest(int count);

  /// No description provided for @wspSwitchSemantics.
  ///
  /// In en, this message translates to:
  /// **'Workspace: {name}. Switch workspace'**
  String wspSwitchSemantics(String name);

  /// No description provided for @wspSwitchedTo.
  ///
  /// In en, this message translates to:
  /// **'Switched to {name}'**
  String wspSwitchedTo(String name);

  /// No description provided for @wspCreateRow.
  ///
  /// In en, this message translates to:
  /// **'Create a workspace'**
  String get wspCreateRow;

  /// No description provided for @wspMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get wspMembers;

  /// No description provided for @wspMyOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'My open tasks'**
  String get wspMyOpenTasks;

  /// No description provided for @wspDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get wspDone;

  /// No description provided for @wspMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String wspMembersCount(int count);

  /// No description provided for @wspOpenTasksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No open tasks for you} =1{1 open task for you} other{{count} open tasks for you}}'**
  String wspOpenTasksCount(int count);

  /// No description provided for @wspDoneCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No tasks done} =1{1 task done} other{{count} tasks done}}'**
  String wspDoneCount(int count);

  /// No description provided for @wspDoneCountMore.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{More than {count} tasks done}}'**
  String wspDoneCountMore(int count);

  /// No description provided for @wspNoRole.
  ///
  /// In en, this message translates to:
  /// **'No role'**
  String get wspNoRole;

  /// No description provided for @wspShowMore.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get wspShowMore;

  /// No description provided for @wspShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get wspShowLess;

  /// No description provided for @wspRolesPermissions.
  ///
  /// In en, this message translates to:
  /// **'Roles and permissions'**
  String get wspRolesPermissions;

  /// No description provided for @wspDetailsError.
  ///
  /// In en, this message translates to:
  /// **'Members and permissions did not load.'**
  String get wspDetailsError;

  /// No description provided for @wspRefreshError.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh. Check your connection and try again.'**
  String get wspRefreshError;

  /// No description provided for @wspLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave workspace'**
  String get wspLeave;

  /// No description provided for @wspLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave “{name}”?'**
  String wspLeaveTitle(String name);

  /// No description provided for @wspLeaveMessage.
  ///
  /// In en, this message translates to:
  /// **'You lose access to its tasks and members. To come back you need a new invitation.'**
  String get wspLeaveMessage;

  /// No description provided for @wspLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get wspLeaveConfirm;

  /// No description provided for @wspDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete “{name}”?'**
  String wspDeleteTitle(String name);

  /// No description provided for @wspDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Its tasks are deleted and all members removed, for everyone. This cannot be undone.'**
  String get wspDeleteMessage;

  /// No description provided for @wspDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get wspDeleteConfirm;

  /// No description provided for @wspNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New workspace'**
  String get wspNewTitle;

  /// No description provided for @wspCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get wspCreate;

  /// No description provided for @wspSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get wspSave;

  /// No description provided for @wspNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a name'**
  String get wspNameRequired;

  /// No description provided for @wspTooLong.
  ///
  /// In en, this message translates to:
  /// **'{max, plural, other{Use {max} characters or fewer}}'**
  String wspTooLong(int max);

  /// No description provided for @wspDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'What you changed will not be saved.'**
  String get wspDiscardMessage;

  /// No description provided for @wspDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get wspDiscard;

  /// No description provided for @wspKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get wspKeepEditing;

  /// No description provided for @wspGoneTitle.
  ///
  /// In en, this message translates to:
  /// **'This workspace no longer exists'**
  String get wspGoneTitle;

  /// No description provided for @wspGoneMessage.
  ///
  /// In en, this message translates to:
  /// **'It was deleted, or you are no longer a member of it.'**
  String get wspGoneMessage;

  /// No description provided for @wspGoToWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Go to my workspace'**
  String get wspGoToWorkspace;

  /// No description provided for @wspReadOnlyTitle.
  ///
  /// In en, this message translates to:
  /// **'You cannot edit this workspace'**
  String get wspReadOnlyTitle;

  /// No description provided for @wspReadOnlyMessage.
  ///
  /// In en, this message translates to:
  /// **'Your role does not allow it. An admin can change that.'**
  String get wspReadOnlyMessage;

  /// No description provided for @wspLoadError.
  ///
  /// In en, this message translates to:
  /// **'The workspace did not load. Check your connection and try again.'**
  String get wspLoadError;

  /// No description provided for @wspColorCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current color'**
  String get wspColorCurrent;

  /// No description provided for @wspColorBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get wspColorBlue;

  /// No description provided for @wspColorIndigo.
  ///
  /// In en, this message translates to:
  /// **'Indigo'**
  String get wspColorIndigo;

  /// No description provided for @wspColorPurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get wspColorPurple;

  /// No description provided for @wspColorRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get wspColorRose;

  /// No description provided for @wspColorBrown.
  ///
  /// In en, this message translates to:
  /// **'Brown'**
  String get wspColorBrown;

  /// No description provided for @wspColorAmber.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get wspColorAmber;

  /// No description provided for @wspColorOlive.
  ///
  /// In en, this message translates to:
  /// **'Olive'**
  String get wspColorOlive;

  /// No description provided for @wspColorGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get wspColorGreen;

  /// No description provided for @wspColorTeal.
  ///
  /// In en, this message translates to:
  /// **'Teal'**
  String get wspColorTeal;

  /// No description provided for @wspColorSlate.
  ///
  /// In en, this message translates to:
  /// **'Slate'**
  String get wspColorSlate;

  /// No description provided for @onbPromise.
  ///
  /// In en, this message translates to:
  /// **'Give your team clear tasks, follow them through review, and see what needs you.'**
  String get onbPromise;

  /// No description provided for @onbSwitchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Switch language to {language}'**
  String onbSwitchLanguage(String language);

  /// No description provided for @onbNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get onbNameRequired;

  /// No description provided for @onbEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get onbEmailRequired;

  /// No description provided for @onbPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get onbPasswordRequired;

  /// No description provided for @onbNewPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose a password.'**
  String get onbNewPasswordRequired;

  /// No description provided for @onbPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters. Longer is safer.'**
  String get onbPasswordRule;

  /// No description provided for @onbResetSentMessage.
  ///
  /// In en, this message translates to:
  /// **'If {email} has an account, a link to reset its password is on the way.'**
  String onbResetSentMessage(String email);

  /// No description provided for @onbResendLink.
  ///
  /// In en, this message translates to:
  /// **'Resend link'**
  String get onbResendLink;

  /// No description provided for @onbResendIn.
  ///
  /// In en, this message translates to:
  /// **'You can resend in {time}.'**
  String onbResendIn(String time);

  /// No description provided for @onbResentNotice.
  ///
  /// In en, this message translates to:
  /// **'Request sent again.'**
  String get onbResentNotice;

  /// No description provided for @onbUseOtherEmail.
  ///
  /// In en, this message translates to:
  /// **'Use another email'**
  String get onbUseOtherEmail;

  /// No description provided for @onbVerifyMessage.
  ///
  /// In en, this message translates to:
  /// **'We sent a link to {email}. Open it to confirm this address.'**
  String onbVerifyMessage(String email);

  /// No description provided for @onbVerifyAuto.
  ///
  /// In en, this message translates to:
  /// **'This page continues on its own once you do.'**
  String get onbVerifyAuto;

  /// No description provided for @onbVerifyContinue.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified — continue'**
  String get onbVerifyContinue;

  /// No description provided for @onbVerifySpam.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet? Look in your spam or junk folder.'**
  String get onbVerifySpam;

  /// No description provided for @onbUseOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'Use another account'**
  String get onbUseOtherAccount;

  /// No description provided for @onbWelcomeName.
  ///
  /// In en, this message translates to:
  /// **'Welcome, {name}'**
  String onbWelcomeName(String name);

  /// No description provided for @onbWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get onbWelcome;

  /// No description provided for @onbStartMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a workspace for your team, or join one when you are invited.'**
  String get onbStartMessage;

  /// No description provided for @onbStartInvitedMessage.
  ///
  /// In en, this message translates to:
  /// **'Join a workspace you were invited to, or create your own.'**
  String get onbStartInvitedMessage;

  /// No description provided for @onbInvitations.
  ///
  /// In en, this message translates to:
  /// **'Invitations'**
  String get onbInvitations;

  /// No description provided for @onbInvitationsError.
  ///
  /// In en, this message translates to:
  /// **'Your invitations did not load.'**
  String get onbInvitationsError;

  /// No description provided for @onbInvitedBy.
  ///
  /// In en, this message translates to:
  /// **'Invited by {name}'**
  String onbInvitedBy(String name);

  /// No description provided for @onbInvitedRole.
  ///
  /// In en, this message translates to:
  /// **'Role: {role}'**
  String onbInvitedRole(String role);

  /// No description provided for @onbJoin.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get onbJoin;

  /// No description provided for @onbJoinNamed.
  ///
  /// In en, this message translates to:
  /// **'Join {workspace}'**
  String onbJoinNamed(String workspace);

  /// No description provided for @onbDecline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get onbDecline;

  /// No description provided for @onbDeclineNamed.
  ///
  /// In en, this message translates to:
  /// **'Decline the invitation to {workspace}'**
  String onbDeclineNamed(String workspace);

  /// No description provided for @onbCreateWorkspace.
  ///
  /// In en, this message translates to:
  /// **'Create a workspace'**
  String get onbCreateWorkspace;

  /// No description provided for @onbWorkspaceGone.
  ///
  /// In en, this message translates to:
  /// **'This workspace no longer exists.'**
  String get onbWorkspaceGone;

  /// No description provided for @onbWorkspaceUnknown.
  ///
  /// In en, this message translates to:
  /// **'A workspace'**
  String get onbWorkspaceUnknown;

  /// No description provided for @pplMembersTitle.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get pplMembersTitle;

  /// No description provided for @pplPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No one} =1{1 person} other{{count} people}}'**
  String pplPeople(int count);

  /// No description provided for @pplPeopleIn.
  ///
  /// In en, this message translates to:
  /// **'{people} in {workspace}'**
  String pplPeopleIn(String workspace, String people);

  /// No description provided for @pplSearch.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email'**
  String get pplSearch;

  /// No description provided for @pplYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get pplYou;

  /// No description provided for @pplNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No one matches'**
  String get pplNoMatch;

  /// No description provided for @pplNoMatchHint.
  ///
  /// In en, this message translates to:
  /// **'Try another name, or show everyone.'**
  String get pplNoMatchHint;

  /// No description provided for @pplShowEveryone.
  ///
  /// In en, this message translates to:
  /// **'Show everyone'**
  String get pplShowEveryone;

  /// No description provided for @pplActionsFor.
  ///
  /// In en, this message translates to:
  /// **'Actions for {name}'**
  String pplActionsFor(String name);

  /// No description provided for @pplChangeRole.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get pplChangeRole;

  /// No description provided for @pplRoleFor.
  ///
  /// In en, this message translates to:
  /// **'Role for {name}'**
  String pplRoleFor(String name);

  /// No description provided for @pplRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from workspace'**
  String get pplRemove;

  /// No description provided for @pplRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String pplRemoveTitle(String name);

  /// No description provided for @pplRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'They lose access to {workspace} right away. Tasks they worked on stay.'**
  String pplRemoveMessage(String workspace);

  /// No description provided for @pplRemoveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get pplRemoveConfirm;

  /// No description provided for @pplInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get pplInvite;

  /// No description provided for @pplInviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get pplInviteTitle;

  /// No description provided for @pplRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get pplRole;

  /// No description provided for @pplRoleHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a role'**
  String get pplRoleHint;

  /// No description provided for @pplRolesLimited.
  ///
  /// In en, this message translates to:
  /// **'Only roles whose permissions you all have yourself are listed.'**
  String get pplRolesLimited;

  /// No description provided for @pplInviteSent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {email}'**
  String pplInviteSent(String email);

  /// No description provided for @pplErrEmailEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter an email address.'**
  String get pplErrEmailEmpty;

  /// No description provided for @pplErrEmailInvalid.
  ///
  /// In en, this message translates to:
  /// **'This email address is not complete.'**
  String get pplErrEmailInvalid;

  /// No description provided for @pplErrSelf.
  ///
  /// In en, this message translates to:
  /// **'This is your own address.'**
  String get pplErrSelf;

  /// No description provided for @pplErrMember.
  ///
  /// In en, this message translates to:
  /// **'This person is already a member.'**
  String get pplErrMember;

  /// No description provided for @pplErrInvited.
  ///
  /// In en, this message translates to:
  /// **'This person already has an open invitation.'**
  String get pplErrInvited;

  /// No description provided for @pplErrNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No TeamTasks account uses this email. Ask them to sign up, then invite them.'**
  String get pplErrNoAccount;

  /// No description provided for @pplErrRole.
  ///
  /// In en, this message translates to:
  /// **'Choose a role.'**
  String get pplErrRole;

  /// No description provided for @pplPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Pending invitations'**
  String get pplPendingTitle;

  /// No description provided for @pplPendingError.
  ///
  /// In en, this message translates to:
  /// **'Invitations did not load'**
  String get pplPendingError;

  /// No description provided for @pplPendingLine.
  ///
  /// In en, this message translates to:
  /// **'{role} · {when}'**
  String pplPendingLine(String role, String when);

  /// No description provided for @pplRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get pplRevoke;

  /// No description provided for @pplRevokeFor.
  ///
  /// In en, this message translates to:
  /// **'Revoke the invitation for {email}'**
  String pplRevokeFor(String email);

  /// No description provided for @pplRevokeTitle.
  ///
  /// In en, this message translates to:
  /// **'Revoke this invitation?'**
  String get pplRevokeTitle;

  /// No description provided for @pplRevokeMessage.
  ///
  /// In en, this message translates to:
  /// **'{email} can no longer join with it. You can send a new one later.'**
  String pplRevokeMessage(String email);

  /// No description provided for @pplLoadError.
  ///
  /// In en, this message translates to:
  /// **'This workspace did not load'**
  String get pplLoadError;

  /// No description provided for @pplRolesTitle.
  ///
  /// In en, this message translates to:
  /// **'Roles and permissions'**
  String get pplRolesTitle;

  /// No description provided for @pplRolesSection.
  ///
  /// In en, this message translates to:
  /// **'Roles'**
  String get pplRolesSection;

  /// No description provided for @pplNoRoles.
  ///
  /// In en, this message translates to:
  /// **'No roles yet'**
  String get pplNoRoles;

  /// No description provided for @pplNoRolesHint.
  ///
  /// In en, this message translates to:
  /// **'A role decides what someone may do and who reviews their work.'**
  String get pplNoRolesHint;

  /// No description provided for @pplChainTitle.
  ///
  /// In en, this message translates to:
  /// **'Who reviews whom'**
  String get pplChainTitle;

  /// No description provided for @pplChainLink.
  ///
  /// In en, this message translates to:
  /// **'{role} reports to {manager}'**
  String pplChainLink(String role, String manager);

  /// No description provided for @pplChainTop.
  ///
  /// In en, this message translates to:
  /// **'{role} completes work directly'**
  String pplChainTop(String role);

  /// No description provided for @pplReportsTo.
  ///
  /// In en, this message translates to:
  /// **'Reports to {role}'**
  String pplReportsTo(String role);

  /// No description provided for @pplCompletesDirectly.
  ///
  /// In en, this message translates to:
  /// **'Completes work directly'**
  String get pplCompletesDirectly;

  /// No description provided for @pplRoleSummary.
  ///
  /// In en, this message translates to:
  /// **'{people} · {line}'**
  String pplRoleSummary(String people, String line);

  /// No description provided for @pplYourRole.
  ///
  /// In en, this message translates to:
  /// **'Your role'**
  String get pplYourRole;

  /// No description provided for @pplReportsToLabel.
  ///
  /// In en, this message translates to:
  /// **'Reports to'**
  String get pplReportsToLabel;

  /// No description provided for @pplReportsToNone.
  ///
  /// In en, this message translates to:
  /// **'No one: completes work directly'**
  String get pplReportsToNone;

  /// No description provided for @pplReportsToHelp.
  ///
  /// In en, this message translates to:
  /// **'This role reviews their finished work.'**
  String get pplReportsToHelp;

  /// No description provided for @pplRoleName.
  ///
  /// In en, this message translates to:
  /// **'Role name'**
  String get pplRoleName;

  /// No description provided for @pplNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Enter a name.'**
  String get pplNameEmpty;

  /// No description provided for @pplNameTaken.
  ///
  /// In en, this message translates to:
  /// **'Another role has this name.'**
  String get pplNameTaken;

  /// No description provided for @pplCycle.
  ///
  /// In en, this message translates to:
  /// **'{manager} already reports to {role}, so {role} cannot report to {manager}.'**
  String pplCycle(String role, String manager);

  /// No description provided for @pplCycleSave.
  ///
  /// In en, this message translates to:
  /// **'Some roles report to each other in a circle. Change who one of them reports to, then save.'**
  String get pplCycleSave;

  /// No description provided for @pplAddRole.
  ///
  /// In en, this message translates to:
  /// **'Add role'**
  String get pplAddRole;

  /// No description provided for @pplAddRoleHint.
  ///
  /// In en, this message translates to:
  /// **'For example, Designer'**
  String get pplAddRoleHint;

  /// No description provided for @pplDeleteRole.
  ///
  /// In en, this message translates to:
  /// **'Delete role'**
  String get pplDeleteRole;

  /// No description provided for @pplDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {role}?'**
  String pplDeleteTitle(String role);

  /// No description provided for @pplDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Roles that report to it will complete work directly. It is deleted when you save.'**
  String get pplDeleteMessage;

  /// No description provided for @pplDeleteMembers.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person has this role. Give them another role first.} other{{count} people have this role. Give them another role first.}}'**
  String pplDeleteMembers(int count);

  /// No description provided for @pplDeleteInvites.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pending invitation uses this role. Revoke it first.} other{{count} pending invitations use this role. Revoke them first.}}'**
  String pplDeleteInvites(int count);

  /// No description provided for @pplUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Unsaved changes'**
  String get pplUnsaved;

  /// No description provided for @pplSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get pplSave;

  /// No description provided for @pplDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get pplDiscard;

  /// No description provided for @pplDiscardMessage.
  ///
  /// In en, this message translates to:
  /// **'Every role goes back to what is saved.'**
  String get pplDiscardMessage;

  /// No description provided for @pplKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get pplKeepEditing;

  /// No description provided for @pplConflict.
  ///
  /// In en, this message translates to:
  /// **'Someone else also changed {roles}. Your version stays until you save or discard.'**
  String pplConflict(String roles);

  /// No description provided for @pplConflictDeleted.
  ///
  /// In en, this message translates to:
  /// **'Someone else deleted {roles}, so your edits to it are gone.'**
  String pplConflictDeleted(String roles);

  /// No description provided for @pplLockOwn.
  ///
  /// In en, this message translates to:
  /// **'This is your own role. Someone else has to change its permissions.'**
  String get pplLockOwn;

  /// No description provided for @pplLockNotHeld.
  ///
  /// In en, this message translates to:
  /// **'You do not have this permission, so you cannot change it for others.'**
  String get pplLockNotHeld;

  /// No description provided for @pplLockAdmin.
  ///
  /// In en, this message translates to:
  /// **'This admin role has permissions you do not have, so you cannot limit it.'**
  String get pplLockAdmin;

  /// No description provided for @pplReadOnly.
  ///
  /// In en, this message translates to:
  /// **'You can view roles, but not change them.'**
  String get pplReadOnly;

  /// No description provided for @pplAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get pplAllowed;

  /// No description provided for @pplNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'Not allowed'**
  String get pplNotAllowed;

  /// No description provided for @pplPermissions.
  ///
  /// In en, this message translates to:
  /// **'Permissions'**
  String get pplPermissions;

  /// No description provided for @pplMatrixNote.
  ///
  /// In en, this message translates to:
  /// **'A lock marks what you cannot change: your own role, and permissions you do not have yourself.'**
  String get pplMatrixNote;

  /// No description provided for @pplCellOn.
  ///
  /// In en, this message translates to:
  /// **'{role}: {permission}, on'**
  String pplCellOn(String role, String permission);

  /// No description provided for @pplCellOff.
  ///
  /// In en, this message translates to:
  /// **'{role}: {permission}, off'**
  String pplCellOff(String role, String permission);

  /// No description provided for @pplPermWorkspaceEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit workspace details'**
  String get pplPermWorkspaceEdit;

  /// No description provided for @pplPermWorkspaceEditDesc.
  ///
  /// In en, this message translates to:
  /// **'Can change the name, description and color.'**
  String get pplPermWorkspaceEditDesc;

  /// No description provided for @pplPermWorkspaceDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete the workspace'**
  String get pplPermWorkspaceDelete;

  /// No description provided for @pplPermWorkspaceDeleteDesc.
  ///
  /// In en, this message translates to:
  /// **'Can delete the workspace with everything in it. This makes the role an admin role.'**
  String get pplPermWorkspaceDeleteDesc;

  /// No description provided for @pplPermTasksAdd.
  ///
  /// In en, this message translates to:
  /// **'Create tasks'**
  String get pplPermTasksAdd;

  /// No description provided for @pplPermTasksAddDesc.
  ///
  /// In en, this message translates to:
  /// **'Can create tasks and assign them to people who report to them.'**
  String get pplPermTasksAddDesc;

  /// No description provided for @pplPermTasksEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit tasks'**
  String get pplPermTasksEdit;

  /// No description provided for @pplPermTasksEditDesc.
  ///
  /// In en, this message translates to:
  /// **'Can change any task: its title, details, due date and assignee.'**
  String get pplPermTasksEditDesc;

  /// No description provided for @pplPermTasksDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete tasks'**
  String get pplPermTasksDelete;

  /// No description provided for @pplPermTasksDeleteDesc.
  ///
  /// In en, this message translates to:
  /// **'Can delete any task for everyone.'**
  String get pplPermTasksDeleteDesc;

  /// No description provided for @pplPermRolesAdd.
  ///
  /// In en, this message translates to:
  /// **'Add roles'**
  String get pplPermRolesAdd;

  /// No description provided for @pplPermRolesAddDesc.
  ///
  /// In en, this message translates to:
  /// **'Can create roles with permissions they have themselves.'**
  String get pplPermRolesAddDesc;

  /// No description provided for @pplPermRolesEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit roles'**
  String get pplPermRolesEdit;

  /// No description provided for @pplPermRolesEditDesc.
  ///
  /// In en, this message translates to:
  /// **'Can rename roles, change their permissions and choose who reports to whom.'**
  String get pplPermRolesEditDesc;

  /// No description provided for @pplPermRolesDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete roles'**
  String get pplPermRolesDelete;

  /// No description provided for @pplPermRolesDeleteDesc.
  ///
  /// In en, this message translates to:
  /// **'Can delete roles that nobody has.'**
  String get pplPermRolesDeleteDesc;

  /// No description provided for @pplPermPeopleAdd.
  ///
  /// In en, this message translates to:
  /// **'Invite people'**
  String get pplPermPeopleAdd;

  /// No description provided for @pplPermPeopleAddDesc.
  ///
  /// In en, this message translates to:
  /// **'Can invite people and revoke invitations.'**
  String get pplPermPeopleAddDesc;

  /// No description provided for @pplPermPeopleEdit.
  ///
  /// In en, this message translates to:
  /// **'Change people\'s roles'**
  String get pplPermPeopleEdit;

  /// No description provided for @pplPermPeopleEditDesc.
  ///
  /// In en, this message translates to:
  /// **'Can give other members a different role.'**
  String get pplPermPeopleEditDesc;

  /// No description provided for @pplPermPeopleDelete.
  ///
  /// In en, this message translates to:
  /// **'Remove people'**
  String get pplPermPeopleDelete;

  /// No description provided for @pplPermPeopleDeleteDesc.
  ///
  /// In en, this message translates to:
  /// **'Can remove other members from the workspace.'**
  String get pplPermPeopleDeleteDesc;

  /// No description provided for @tdtPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get tdtPriority;

  /// No description provided for @tdtMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} min ago}}'**
  String tdtMinutesAgo(int count);

  /// No description provided for @tdtHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} h ago}}'**
  String tdtHoursAgo(int count);

  /// No description provided for @tdtDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, other{{count} d ago}}'**
  String tdtDaysAgo(int count);

  /// No description provided for @stgDeleteTypeWord.
  ///
  /// In en, this message translates to:
  /// **'Type “{word}” to confirm'**
  String stgDeleteTypeWord(String word);

  /// No description provided for @polBCompletedReadOnly.
  ///
  /// In en, this message translates to:
  /// **'It is completed. A completed task can only be read and discussed.'**
  String get polBCompletedReadOnly;

  /// Read aloud for an invitation.
  ///
  /// In en, this message translates to:
  /// **'Invitation to {workspace} from {person} as {role}'**
  String polCInvitation(String workspace, String person, String role);

  /// Read aloud for an invitation without a role.
  ///
  /// In en, this message translates to:
  /// **'Invitation to {workspace} from {person}'**
  String polCInvitationPlain(String workspace, String person);

  /// Why the button that deletes the account is off.
  ///
  /// In en, this message translates to:
  /// **'To delete the account, enter your password and type {word}.'**
  String polCDeleteNeeds(String word);

  /// Why the button that deletes the account is off.
  ///
  /// In en, this message translates to:
  /// **'Not available while you are an admin of a workspace.'**
  String get polCDeleteBlocked;

  /// Read aloud for a permission that cannot be changed. The cell says role, permission and state.
  ///
  /// In en, this message translates to:
  /// **'{cell}, locked. {reason}'**
  String polCCellLocked(String cell, String reason);

  /// No description provided for @polBStep.
  ///
  /// In en, this message translates to:
  /// **'{title}, item {index} of {total}'**
  String polBStep(String title, int index, int total);

  /// No description provided for @polBStepDone.
  ///
  /// In en, this message translates to:
  /// **'{title}, item {index} of {total}, done'**
  String polBStepDone(String title, int index, int total);

  /// No description provided for @polBSection.
  ///
  /// In en, this message translates to:
  /// **'{title}, {count, plural, =0{no tasks} one{1 task} other{{count} tasks}}'**
  String polBSection(String title, int count);

  /// No description provided for @polDCountAtLeast.
  ///
  /// In en, this message translates to:
  /// **'{count} or more'**
  String polDCountAtLeast(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
