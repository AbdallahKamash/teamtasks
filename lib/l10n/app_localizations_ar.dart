// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'TeamTasks';

  @override
  String get appTagline => 'إنجاز المهام، معاً';

  @override
  String get getStarted => 'ابدأ الآن';

  @override
  String get switchLanguageArabic => 'العربية';

  @override
  String get switchLanguageEnglish => 'English';

  @override
  String get languageSystem => 'النظام';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSectionTitle => 'لغة التطبيق';

  @override
  String get backTooltip => 'رجوع';

  @override
  String get closeLabel => 'إغلاق';

  @override
  String get cancelLabel => 'إلغاء';

  @override
  String get undoLabel => 'تراجع';

  @override
  String get applyLabel => 'تطبيق';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get retryLabel => 'إعادة المحاولة';

  @override
  String get refreshLabel => 'تحديث';

  @override
  String get refreshShort => 'إعادة';

  @override
  String get clearLabel => 'مسح';

  @override
  String get deleteLabel => 'حذف';

  @override
  String get addLabel => 'إضافة';

  @override
  String get allLabel => 'الكل';

  @override
  String get filterLabel => 'تصفية';

  @override
  String get filterActiveLabel => 'تصفية (مفعّل)';

  @override
  String get searchClearTooltip => 'مسح البحث';

  @override
  String get unexpectedErrorTitle => 'حدث خطأ غير متوقع';

  @override
  String get unexpectedErrorMessage => 'حاول مرة أخرى بعد قليل.';

  @override
  String get renderErrorFallback => 'تعذّر عرض هذا الجزء';

  @override
  String get authFieldName => 'الاسم';

  @override
  String get authFieldEmail => 'البريد الإلكتروني';

  @override
  String get authFieldPassword => 'كلمة المرور';

  @override
  String get authFieldConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get authRequiredFieldTitle => 'حقل مطلوب';

  @override
  String authRequiredFieldMessage(String field) {
    return 'أدخل $field للمتابعة.';
  }

  @override
  String get authMissingFieldsTitle => 'حقول ناقصة';

  @override
  String authMissingFieldsMessage(String fields) {
    return 'أكمل: $fields.';
  }

  @override
  String get authInvalidEmailTitle => 'بريد إلكتروني غير صالح';

  @override
  String get authInvalidEmailMessage =>
      'تأكد من كتابته بشكل صحيح، مثل name@example.com.';

  @override
  String get authWrongCredentialsTitle => 'بيانات الدخول غير صحيحة';

  @override
  String get authWrongCredentialsMessage =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get authUserDisabledTitle => 'الحساب موقوف';

  @override
  String get authUserDisabledMessage =>
      'تم إيقاف هذا الحساب. تواصل مع الدعم للمساعدة.';

  @override
  String get authEmailInUseTitle => 'البريد مستخدم بالفعل';

  @override
  String get authEmailInUseMessage =>
      'يوجد حساب بهذا البريد. جرّب تسجيل الدخول بدلًا من ذلك.';

  @override
  String get authWeakPasswordTitle => 'كلمة مرور ضعيفة';

  @override
  String get authWeakPasswordMessage =>
      'استخدم 6 أحرف على الأقل مع مزيج من الحروف والأرقام.';

  @override
  String get authTooManyRequestsTitle => 'محاولات كثيرة';

  @override
  String get authTooManyRequestsMessage =>
      'تم إيقاف المحاولات مؤقتًا. انتظر قليلًا ثم حاول مجددًا.';

  @override
  String get authNoConnectionTitle => 'لا يوجد اتصال';

  @override
  String get authNoConnectionMessage =>
      'تحقق من اتصالك بالإنترنت وحاول مرة أخرى.';

  @override
  String get authNotAllowedTitle => 'غير متاح حاليًا';

  @override
  String get authNotAllowedMessage =>
      'تسجيل الدخول بالبريد الإلكتروني غير مفعّل.';

  @override
  String get authTimeoutTitle => 'انتهت مهلة الاتصال';

  @override
  String get authTimeoutMessage =>
      'الاتصال غير مستقر حالياً، يرجى التحقق من الشبكة والمحاولة مجدداً.';

  @override
  String get authPermissionDeniedTitle => 'تعذّر الوصول إلى بياناتك';

  @override
  String get authPermissionDeniedMessage =>
      'ليست لديك صلاحية الوصول إلى قاعدة البيانات.';

  @override
  String get authNetworkUnstableTitle => 'اتصال الشبكة غير مستقر';

  @override
  String get authNetworkUnstableMessage =>
      'تعذّر الوصول للخادم حالياً. سيتم المزامنة تلقائياً عند تحسن الاتصال.';

  @override
  String get validationNameTooShortTitle => 'الاسم قصير جدًا';

  @override
  String get validationNameTooShortMessage =>
      'أدخل اسمك الكامل ليتعرّف عليك فريقك.';

  @override
  String get validationNameTooLongTitle => 'الاسم طويل جدًا';

  @override
  String get validationPasswordTooShortTitle => 'كلمة المرور قصيرة';

  @override
  String get validationPasswordTooShortMessage =>
      'يجب أن تتكون من 6 أحرف على الأقل.';

  @override
  String get validationPasswordsMismatchTitle => 'كلمتا المرور غير متطابقتين';

  @override
  String get validationPasswordsMismatchMessage =>
      'أعد كتابة كلمة المرور في حقل التأكيد.';

  @override
  String get validationDisplayNameEmpty => 'الرجاء إدخال الاسم بالكامل';

  @override
  String get validationDisplayNameShort =>
      'الاسم يجب أن يتكون من حرفين على الأقل';

  @override
  String get validationInvalidHttpUrl =>
      'أدخل رابطًا صالحًا يبدأ بـ http:// أو https://';

  @override
  String get authSignInTitle => 'مرحبًا بعودتك';

  @override
  String get authSignInSubtitle => 'سجّل الدخول للمتابعة';

  @override
  String get authSignUpTitle => 'إنشاء حساب';

  @override
  String get authSignUpSubtitle => 'أنشئ حسابك لإدارة مهام فريقك';

  @override
  String get authFullNameHint => 'الاسم بالكامل';

  @override
  String get authEmailHint => 'البريد الإلكتروني';

  @override
  String get authPasswordHint => 'كلمة المرور';

  @override
  String get authConfirmPasswordHint => 'تأكيد كلمة المرور';

  @override
  String get authForgotPasswordLink => 'نسيت كلمة المرور؟';

  @override
  String get authSignInButton => 'تسجيل الدخول';

  @override
  String get authSignUpButton => 'إنشاء حساب';

  @override
  String get authHaveAccountPrompt => 'لديك حساب بالفعل؟';

  @override
  String get authNoAccountPrompt => 'ليس لديك حساب؟';

  @override
  String get authSwitchToSignIn => 'سجّل دخولك';

  @override
  String get authSwitchToSignUp => 'أنشئ حسابك';

  @override
  String get authShowPasswordTooltip => 'إظهار كلمة المرور';

  @override
  String get authHidePasswordTooltip => 'إخفاء كلمة المرور';

  @override
  String authFieldEnterHint(String label) {
    return 'أدخل $label';
  }

  @override
  String get authVerifyRequiredTitle => 'أكّد بريدك الإلكتروني';

  @override
  String authVerifyRequiredMessage(String email) {
    return 'افتح رابط التحقق المرسل إلى $email للمتابعة.';
  }

  @override
  String get authSignedInTitle => 'تم تسجيل الدخول';

  @override
  String authWelcomeBackUser(String name) {
    return 'أهلًا بعودتك، $name';
  }

  @override
  String get authAccountCreatedTitle => 'تم إنشاء حسابك';

  @override
  String authVerificationSentMessage(String email) {
    return 'أرسلنا رابط التحقق إلى $email.';
  }

  @override
  String get forgotPasswordTitle => 'نسيت كلمة المرور؟';

  @override
  String get forgotPasswordSubtitle =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابطًا لإعادة تعيين كلمة المرور.';

  @override
  String get forgotPasswordSendButton => 'إرسال الرابط';

  @override
  String get forgotPasswordBackToLogin => 'العودة لتسجيل الدخول';

  @override
  String get forgotPasswordSentTitle => 'تم إرسال الرابط';

  @override
  String forgotPasswordSentMessage(String email) {
    return 'تحقق من صندوق الوارد في $email.';
  }

  @override
  String get verifyEmailTitle => 'تحقق من بريدك الإلكتروني';

  @override
  String verifyEmailSentTo(String email) {
    return 'تم إرسال بريد التحقق إلى $email';
  }

  @override
  String get verifyEmailInboxFallback =>
      'تحقق من صندوق الوارد في بريدك الإلكتروني.';

  @override
  String get verifyEmailAlreadyVerified => 'تحققت بالفعل';

  @override
  String get verifyEmailResend => 'إعادة الإرسال';

  @override
  String get verifyEmailSignOutUseAnother => 'تسجيل الخروج واستخدام بريد آخر';

  @override
  String verifyEmailResendCountdown(int seconds) {
    return 'إعادة الإرسال خلال $seconds ثانية';
  }

  @override
  String get verifyEmailResentTitle => 'تم إعادة الإرسال';

  @override
  String get verifyEmailResentMessage => 'أرسلنا رابط تحقق جديدًا إلى بريدك.';

  @override
  String get verifyEmailSuccessTitle => 'تم تأكيد بريدك';

  @override
  String get verifyEmailSuccessMessage => 'كل شيء جاهز، لنبدأ!';

  @override
  String get verifyEmailNotYetTitle => 'لم يتم التأكيد بعد';

  @override
  String get verifyEmailNotYetMessage =>
      'افتح رابط التحقق في بريدك الإلكتروني ثم حاول مجددًا.';

  @override
  String get navMyTasks => 'مهامي';

  @override
  String get navAssignedShort => 'المُسندة';

  @override
  String get navAssignedFull => 'المهام التي أسندتها';

  @override
  String get navHistoryShort => 'السجل';

  @override
  String get navHistoryFull => 'سجل المهام';

  @override
  String get navWorkspaceShort => 'المساحة';

  @override
  String get navWorkspaceFull => 'إعدادات مساحة العمل';

  @override
  String get navNotifications => 'التنبيهات';

  @override
  String get navAddWorkspace => 'إضافة مساحة عمل جديدة';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get menuTooltip => 'القائمة';

  @override
  String get addTaskTooltip => 'إضافة مهمة';

  @override
  String get defaultUserName => 'مستخدم';

  @override
  String get accountLoadError => 'تعذّر تحميل بيانات الحساب';

  @override
  String get networkOfflineBanner =>
      'لا يوجد اتصال بالإنترنت · يتم عرض البيانات المحفوظة';

  @override
  String get networkSyncingBanner => 'جارٍ مزامنة التغييرات المحلية...';

  @override
  String get networkDegradedBanner => 'الاتصال بطيء · قد تتأخر التحديثات';

  @override
  String get workspaceLoadErrorRetry => 'تعذّر التحميل · إعادة';

  @override
  String workspaceSwitchSemantics(String name) {
    return 'تبديل مساحة العمل: $name';
  }

  @override
  String get workspaceDefaultName => 'مساحة عمل';

  @override
  String get workspacesSheetTitle => 'مساحات العمل';

  @override
  String get workspaceSearchHint => 'ابحث عن مساحة عمل...';

  @override
  String get workspaceNoMatches => 'لا توجد مساحات مطابقة';

  @override
  String workspaceRoleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مسمى وظيفي',
      many: '$count مسمى وظيفي',
      few: '$count مسميات وظيفية',
      two: 'مسمان وظيفيان',
      one: 'مسمى وظيفي واحد',
      zero: 'بدون مسميات',
    );
    return '$_temp0';
  }

  @override
  String get noWorkspaceTitle => 'لا توجد مساحة عمل بعد';

  @override
  String get noWorkspaceSubtitle =>
      'أنشئ مساحة عمل جديدة للبدء في تنظيم المهام ودعوة فريقك.';

  @override
  String get noWorkspaceButton => 'إنشاء مساحة عمل';

  @override
  String get unsavedChangesTitle => 'تجاهل التغييرات؟';

  @override
  String get unsavedChangesMessage =>
      'لديك تعديلات غير محفوظة. هل تريد المغادرة دون حفظ؟';

  @override
  String get unsavedChangesStay => 'البقاء';

  @override
  String get unsavedChangesLeave => 'مغادرة';

  @override
  String get tasksSearchHint => 'ابحث في المهام...';

  @override
  String get tasksLoadError => 'تعذّر تحميل المهام';

  @override
  String get tasksNoFilterMatches => 'لا توجد مهام مطابقة للبحث أو التصفية';

  @override
  String get myTasksEmpty => 'لا توجد مهام مخصصة لك حالياً';

  @override
  String get assignedTasksEmpty => 'لم تقم بإسناد أي مهام بعد';

  @override
  String get taskHistoryEmpty => 'سجل المهام فارغ';

  @override
  String get sectionAwaitingReview => 'بانتظار مراجعتك';

  @override
  String get sectionInProgress => 'جاري العمل';

  @override
  String get sectionPendingReview => 'قيد المراجعة';

  @override
  String get sectionRejected => 'مرفوضة';

  @override
  String get sectionCompleted => 'مكتملة';

  @override
  String get untitledTask => 'مهمة بدون عنوان';

  @override
  String get noRole => 'بدون دور';

  @override
  String get memberFallback => 'عضو';

  @override
  String get priorityNormal => 'عادية';

  @override
  String get prioritySuggestion => 'اقتراح';

  @override
  String get priorityUrgent => 'عاجلة';

  @override
  String get priorityVeryUrgent => 'عاجلة جداً';

  @override
  String get statusAssigned => 'مُعينة';

  @override
  String get statusSubmittedForReview => 'قيد المراجعة';

  @override
  String get statusUnderReview => 'قيد التدقيق';

  @override
  String get statusCompleted => 'مكتملة';

  @override
  String get statusRejected => 'مرفوضة';

  @override
  String get addTaskTitle => 'إضافة مهمة جديدة';

  @override
  String get editTaskTitle => 'تعديل المهمة';

  @override
  String get taskSectionDetails => 'تفاصيل المهمة';

  @override
  String get taskTitleLabel => 'عنوان المهمة';

  @override
  String get taskTitleRequired => 'الرجاء إدخال عنوان المهمة';

  @override
  String get taskDescriptionLabel => 'وصف المهمة';

  @override
  String get taskSectionSettings => 'الإعدادات';

  @override
  String get taskTypeLabel => 'نوع المهمة';

  @override
  String get taskAssignToLabel => 'تعيين إلى';

  @override
  String taskAssigneeSelfSuffix(String name) {
    return '$name (أنا)';
  }

  @override
  String get taskNoEligibleMembers => 'لا يوجد أعضاء متاحون';

  @override
  String get taskSelectMemberHint => 'اختر شخصاً';

  @override
  String get taskSelectMemberRequired => 'الرجاء اختيار شخص للتعيين';

  @override
  String get taskSaveButton => 'حفظ المهمة';

  @override
  String get taskSaveChangesButton => 'حفظ التعديلات';

  @override
  String get taskMissingAssigneeMessage => 'الرجاء اختيار شخص لتعيين المهمة.';

  @override
  String get taskCreatedToast => 'تم إنشاء المهمة';

  @override
  String get taskUpdatedToast => 'تم تحديث المهمة';

  @override
  String get taskCreateErrorToast => 'تعذّر إنشاء المهمة';

  @override
  String get taskUpdateErrorToast => 'تعذّر تحديث المهمة';

  @override
  String get taskDetailTitleFallback => 'تفاصيل المهمة';

  @override
  String get taskDetailUnassigned => 'غير محدد';

  @override
  String get taskDetailMemberUnavailable => 'عضو غير متاح';

  @override
  String get taskDetailRejectionReasonTitle => 'سبب الرفض';

  @override
  String get taskDetailSectionDetails => 'التفاصيل';

  @override
  String get taskDetailNoDescription => 'لا يوجد وصف إضافي لهذه المهمة.';

  @override
  String get taskDetailCreator => 'المنشئ';

  @override
  String get taskDetailCurrentAssignee => 'المسند إليه حالياً';

  @override
  String get taskDetailCreatedAt => 'تاريخ الإنشاء';

  @override
  String get taskDetailLastSubmitted => 'آخر تسليم';

  @override
  String get taskDetailRejectedAt => 'تاريخ الرفض';

  @override
  String get taskDetailCompletedAt => 'تاريخ الاكتمال';

  @override
  String get taskDetailResubmitReview => 'إعادة إرسال للمراجعة';

  @override
  String get taskDetailMarkCompleteReview =>
      'وضع علامة كمنتهية (أرسل للمراجعة)';

  @override
  String get taskDetailCompleteTask => 'إنهاء المهمة';

  @override
  String taskDetailSendTo(String name) {
    return 'أرسل إلى $name للمراجعة';
  }

  @override
  String taskDetailResubmitTo(String name) {
    return 'أعد الإرسال إلى $name للمراجعة';
  }

  @override
  String get taskDetailReviewerDecision => 'قرار المراجع';

  @override
  String get taskDetailNotesLabel => 'سبب الرفض (مطلوب عند الرفض)';

  @override
  String get taskDetailRejectReasonRequired =>
      'أضف سببًا ليعرف المكلَّف ما يجب تعديله.';

  @override
  String get taskDetailApproveButton => 'موافقة';

  @override
  String get taskDetailRejectButton => 'رفض';

  @override
  String get taskDetailAwaitingReviewerNote =>
      'هذه المهمة بانتظار قرار المراجع.';

  @override
  String get taskDetailEditTooltip => 'تعديل المهمة';

  @override
  String get taskDetailReassignTooltip => 'إعادة إسناد المهمة';

  @override
  String get taskDetailDeleteTooltip => 'حذف المهمة';

  @override
  String get taskDetailDeleteTitle => 'حذف المهمة';

  @override
  String get taskDetailDeleteMessage =>
      'هل أنت متأكد من حذف هذه المهمة؟ لا يمكن التراجع عن هذا الإجراء.';

  @override
  String get taskDetailNoMembersTitle => 'لا يوجد أعضاء متاحون';

  @override
  String get taskDetailNoMembersMessage =>
      'لا توجد أشخاص يمكنك إسناد المهام إليهم.';

  @override
  String get taskDetailReassignTitle => 'إعادة إسناد المهمة';

  @override
  String get taskDetailReassignPrompt =>
      'اختر الشخص الذي تريد إعادة إسناد المهمة إليه:';

  @override
  String get taskDetailAssignAction => 'إسناد';

  @override
  String get taskDetailMembersLoadError => 'تعذّر تحميل الأعضاء';

  @override
  String get taskCompletedToast => 'تم إنهاء المهمة';

  @override
  String get taskSubmittedToast => 'تم إرسال المهمة للمراجعة';

  @override
  String get taskApprovedToast => 'تمت الموافقة على المهمة';

  @override
  String get taskApprovalUndoneToast => 'تم التراجع عن الموافقة';

  @override
  String get taskApproveErrorToast => 'تعذّر الموافقة على المهمة';

  @override
  String get taskRejectedToast => 'تم رفض المهمة';

  @override
  String get taskRejectErrorToast => 'تعذّر رفض المهمة';

  @override
  String get taskDeletedToast => 'تم حذف المهمة';

  @override
  String get taskDeleteErrorToast => 'تعذّر حذف المهمة';

  @override
  String get taskReassignedToast => 'تم إعادة إسناد المهمة';

  @override
  String get taskReassignErrorToast => 'تعذّر إعادة إسناد المهمة';

  @override
  String get notificationsTitle => 'التنبيهات';

  @override
  String get notificationsMarkAllRead => 'تحديد الكل كمقروء';

  @override
  String get notificationsLoadError => 'تعذّر تحميل التنبيهات حالياً';

  @override
  String get notificationsEmpty => 'لا يوجد تنبيهات حالياً';

  @override
  String get notificationDefaultTitle => 'تنبيه';

  @override
  String get notificationDefaultBody => 'لا توجد تفاصيل إضافية';

  @override
  String get notificationViewTask => 'عرض المهمة';

  @override
  String notificationInviteFrom(String workspace) {
    return 'يرغب في إضافتك إلى $workspace';
  }

  @override
  String notificationRoleBadge(String role) {
    return 'الدور: $role';
  }

  @override
  String get acceptLabel => 'قبول';

  @override
  String get rejectLabel => 'رفض';

  @override
  String get declineInvitationTitle => 'رفض الدعوة؟';

  @override
  String declineInvitationMessage(String workspace) {
    return 'لن تنضم إلى $workspace. يمكن لمن دعاك إرسال دعوة جديدة.';
  }

  @override
  String get notificationsAllReadToast => 'تم تحديد جميع التنبيهات كمقروءة';

  @override
  String get notificationsUpdateErrorToast => 'تعذّر تحديث التنبيهات';

  @override
  String get invitationAcceptedToast => 'تم قبول الدعوة بنجاح';

  @override
  String get invitationAcceptErrorToast => 'تعذّر قبول الدعوة';

  @override
  String get invitationRejectedToast => 'تم رفض الدعوة';

  @override
  String get invitationRejectErrorToast => 'تعذّر رفض الدعوة';

  @override
  String get invitationDetailTitle => 'تفاصيل الدعوة';

  @override
  String get invitationWorkspaceMissing =>
      'عذراً، مساحة العمل هذه لم تعد موجودة';

  @override
  String get invitationSenderLabel => 'المرسل';

  @override
  String get invitationRoleLabel => 'الدور المقترح';

  @override
  String get invitationAcceptJoin => 'قبول الانضمام';

  @override
  String get invitationRejectAction => 'رفض الدعوة';

  @override
  String get invitationLoadError => 'تعذّر تحميل تفاصيل الدعوة.';

  @override
  String get invitationInvalidError => 'عذراً، هذه الدعوة لم تعد صالحة.';

  @override
  String get workspaceSettingsEditWorkspace => 'تعديل مساحة العمل';

  @override
  String get workspaceSettingsEditScheme => 'تعديل الهيكل التنظيمي';

  @override
  String get workspaceSettingsMembersPermissions => 'الأعضاء والصلاحيات';

  @override
  String get addWorkspaceTitle => 'إضافة مساحة عمل';

  @override
  String get workspaceDetailsHeading => 'تفاصيل مساحة العمل';

  @override
  String get workspaceNameLabel => 'اسم مساحة العمل';

  @override
  String get workspaceNameHint => 'مثلاً: مشروعي الجديد';

  @override
  String get workspaceDescriptionLabel => 'وصف مساحة العمل (اختياري)';

  @override
  String get workspaceDescriptionHint =>
      'وصف قصير يساعد الفريق على فهم هدف المساحة...';

  @override
  String get workspaceColorLabel => 'لون مساحة العمل';

  @override
  String get createButton => 'إنشاء';

  @override
  String get workspaceNameRequiredMessage => 'يرجى إدخال اسم مساحة العمل.';

  @override
  String get workspaceCreatedToast => 'تم إنشاء مساحة العمل';

  @override
  String get workspaceCreateErrorToast => 'تعذّر إنشاء مساحة العمل';

  @override
  String get editWorkspaceTitle => 'تعديل مساحة العمل';

  @override
  String get workspaceDescriptionShortHint => 'وصف قصير...';

  @override
  String get workspaceLogoUrlLabel => 'رابط الشعار (اختياري)';

  @override
  String get deleteWorkspaceButton => 'حذف مساحة العمل';

  @override
  String get invalidUrlToastTitle => 'رابط غير صالح';

  @override
  String get workspaceUpdatedToast => 'تم تحديث مساحة العمل';

  @override
  String get workspaceUpdateErrorToast => 'تعذّر تحديث مساحة العمل';

  @override
  String get workspaceDeletedToast => 'تم حذف مساحة العمل';

  @override
  String get workspaceDeleteErrorToast => 'تعذّر حذف مساحة العمل';

  @override
  String get deleteConfirmTitle => 'هل أنت متأكد؟';

  @override
  String get deleteConfirmBody =>
      'هذا الإجراء لا يمكن التراجع عنه. سيتم حذف مساحة العمل وكل البيانات المرتبطة بها نهائياً.';

  @override
  String deleteConfirmPrompt(String workspaceName) {
    return 'للتحقق، يرجى كتابة \"$workspaceName\" أدناه:';
  }

  @override
  String get deleteForeverButton => 'حذف نهائي';

  @override
  String get colorPickerTitle => 'اختر لوناً';

  @override
  String get colorPickerCustomLabel => 'اختيار لون مخصص';

  @override
  String get schemeScreenTitle => 'تعديل الهيكل التنظيمي';

  @override
  String get schemeAddRoleLabel => 'إضافة مسمى وظيفي جديد';

  @override
  String get schemeAddRoleHint => 'أدخل المسمى الوظيفي (مثال: مدير)';

  @override
  String get schemeRolesSection => 'المسميات والعلاقات';

  @override
  String get schemeEmptyRoles => 'لا يوجد مسميات وظيفية بعد';

  @override
  String get schemeAdminBadge => 'أدمن';

  @override
  String get schemeDeleteRoleTooltip => 'حذف الدور';

  @override
  String get schemeReportsToLabel => 'يتبع لـ';

  @override
  String get schemeNoManagerOption => '— (لا أحد)';

  @override
  String get schemeSelectAllAdmin => 'تحديد الكل (أدمن)';

  @override
  String get schemeSelectAllAdminSubtitle => 'منح جميع الأذونات لهذا المسمى';

  @override
  String get permCategoryTasks => 'المهام';

  @override
  String get permCategoryMessages => 'الرسائل';

  @override
  String get permCategoryWorkspace => 'مساحة العمل';

  @override
  String get permCategoryRoles => 'المسميات';

  @override
  String get permCategoryPeople => 'الأشخاص';

  @override
  String get permActionAdd => 'إضافة';

  @override
  String get permActionEdit => 'تعديل';

  @override
  String get permActionDelete => 'حذف';

  @override
  String get schemeRoleExistsTitle => 'المسمى موجود بالفعل';

  @override
  String get schemeRoleExistsMessage => 'اختر اسمًا مختلفًا لهذا الدور.';

  @override
  String get schemeCannotDeleteTitle => 'لا يمكن حذف هذا الدور';

  @override
  String get schemeKeepOneAdminMessage =>
      'يجب أن يبقى دور واحد على الأقل بجميع الأذونات.';

  @override
  String schemePendingInvitesMessage(int count) {
    return 'يوجد $count دعوات معلقة بهذا الدور.';
  }

  @override
  String schemeActiveMembersMessage(int count) {
    return 'يوجد $count أعضاء حاليين بهذا الدور.';
  }

  @override
  String get schemeVerifyRoleError => 'تعذّر التحقق من الدور';

  @override
  String get schemeCycleWarning => 'لا يمكن إنشاء حلقة دائرية';

  @override
  String get schemeCannotRemovePermission => 'لا يمكن إزالة هذا الإذن';

  @override
  String get schemeCannotRemoveAllPermissions => 'لا يمكن إزالة جميع الأذونات';

  @override
  String get schemeSavedToast => 'تم حفظ الهيكل التنظيمي';

  @override
  String get schemeSaveErrorToast => 'تعذّر حفظ الهيكل التنظيمي';

  @override
  String get workspaceUsersTitle => 'أعضاء مساحة العمل';

  @override
  String get workspaceNotFound => 'لم يتم العثور على مساحة العمل';

  @override
  String get workspaceUsersListTitle => 'قائمة الأعضاء';

  @override
  String get workspaceUsersSearchHint => 'ابحث بالاسم أو البريد الإلكتروني...';

  @override
  String get workspaceUsersUnassignedFilter => 'بدون مسمى';

  @override
  String get workspaceUsersNoneFound => 'لم يتم العثور على أعضاء';

  @override
  String get workspaceUsersLoadError => 'تعذّر تحميل الأعضاء';

  @override
  String get workspaceDataLoadError => 'تعذّر تحميل بيانات مساحة العمل';

  @override
  String get workspaceNoRolesTitle => 'لا يوجد أدوار في مساحة العمل هذه';

  @override
  String get workspaceNoRolesSubtitle =>
      'يجب إعداد هيكل الأدوار (مثل: مدير، موظف) قبل دعوة الآخرين.';

  @override
  String get workspaceSetupRolesButton => 'إعداد الأدوار والهيكل';

  @override
  String get inviteMemberTitle => 'دعوة عضو جديد';

  @override
  String get inviteRoleLabel => 'تعيين الدور';

  @override
  String get inviteSendButton => 'إرسال الدعوة';

  @override
  String get editRoleLabel => 'تعديل الدور';

  @override
  String get removeMemberTooltip => 'حذف العضو';

  @override
  String get changeRoleDialogTitle => 'تغيير الدور';

  @override
  String get removeMemberTitle => 'حذف عضو';

  @override
  String removeMemberConfirm(String name) {
    return 'هل أنت متأكد من حذف $name من مساحة العمل؟';
  }

  @override
  String get cannotRemoveSelfTitle => 'لا يمكنك حذف نفسك';

  @override
  String get cannotRemoveMemberTitle => 'لا يمكن حذف هذا العضو';

  @override
  String get onlyAdminSelfMessage => 'أنت الأدمن الوحيد في مساحة العمل.';

  @override
  String get keepOneAdminMessage =>
      'يجب أن يبقى أدمن واحد على الأقل في مساحة العمل.';

  @override
  String get inviteEnterEmailMessage => 'يرجى إدخال البريد الإلكتروني.';

  @override
  String get inviteValidEmailMessage => 'يرجى إدخال بريد إلكتروني صحيح.';

  @override
  String get inviteSelectRoleMessage => 'يرجى اختيار الدور.';

  @override
  String get inviteSelfWarningTitle => 'لا يمكن إضافة نفسك';

  @override
  String get inviteSelfWarningMessage => 'أنت عضو في مساحة العمل بالفعل.';

  @override
  String get inviteAlreadyMemberTitle => 'عضو بالفعل';

  @override
  String get inviteAlreadyMemberMessage =>
      'هذا المستخدم عضو في مساحة العمل بالفعل.';

  @override
  String get inviteAlreadySentTitle => 'الدعوة مرسلة بالفعل';

  @override
  String get inviteAlreadySentMessage =>
      'المستخدم لديه دعوة معلقة لهذه المساحة.';

  @override
  String get inviteUserNotFoundTitle => 'المستخدم غير موجود';

  @override
  String get inviteUserNotFoundMessage => 'يرجى التأكد من البريد الإلكتروني.';

  @override
  String get inviteSuccessTitle => 'تمت إضافة المستخدم';

  @override
  String get inviteSuccessMessage => 'بانتظار قبوله للدعوة.';

  @override
  String get inviteErrorTitle => 'تعذّر إضافة المستخدم';

  @override
  String get cannotChangeRoleTitle => 'لا يمكن تغيير هذا الدور';

  @override
  String get roleUpdatedToast => 'تم تحديث الدور';

  @override
  String get roleUpdateErrorToast => 'تعذّر تحديث الدور';

  @override
  String get memberRemovedToast => 'تم حذف العضو';

  @override
  String get memberRemoveErrorToast => 'تعذّر حذف العضو';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get accountNotFoundMessage => 'تعذّر العثور على بيانات الحساب.';

  @override
  String get settingsLoadError => 'تعذّر تحميل بيانات الإعدادات.';

  @override
  String get settingsThemeTitle => 'مظهر التطبيق';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeSystem => 'النظام';

  @override
  String get themeDark => 'داكن';

  @override
  String get settingsStatusAppTitle => 'الحالة والتطبيق';

  @override
  String get statusConnected => 'متصل بالخادم';

  @override
  String get statusSyncing => 'جارٍ المزامنة...';

  @override
  String get statusOffline => 'غير متصل (وضع محلي)';

  @override
  String get statusSlow => 'اتصال بطيء';

  @override
  String appVersionLabel(String version) {
    return 'الإصدار $version';
  }

  @override
  String get clearCacheButton => 'مسح الذاكرة المؤقتة';

  @override
  String get clearCacheDialogTitle => 'مسح الذاكرة المؤقتة';

  @override
  String get clearCacheDialogMessage =>
      'سيتم حذف البيانات المخزنة محلياً وإعادة تحميلها من الخادم عند الحاجة.';

  @override
  String get clearCacheConfirmButton => 'مسح';

  @override
  String get clearCacheSuccessTitle => 'تم مسح الذاكرة المؤقتة';

  @override
  String get clearCacheSuccessMessage =>
      'ستُحدَّث البيانات تلقائياً عند الاتصال.';

  @override
  String get editProfileButton => 'تعديل بيانات الحساب';

  @override
  String get logoutButton => 'تسجيل الخروج';

  @override
  String get logoutConfirmTitle => 'تسجيل الخروج';

  @override
  String get logoutConfirmMessage => 'هل أنت متأكد أنك تريد تسجيل الخروج؟';

  @override
  String get editProfileTitle => 'تعديل الملف الشخصي';

  @override
  String get personalInfoHeading => 'المعلومات الشخصية';

  @override
  String get profileFullNameLabel => 'الاسم بالكامل';

  @override
  String get profileAvatarUrlLabel => 'رابط الصورة الشخصية';

  @override
  String get profileAvatarUrlHint => 'اتركه فارغاً لحذف الصورة';

  @override
  String get profileDobLabel => 'تاريخ الميلاد';

  @override
  String get profileClearDobTooltip => 'مسح التاريخ';

  @override
  String get profileSelectDob => 'اختر تاريخ الميلاد';

  @override
  String get invalidDataTitle => 'بيانات غير صالحة';

  @override
  String get profileUpdatedToast => 'تم تحديث الملف الشخصي';

  @override
  String get profileUpdateErrorToast => 'تعذّر تحديث الملف الشخصي';

  @override
  String get routeMissingDefault => 'الصفحة المطلوبة غير موجودة.';

  @override
  String get routeMissingWorkspaceId => 'معرّف مساحة العمل غير صالح.';

  @override
  String get routeErrorWorkspaceSettings => 'تعذّر فتح إعدادات مساحة العمل.';

  @override
  String get routeErrorWorkspaceScheme => 'تعذّر فتح الهيكل التنظيمي.';

  @override
  String get routeErrorWorkspaceUsers => 'تعذّر تحميل قائمة الأعضاء.';

  @override
  String get routeErrorTaskDetail => 'تعذّر تحميل بيانات المهمة.';

  @override
  String get routeMissingTask => 'هذه المهمة لم تعد موجودة.';

  @override
  String get routeErrorWorkspace => 'تعذّر تحميل مساحة العمل.';

  @override
  String get routeMissingWorkspace => 'عذراً، مساحة العمل هذه لم تعد موجودة.';

  @override
  String get tabTitleMyTasks => 'مهامي · TeamTasks';

  @override
  String get tabTitleAssigned => 'المهام المسندة · TeamTasks';

  @override
  String get tabTitleHistory => 'سجل المهام · TeamTasks';

  @override
  String get tabTitleWorkspaceSettings => 'إعدادات المساحة · TeamTasks';

  @override
  String get tabTitleSettings => 'الإعدادات · TeamTasks';

  @override
  String get tabTitleEditProfile => 'تعديل الحساب · TeamTasks';

  @override
  String get tabTitleAddWorkspace => 'مساحة عمل جديدة · TeamTasks';

  @override
  String get tabTitleNotifications => 'التنبيهات · TeamTasks';

  @override
  String get tabTitleAddTask => 'مهمة جديدة · TeamTasks';

  @override
  String get tabTitleAuth => 'تسجيل الدخول · TeamTasks';

  @override
  String get tabTitleForgotPassword => 'استعادة كلمة المرور · TeamTasks';

  @override
  String get tabTitleVerify => 'تأكيد البريد · TeamTasks';

  @override
  String get tabTitleEditTask => 'تعديل المهمة · TeamTasks';

  @override
  String get tabTitleTaskDetail => 'تفاصيل المهمة · TeamTasks';

  @override
  String get tabTitleMembers => 'الأعضاء · TeamTasks';

  @override
  String get tabTitleScheme => 'الهيكل التنظيمي · TeamTasks';

  @override
  String get tabTitleEditWorkspace => 'تعديل المساحة · TeamTasks';

  @override
  String get tabTitleInvitation => 'تفاصيل الدعوة · TeamTasks';

  @override
  String get timeJustNow => 'الآن';

  @override
  String timeMinutesAgo(int count) {
    return 'منذ $count دقيقة';
  }

  @override
  String timeHoursAgo(int count) {
    return 'منذ $count ساعة';
  }

  @override
  String timeDaysAgo(int count) {
    return 'منذ $count يوم';
  }

  @override
  String get avatarDefaultLabel => 'صورة رمزية';

  @override
  String get avatarFallbackInitial => '؟';

  @override
  String get notifTaskAssignedTitle => 'مهمة جديدة';

  @override
  String notifTaskAssignedBody(String title) {
    return '$title';
  }

  @override
  String get notifTaskSubmittedTitle => 'جاهزة للمراجعة';

  @override
  String notifTaskSubmittedBody(String title) {
    return '$title';
  }

  @override
  String get notifTaskApprovedTitle => 'تمت الموافقة على المهمة';

  @override
  String notifTaskApprovedBody(String title) {
    return '$title';
  }

  @override
  String get notifTaskRejectedTitle => 'مهمة مرفوضة';

  @override
  String notifTaskRejectedBody(String title) {
    return '$title';
  }

  @override
  String notifTaskRejectedBodyWithReason(String title, String reason) {
    return '$title. السبب: $reason';
  }

  @override
  String get dsLayoutTryAgain => 'أعد المحاولة';

  @override
  String get dsLayoutLoading => 'جارٍ التحميل';

  @override
  String get dsLayoutMore => 'المزيد';

  @override
  String get dsLayoutDismiss => 'إخفاء';

  @override
  String dsLayoutTypeToConfirm(String text) {
    return 'اكتب $text للتأكيد';
  }

  @override
  String dsLayoutNewItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر جديد',
      many: '$count عنصرًا جديدًا',
      few: '$count عناصر جديدة',
      two: 'عنصران جديدان',
      one: 'عنصر جديد واحد',
      zero: 'لا جديد',
    );
    return '$_temp0';
  }

  @override
  String get dsDataDueToday => 'اليوم';

  @override
  String get dsDataDueTomorrow => 'غدًا';

  @override
  String get dsDataOverdueToday => 'متأخرة';

  @override
  String dsDataOverdueDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخرة $days يوم',
      many: 'متأخرة $days يومًا',
      few: 'متأخرة $days أيام',
      two: 'متأخرة يومين',
      one: 'متأخرة يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String dsDataOverdueDaysSpoken(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخرة $days يوم',
      many: 'متأخرة $days يومًا',
      few: 'متأخرة $days أيام',
      two: 'متأخرة يومين',
      one: 'متأخرة يومًا واحدًا',
    );
    return '$_temp0';
  }

  @override
  String dsDataDueSpoken(String when) {
    return 'تستحق $when';
  }

  @override
  String dsDataChainStep(int step, int total, String label) {
    return 'الخطوة $step من $total: $label';
  }

  @override
  String dsDataChainStepWaiting(
    int step,
    int total,
    String label,
    String person,
  ) {
    return 'الخطوة $step من $total: $label، بانتظار $person';
  }

  @override
  String dsDataChainStepDone(int step, int total, String label, String person) {
    return 'الخطوة $step من $total: $label، $person';
  }

  @override
  String dsDataPeopleCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخص',
      many: '$count شخصًا',
      few: '$count أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
      zero: 'لا أحد',
    );
    return '$_temp0';
  }

  @override
  String dsDataUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر غير مقروء',
      many: '$count عنصرًا غير مقروء',
      few: '$count عناصر غير مقروءة',
      two: 'عنصران غير مقروءين',
      one: 'عنصر واحد غير مقروء',
    );
    return '$_temp0';
  }

  @override
  String get dsInputSearch => 'بحث';

  @override
  String get dsInputNoResults => 'لا توجد نتائج';

  @override
  String get dsInputNone => 'بدون';

  @override
  String get dsInputToday => 'اليوم';

  @override
  String get dsInputTomorrow => 'غدًا';

  @override
  String get dsInputNextWeek => 'بعد أسبوع';

  @override
  String get dsInputNoDate => 'بدون تاريخ';

  @override
  String get dsInputPickDate => 'اختر تاريخًا…';

  @override
  String get acctNeedsConnectionMessage =>
      'هذا الإجراء يحتاج إلى اتصال بالإنترنت. اتصل بالشبكة ثم أعد المحاولة.';

  @override
  String get acctWrongPasswordTitle => 'كلمة المرور غير صحيحة';

  @override
  String get acctWrongPasswordMessage => 'كلمة المرور الحالية غير صحيحة.';

  @override
  String get acctPasswordRequiredMessage => 'أدخل كلمة المرور الحالية.';

  @override
  String get acctSamePasswordMessage => 'اختر كلمة مرور مختلفة عن الحالية.';

  @override
  String get acctSignInAgainTitle => 'سجّل الدخول مجددًا';

  @override
  String get acctSignInAgainMessage =>
      'حفاظًا على أمانك، سجّل الخروج ثم الدخول مجددًا وأعد المحاولة.';

  @override
  String get acctPasswordChangedToast => 'تم تغيير كلمة المرور';

  @override
  String get acctDeletedToast => 'تم حذف الحساب';

  @override
  String get acctDeleteErrorTitle => 'تعذّر حذف الحساب';

  @override
  String get acctPasswordErrorTitle => 'تعذّر تغيير كلمة المرور';

  @override
  String acctDeleteBlockedMessage(String workspaces) {
    return 'أنت مدير في: $workspaces. اطلب من مدير آخر إزالتك، أو احذف مساحات العمل هذه أولًا.';
  }

  @override
  String get acctLeftWorkspaceToast => 'غادرت مساحة العمل';

  @override
  String get acctLeaveErrorTitle => 'تعذّرت مغادرة مساحة العمل';

  @override
  String get acctLeaveLastAdminMessage =>
      'أنت المدير الوحيد. عيّن شخصًا آخر مديرًا واطلب منه إزالتك، أو احذف مساحة العمل.';

  @override
  String get acctLeaveAdminMessage =>
      'لا يمكن للمدير المغادرة بنفسه. اطلب من مدير آخر إزالتك، أو احذف مساحة العمل.';

  @override
  String get acctInviteRevokedToast => 'تم سحب الدعوة';

  @override
  String get acctInviteRevokeErrorTitle => 'تعذّر سحب الدعوة';

  @override
  String get acctOwnRoleMessage => 'لا يمكنك تغيير دورك بنفسك.';

  @override
  String get acctRoleExceedsYoursMessage => 'لهذا الدور صلاحيات لا تملكها.';

  @override
  String get acctMemberProtectedMessage =>
      'هذا العضو مدير يملك صلاحيات لا تملكها.';

  @override
  String get acctRolesNeedAddMessage => 'ليست لديك صلاحية إضافة أدوار.';

  @override
  String get acctRolesNeedEditMessage => 'ليست لديك صلاحية تعديل الأدوار.';

  @override
  String get acctRolesNeedDeleteMessage => 'ليست لديك صلاحية حذف الأدوار.';

  @override
  String get acctRolesGrantMessage => 'يمكنك منح الصلاحيات التي تملكها فقط.';

  @override
  String get acctRolesOwnRoleMessage => 'لا يمكنك تعديل صلاحيات دورك أو حذفه.';

  @override
  String get acctRolesWeakensAdminMessage =>
      'لا يمكنك تقييد دور إداري يملك صلاحيات لا تملكها.';

  @override
  String get acctRolesTooManyMessage =>
      'عند وجود أكثر من 12 دورًا، لا يغيّر الصلاحيات إلا مدير كامل الصلاحيات.';

  @override
  String get acctRolesTooManyChangesMessage =>
      'غيّر صلاحيات 4 أدوار كحد أقصى في كل مرة، ثم احفظ.';

  @override
  String get acctUnsyncedDiscardedMessage =>
      'لم تُحفظ بعض التغييرات التي أجريتها دون اتصال قبل تسجيل الخروج.';

  @override
  String get acctStartupFailedTitle => 'تعذّر تشغيل TeamTasks';

  @override
  String get acctStartupFailedMessage =>
      'حدث خطأ أثناء التشغيل. تحقق من اتصالك ثم أعد المحاولة.';

  @override
  String get acctStartupRetryButton => 'إعادة المحاولة';

  @override
  String get shellToday => 'اليوم';

  @override
  String get shellTasks => 'المهام';

  @override
  String get shellInbox => 'الوارد';

  @override
  String get shellWorkspace => 'مساحة العمل';

  @override
  String get shellRoles => 'الأدوار';

  @override
  String get shellGetStarted => 'ابدأ من هنا';

  @override
  String get shellChangePassword => 'تغيير كلمة المرور';

  @override
  String get shellDeleteAccount => 'حذف الحساب';

  @override
  String get shellWorkspacesError =>
      'لم تُحمَّل مساحات العمل. تحقق من اتصالك ثم أعد المحاولة.';

  @override
  String get shellLateWriteError =>
      'لم يُحفظ تغيير أجريته قبل قليل. راجعه ثم أعد المحاولة.';

  @override
  String shellAccountSemantics(String name) {
    return '$name، الحساب والإعدادات';
  }

  @override
  String get shellNotFoundAction => 'الانتقال إلى الصفحة الرئيسية';

  @override
  String shellTaskPriority(String priority) {
    return 'الأولوية: $priority';
  }

  @override
  String shellTaskChecklist(int done, int total) {
    return 'أُنجز $done من $total من الخطوات';
  }

  @override
  String shellTaskAssignee(String name) {
    return 'مُسندة إلى $name';
  }

  @override
  String get shellSemanticSeparator => '، ';

  @override
  String tdyDate(String weekday, String day) {
    return '$weekday، $day';
  }

  @override
  String get tdyOverdue => 'متأخرة';

  @override
  String get tdyDueToday => 'تستحق اليوم';

  @override
  String get tdyToReview => 'للمراجعة';

  @override
  String get tdyNeedsReview => 'بانتظار مراجعتك';

  @override
  String get tdyReturned => 'أُعيدت إليك';

  @override
  String get tdyUpcoming => 'القادمة';

  @override
  String tdyOverdueCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة متأخرة',
      many: '$count مهمة متأخرة',
      few: '$count مهام متأخرة',
      two: 'مهمتان متأخرتان',
      one: 'مهمة واحدة متأخرة',
      zero: 'لا مهام متأخرة',
    );
    return '$_temp0';
  }

  @override
  String tdyDueTodayCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة مستحقة اليوم',
      many: '$count مهمة مستحقة اليوم',
      few: '$count مهام مستحقة اليوم',
      two: 'مهمتان مستحقتان اليوم',
      one: 'مهمة واحدة مستحقة اليوم',
      zero: 'لا مهام مستحقة اليوم',
    );
    return '$_temp0';
  }

  @override
  String tdyToReviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة للمراجعة',
      many: '$count مهمة للمراجعة',
      few: '$count مهام للمراجعة',
      two: 'مهمتان للمراجعة',
      one: 'مهمة واحدة للمراجعة',
      zero: 'لا مهام للمراجعة',
    );
    return '$_temp0';
  }

  @override
  String tdySubmittedBy(String name) {
    return 'مُرسلة من $name';
  }

  @override
  String get tdyAllClear => 'لا شيء ينتظرك';

  @override
  String get tdyAllClearMessage => 'تظهر هنا المهام التي تحتاج إليك.';

  @override
  String tslOpenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة مفتوحة',
      many: '$count مهمة مفتوحة',
      few: '$count مهام مفتوحة',
      two: 'مهمتان مفتوحتان',
      one: 'مهمة مفتوحة واحدة',
      zero: 'لا مهام مفتوحة',
    );
    return '$_temp0';
  }

  @override
  String get tslTabMine => 'مهامي';

  @override
  String get tslTabAssigned => 'أسندتُها';

  @override
  String get tslTabDone => 'المنجزة';

  @override
  String get tslThisWeek => 'هذا الأسبوع';

  @override
  String get tslLater => 'لاحقًا';

  @override
  String get tslNoDate => 'بلا موعد';

  @override
  String get tslSortTitle => 'الترتيب حسب';

  @override
  String tslSortButton(String order) {
    return 'الترتيب: $order';
  }

  @override
  String get tslSortDue => 'موعد الاستحقاق';

  @override
  String get tslSortNewest => 'الأحدث';

  @override
  String get tslSortByTitle => 'العنوان';

  @override
  String get tslStatus => 'الحالة';

  @override
  String get tslPriority => 'الأولوية';

  @override
  String get tslDue => 'الاستحقاق';

  @override
  String get tslAssignee => 'المكلَّف';

  @override
  String get tslAnyone => 'أي شخص';

  @override
  String get tslApply => 'تطبيق';

  @override
  String get tslReset => 'إعادة ضبط';

  @override
  String get tslFilterTitle => 'تصفية المهام';

  @override
  String tslRemoveFilter(String name) {
    return 'إزالة التصفية: $name';
  }

  @override
  String tslSearchChip(String text) {
    return '«$text»';
  }

  @override
  String tslResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة مطابقة',
      many: '$count مهمة مطابقة',
      few: '$count مهام مطابقة',
      two: 'مهمتان مطابقتان',
      one: 'مهمة مطابقة واحدة',
      zero: 'لا مهام مطابقة',
    );
    return '$_temp0';
  }

  @override
  String get tslCloseSearch => 'إغلاق البحث';

  @override
  String get tslEmptyMine => 'لا مهام مُسندة إليك';

  @override
  String get tslEmptyAssigned => 'لم تُسند أي مهمة بعد';

  @override
  String get tslEmptyDone => 'لم تُنجز أي مهمة بعد';

  @override
  String get tslNoMatch => 'لا توجد مهام مطابقة';

  @override
  String get tslClearFilters => 'مسح التصفية';

  @override
  String get tslOpen => 'فتح';

  @override
  String get tslSubmitReview => 'إرسال للمراجعة';

  @override
  String get tslSwipeSubmit => 'إرسال';

  @override
  String get tslSwipeComplete => 'إنهاء';

  @override
  String tslActionsFor(String title) {
    return 'إجراءات $title';
  }

  @override
  String get tslNoReviewer =>
      'لم تُرسَل المهمة: لا أحد يشغل الدور الذي يراجع عملك. اطلب من مدير مساحة العمل تعيين شخص له.';

  @override
  String get tslDeleteTitle => 'حذف هذه المهمة؟';

  @override
  String tslDeleteMessage(String title) {
    return 'ستُحذف «$title» لدى الجميع، ولا يمكن التراجع عن ذلك.';
  }

  @override
  String get tslSelectTask => 'اختر مهمة';

  @override
  String get tslSelectTaskHint => 'ستُفتح هنا بجانب القائمة.';

  @override
  String get tslLoadingMore => 'جارٍ تحميل المهام الأقدم';

  @override
  String get tslLoadMoreError => 'لم تُحمَّل المهام الأقدم';

  @override
  String get tdtTaskOptions => 'خيارات المهمة';

  @override
  String get tdtFormerMember => 'عضو سابق';

  @override
  String get tdtUnassigned => 'لا أحد';

  @override
  String get tdtUnknownPerson => 'غير معروف';

  @override
  String get tdtNoReview => 'لا تحتاج إلى مراجعة';

  @override
  String tdtRoleVacant(String role) {
    return '$role (لا أحد حاليًا)';
  }

  @override
  String get tdtChainAssigned => 'مُسندة';

  @override
  String get tdtChainSubmitted => 'مُسلَّمة';

  @override
  String get tdtChainReview => 'المراجعة';

  @override
  String get tdtChainReviewed => 'رُوجعت';

  @override
  String get tdtChainRejected => 'مرفوضة';

  @override
  String get tdtChainDone => 'مُنجزة';

  @override
  String tdtChainRejectedSemantics(int step, int total, String name) {
    return 'الخطوة $step من $total: مرفوضة، وعادت إلى $name';
  }

  @override
  String get tdtAssignee => 'المكلَّف';

  @override
  String get tdtReviewer => 'المُراجع';

  @override
  String get tdtDue => 'الاستحقاق';

  @override
  String get tdtCreatedBy => 'أنشأها';

  @override
  String get tdtCreatedOn => 'تاريخ الإنشاء';

  @override
  String get tdtDescription => 'الوصف';

  @override
  String get tdtAddDescription => 'أضف وصفًا';

  @override
  String tdtRejectedByBecause(String name, String reason) {
    return 'رفضها $name: $reason';
  }

  @override
  String tdtRejectedBecause(String reason) {
    return 'سبب الرفض: $reason';
  }

  @override
  String tdtRejectedBy(String name) {
    return 'رفضها $name دون ذكر السبب.';
  }

  @override
  String get tdtRejectedNoReason => 'رُفضت دون ذكر السبب.';

  @override
  String get tdtChecklist => 'الخطوات';

  @override
  String tdtChecklistCount(int done, int total) {
    return '$done من $total';
  }

  @override
  String get tdtAddStep => 'أضف خطوة';

  @override
  String get tdtStepLabel => 'الخطوة';

  @override
  String get tdtSaveStep => 'حفظ الخطوة';

  @override
  String tdtStepOptions(String title) {
    return 'خيارات $title';
  }

  @override
  String get tdtEditStep => 'تعديل';

  @override
  String get tdtMoveUp => 'نقل لأعلى';

  @override
  String get tdtMoveDown => 'نقل لأسفل';

  @override
  String get tdtStepEmpty => 'اكتب ما هي الخطوة.';

  @override
  String tdtStepTooLong(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أطول من الحد بـ $count حرف',
      many: 'أطول من الحد بـ $count حرفًا',
      few: 'أطول من الحد بـ $count أحرف',
      two: 'أطول من الحد بحرفين',
      one: 'أطول من الحد بحرف واحد',
    );
    return '$_temp0. الحد الأقصى للخطوة $max.';
  }

  @override
  String tdtStepsFull(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'تتسع القائمة لـ $max خطوة. احذف واحدة لتضيف غيرها.',
      many: 'تتسع القائمة لـ $max خطوةً. احذف واحدة لتضيف غيرها.',
    );
    return '$_temp0';
  }

  @override
  String get tdtActivity => 'النشاط';

  @override
  String get tdtActivityEmpty => 'لا توجد تعليقات بعد.';

  @override
  String get tdtActivityError => 'تعذّر تحميل النشاط.';

  @override
  String tdtEventCreated(String name) {
    return 'أنشأ $name المهمة';
  }

  @override
  String tdtEventSubmitted(String name) {
    return 'سلّمها $name للمراجعة';
  }

  @override
  String tdtEventApproved(String name) {
    return 'وافق عليها $name';
  }

  @override
  String tdtEventCompleted(String name) {
    return 'أنجزها $name';
  }

  @override
  String tdtEventRejected(String name) {
    return 'رفضها $name';
  }

  @override
  String tdtEventReassigned(String name) {
    return 'أعاد $name إسنادها';
  }

  @override
  String tdtEventEdited(String name) {
    return 'عدّلها $name';
  }

  @override
  String get tdtCommentLabel => 'تعليق';

  @override
  String get tdtCommentHint => 'اكتب تعليقًا';

  @override
  String get tdtSendComment => 'إرسال التعليق';

  @override
  String get tdtCommentOptions => 'خيارات التعليق';

  @override
  String get tdtDeleteComment => 'حذف التعليق';

  @override
  String get tdtCommentEmpty => 'اكتب شيئًا أولًا.';

  @override
  String tdtCommentTooLong(int count, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أطول من الحد بـ $count حرف',
      many: 'أطول من الحد بـ $count حرفًا',
      few: 'أطول من الحد بـ $count أحرف',
      two: 'أطول من الحد بحرفين',
      one: 'أطول من الحد بحرف واحد',
    );
    return '$_temp0. الحد الأقصى للتعليق $max.';
  }

  @override
  String get tdtSubmit => 'إرسال للمراجعة';

  @override
  String get tdtMarkDone => 'تحديد كمُنجزة';

  @override
  String get tdtPickReviewer => 'من يراجع هذه المهمة؟';

  @override
  String get tdtNoReviewerTitle => 'لا يوجد من يراجعها بعد';

  @override
  String get tdtNoReviewerMessage =>
      'لا أحد يشغل دور المُراجع. اطلب من أحد المشرفين إسناده.';

  @override
  String get tdtRejectTitle => 'رفض المهمة';

  @override
  String get tdtRejectReasonLabel => 'ما الذي يجب تعديله؟';

  @override
  String get tdtRejectFailed =>
      'لم تُرفض المهمة. تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String get tdtUndoExpired => 'فات وقت التراجع عن هذه الموافقة.';

  @override
  String get tdtDeletedTitle => 'حُذفت هذه المهمة';

  @override
  String get tdtDeletedMessage => 'لم تعد موجودة في مساحة العمل.';

  @override
  String get tdtDeletedUnseenMessage =>
      'إن كنت تتوقع رؤيتها، فاسأل أحد المشرفين إن كان وصولك لا يزال قائمًا.';

  @override
  String get tdtBackToTasks => 'العودة إلى المهام';

  @override
  String get tdtNoAccessTitle => 'لم يعد لديك وصول';

  @override
  String get tdtNoAccessMessage => 'لست عضوًا في مساحة عمل هذه المهمة.';

  @override
  String get tdtLoadError =>
      'تعذّر تحميل المهمة. تحقق من الاتصال ثم أعد المحاولة.';

  @override
  String get stgAccount => 'الحساب';

  @override
  String get stgProfile => 'الملف الشخصي';

  @override
  String get stgAppIcon => 'أيقونة التطبيق';

  @override
  String get stgAppIconNote => 'الأيقونة على الشاشة الرئيسية.';

  @override
  String get stgAppIconConfirmTitle => 'تغيير أيقونة التطبيق؟';

  @override
  String get stgAppIconConfirmMessage =>
      'يُغلق TeamTasks لتغيير أيقونته. افتحه مجددًا من الشاشة الرئيسية.';

  @override
  String get stgAppIconConfirm => 'تغيير الأيقونة';

  @override
  String get stgAppIconFailed => 'تعذّر تغيير الأيقونة. حاول مرة أخرى.';

  @override
  String get stgOffline => 'دون اتصال';

  @override
  String get stgOfflineNote =>
      'يبقى ما فتحته محفوظًا على هذا الجهاز، فيمكنك قراءته وتعديله دون اتصال. تُرسل التغييرات عند عودة الاتصال.';

  @override
  String get stgAbout => 'حول التطبيق';

  @override
  String get stgVersion => 'الإصدار';

  @override
  String get stgLicences => 'تراخيص البرمجيات المفتوحة';

  @override
  String get stgGallery => 'معرض التصميم';

  @override
  String get stgUnsyncedTitle => 'بعض التغييرات لم تُرسل بعد';

  @override
  String get stgUnsyncedMessage =>
      'لم تصل إلى الخادم. إذا سجّلت الخروج الآن فستضيع. أعد الاتصال أولًا للاحتفاظ بها.';

  @override
  String get stgSignOutAnyway => 'الخروج على أي حال';

  @override
  String get stgNameLabel => 'الاسم المعروض';

  @override
  String stgTooLong(int max) {
    return 'استخدم $max حرفًا أو أقل.';
  }

  @override
  String get stgPictureLabel => 'رابط الصورة';

  @override
  String get stgPictureHelper =>
      'عنوان صورة على الويب. تظهر الأحرف الأولى من اسمك إن لم توجد صورة.';

  @override
  String get stgDobPlaceholder => 'غير محدد';

  @override
  String get stgEmailNote => 'لا يمكن تغيير بريدك الإلكتروني من هنا.';

  @override
  String get stgSave => 'حفظ';

  @override
  String get stgProfileLoadError =>
      'لم يُحمَّل ملفك الشخصي. تحقق من اتصالك ثم أعد المحاولة.';

  @override
  String get stgCurrentPassword => 'كلمة المرور الحالية';

  @override
  String get stgNewPassword => 'كلمة المرور الجديدة';

  @override
  String get stgPasswordRule =>
      '6 أحرف على الأقل. المزج بين الحروف والأرقام يجعلها أقوى.';

  @override
  String get stgNoPasswordTitle => 'لا توجد كلمة مرور لهذا الحساب';

  @override
  String get stgNoPasswordMessage =>
      'أنت تسجّل الدخول بطريقة أخرى، فلا يوجد ما يمكن تغييره هنا.';

  @override
  String get stgNoPasswordDelete =>
      'يُؤكَّد حذف الحساب بكلمة مروره. هذا الحساب يسجّل الدخول بطريقة أخرى، فلا يمكن حذفه من هنا.';

  @override
  String get stgDeleteIntro => 'هذا الحذف نهائي، ولا يمكن لأحد استعادة الحساب.';

  @override
  String get stgDeleteGoneTitle => 'ما الذي يُحذف';

  @override
  String get stgDeleteGoneProfile => 'اسمك وصورتك وتاريخ ميلادك وبيانات دخولك';

  @override
  String get stgDeleteGoneMemberships => 'عضويتك في كل مساحات العمل';

  @override
  String get stgDeleteGoneInbox => 'إشعاراتك والدعوات المرسلة إليك';

  @override
  String get stgDeleteStaysTitle => 'ما الذي يبقى';

  @override
  String get stgDeleteStaysTasks =>
      'تبقى مهامك في مساحات عملها باسم «عضو سابق»';

  @override
  String get stgDeleteStaysComments => 'تبقى تعليقاتك بالاسم الذي كتبتها به';

  @override
  String get stgBlockedTitle => 'سلّم هذه المساحات أولًا';

  @override
  String get stgBlockedMessage =>
      'يمكن حذف حسابك بعد ألا تكون مديرًا هنا. عيّن شخصًا آخر مديرًا واطلب منه إزالتك، أو احذف مساحة العمل.';

  @override
  String get stgBlockedOnlyAdmin => 'أنت المدير الوحيد';

  @override
  String get stgBlockedAdmin => 'أنت مدير';

  @override
  String get stgCheckAgain => 'تحقق مجددًا';

  @override
  String get stgDeleteConfirmTitle => 'أكّد هويتك';

  @override
  String get stgDeleteWord => 'حذف';

  @override
  String get tfmNewTask => 'مهمة جديدة';

  @override
  String get tfmTitleLabel => 'العنوان';

  @override
  String get tfmTitleHint => 'ما المطلوب إنجازه؟';

  @override
  String get tfmTitleEmpty => 'اكتب عنوانًا للمهمة';

  @override
  String tfmTitleTooLong(int max) {
    return 'اجعل العنوان في حدود $max حرف';
  }

  @override
  String get tfmDescriptionLabel => 'الوصف';

  @override
  String tfmDescriptionTooLong(int max) {
    return 'اجعل الوصف في حدود $max حرف';
  }

  @override
  String get tfmAssigneeLabel => 'المكلَّف';

  @override
  String get tfmAssigneeMissing => 'اختر من ينجز هذه المهمة';

  @override
  String get tfmAssigneeReviewHelper =>
      'هذه المهمة قيد المراجعة، لذا يظهر هنا المراجع.';

  @override
  String get tfmMe => 'أنا';

  @override
  String get tfmDueLabel => 'موعد الاستحقاق';

  @override
  String get tfmPriorityLabel => 'الأولوية';

  @override
  String tfmFieldValue(String field, String value) {
    return '$field: $value';
  }

  @override
  String get tfmCreate => 'إنشاء';

  @override
  String get tfmMoreOptions => 'خيارات أكثر';

  @override
  String get tfmOpen => 'فتح';

  @override
  String get tfmSave => 'حفظ';

  @override
  String get tfmSavedOffline => 'حُفظت، وستُزامَن عند عودة الاتصال';

  @override
  String get tfmChecklistLabel => 'قائمة الخطوات';

  @override
  String get tfmStepAdd => 'أضف خطوة';

  @override
  String get tfmStepAddAction => 'إضافة الخطوة';

  @override
  String tfmStepLabel(int number) {
    return 'الخطوة $number';
  }

  @override
  String get tfmStepDone => 'منجزة';

  @override
  String get tfmStepEmpty => 'اكتب هذه الخطوة أو احذفها';

  @override
  String tfmStepTooLong(int max) {
    return 'اجعل الخطوة في حدود $max حرف';
  }

  @override
  String tfmStepCount(int count, int max) {
    return '$count من $max خطوة';
  }

  @override
  String tfmStepLimit(int max) {
    return 'تتسع القائمة لـ $max خطوة. احذف خطوة لتضيف أخرى.';
  }

  @override
  String tfmStepOptions(int number) {
    return 'خيارات الخطوة $number';
  }

  @override
  String tfmStepReorder(int number) {
    return 'اسحب لترتيب الخطوة $number';
  }

  @override
  String get tfmStepMoveUp => 'نقل لأعلى';

  @override
  String get tfmStepMoveDown => 'نقل لأسفل';

  @override
  String get tfmStepDelete => 'حذف الخطوة';

  @override
  String get tfmGoBack => 'رجوع';

  @override
  String get tfmGoneMessage => 'حُذفت، أو لم يعد بإمكانك الوصول إليها.';

  @override
  String get tfmReadOnlyTitle => 'لا يمكنك تعديل هذه المهمة';

  @override
  String get tfmReadOnlyMessage =>
      'دورك في مساحة العمل هذه لا يسمح بذلك. يمكن لمدير المساحة تغييره.';

  @override
  String get tfmCannotAddTitle => 'لا يمكنك إضافة مهام هنا';

  @override
  String get tfmNoWorkspaceTitle => 'لا توجد مساحة عمل بعد';

  @override
  String get tfmNoWorkspaceMessage =>
      'تُضاف المهام داخل مساحة عمل. أنشئ واحدة أو انضم إليها أولًا.';

  @override
  String get tfmLoadError => 'تعذّر تحميل النموذج';

  @override
  String get tfmUpdatedElsewhere => 'حدّث شخص آخر هذه المهمة';

  @override
  String get tfmDiscardMessage => 'لن يُحفظ ما غيّرته.';

  @override
  String get tfmDiscard => 'تجاهل';

  @override
  String get tfmKeepEditing => 'متابعة التعديل';

  @override
  String inbUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصر غير مقروء',
      many: '$count عنصرًا غير مقروء',
      few: '$count عناصر غير مقروءة',
      two: 'عنصران غير مقروءين',
      one: 'عنصر واحد غير مقروء',
      zero: 'اطّلعت على كل شيء',
    );
    return '$_temp0';
  }

  @override
  String get inbInvitations => 'الدعوات';

  @override
  String get inbEarlier => 'سابقًا';

  @override
  String inbInvitedAs(String name, String role) {
    return 'دعوة من $name بدور $role';
  }

  @override
  String inbInvitedBy(String name) {
    return 'دعوة من $name';
  }

  @override
  String get inbJoin => 'انضمام';

  @override
  String inbJoinSpoken(String workspace) {
    return 'الانضمام إلى $workspace';
  }

  @override
  String inbDeclineSpoken(String workspace) {
    return 'رفض الدعوة إلى $workspace';
  }

  @override
  String inbJoined(String workspace) {
    return 'انضممت إلى $workspace';
  }

  @override
  String get inbOpen => 'فتح';

  @override
  String get inbInvalid => 'هذه الدعوة لم تعد صالحة';

  @override
  String get inbRemove => 'إزالة';

  @override
  String inbRemoveSpoken(String name) {
    return 'إزالة الدعوة المرسلة من $name';
  }

  @override
  String get inbRemoved => 'أُزيلت الدعوة';

  @override
  String get inbRemoveError => 'لم تُزَل الدعوة';

  @override
  String get inbWorkspaceError => 'لم تُحمَّل مساحة العمل';

  @override
  String get inbUnread => 'غير مقروء';

  @override
  String get inbMarkRead => 'تحديد كمقروء';

  @override
  String get inbNow => 'الآن';

  @override
  String inbMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دقيقة',
      many: '$count دقيقة',
      few: '$count دقائق',
      two: 'دقيقتان',
      one: 'دقيقة',
    );
    return '$_temp0';
  }

  @override
  String inbHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ساعة',
      many: '$count ساعة',
      few: '$count ساعات',
      two: 'ساعتان',
      one: 'ساعة',
    );
    return '$_temp0';
  }

  @override
  String inbDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يومًا',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم',
    );
    return '$_temp0';
  }

  @override
  String get inbError =>
      'لم تُحمَّل الدعوات والتنبيهات. تحقّق من اتصالك ثم أعد المحاولة.';

  @override
  String get inbInvitationsError => 'لم تُحمَّل الدعوات';

  @override
  String get inbNotificationsError => 'لم تُحمَّل التنبيهات';

  @override
  String get inbEmpty => 'لا جديد';

  @override
  String get inbEmptyMessage => 'تظهر هنا الدعوات ومستجدات مهامك.';

  @override
  String inbLatest(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يُعرض أحدث $count تنبيه',
      many: 'يُعرض أحدث $count تنبيهًا',
      few: 'تُعرض أحدث $count تنبيهات',
    );
    return '$_temp0';
  }

  @override
  String wspSwitchSemantics(String name) {
    return 'مساحة العمل: $name. تبديل المساحة';
  }

  @override
  String wspSwitchedTo(String name) {
    return 'انتقلت إلى $name';
  }

  @override
  String get wspCreateRow => 'إنشاء مساحة عمل';

  @override
  String get wspMembers => 'الأعضاء';

  @override
  String get wspMyOpenTasks => 'مهامي المفتوحة';

  @override
  String get wspDone => 'المنجزة';

  @override
  String wspMembersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عضو',
      many: '$count عضوًا',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
      zero: 'لا أعضاء',
    );
    return '$_temp0';
  }

  @override
  String wspOpenTasksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لديك $count مهمة مفتوحة',
      many: 'لديك $count مهمة مفتوحة',
      few: 'لديك $count مهام مفتوحة',
      two: 'لديك مهمتان مفتوحتان',
      one: 'لديك مهمة مفتوحة واحدة',
      zero: 'لا مهام مفتوحة لديك',
    );
    return '$_temp0';
  }

  @override
  String wspDoneCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة منجزة',
      many: '$count مهمة منجزة',
      few: '$count مهام منجزة',
      two: 'مهمتان منجزتان',
      one: 'مهمة منجزة واحدة',
      zero: 'لا مهام منجزة',
    );
    return '$_temp0';
  }

  @override
  String wspDoneCountMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أكثر من $count مهمة منجزة',
      many: 'أكثر من $count مهمة منجزة',
      few: 'أكثر من $count مهام منجزة',
    );
    return '$_temp0';
  }

  @override
  String get wspNoRole => 'بلا دور';

  @override
  String get wspShowMore => 'عرض المزيد';

  @override
  String get wspShowLess => 'عرض أقل';

  @override
  String get wspRolesPermissions => 'الأدوار والصلاحيات';

  @override
  String get wspDetailsError => 'لم تُحمَّل بيانات الأعضاء والصلاحيات.';

  @override
  String get wspRefreshError =>
      'تعذّر التحديث. تحقّق من الاتصال وأعد المحاولة.';

  @override
  String get wspLeave => 'مغادرة مساحة العمل';

  @override
  String wspLeaveTitle(String name) {
    return 'مغادرة «$name»؟';
  }

  @override
  String get wspLeaveMessage =>
      'لن تصل بعدها إلى مهامها وأعضائها، ولن تعود إليها إلا بدعوة جديدة.';

  @override
  String get wspLeaveConfirm => 'مغادرة';

  @override
  String wspDeleteTitle(String name) {
    return 'حذف «$name»؟';
  }

  @override
  String get wspDeleteMessage =>
      'ستُحذف مهامها ويُزال جميع أعضائها، لدى الجميع. لا يمكن التراجع عن ذلك.';

  @override
  String get wspDeleteConfirm => 'حذف';

  @override
  String get wspNewTitle => 'مساحة عمل جديدة';

  @override
  String get wspCreate => 'إنشاء';

  @override
  String get wspSave => 'حفظ';

  @override
  String get wspNameRequired => 'أدخل اسمًا';

  @override
  String wspTooLong(int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'استخدم $max حرف أو أقل',
      many: 'استخدم $max حرفًا أو أقل',
      few: 'استخدم $max أحرف أو أقل',
    );
    return '$_temp0';
  }

  @override
  String get wspDiscardMessage => 'لن يُحفظ ما غيّرته.';

  @override
  String get wspDiscard => 'تجاهل';

  @override
  String get wspKeepEditing => 'متابعة التعديل';

  @override
  String get wspGoneTitle => 'لم تعد مساحة العمل هذه موجودة';

  @override
  String get wspGoneMessage => 'حُذفت، أو لم تعد عضوًا فيها.';

  @override
  String get wspGoToWorkspace => 'الانتقال إلى مساحة عملي';

  @override
  String get wspReadOnlyTitle => 'لا يمكنك تعديل مساحة العمل هذه';

  @override
  String get wspReadOnlyMessage =>
      'دورك لا يسمح بذلك. يمكن لمدير المساحة تغييره.';

  @override
  String get wspLoadError =>
      'لم تُحمَّل مساحة العمل. تحقّق من الاتصال وأعد المحاولة.';

  @override
  String get wspColorCurrent => 'اللون الحالي';

  @override
  String get wspColorBlue => 'أزرق';

  @override
  String get wspColorIndigo => 'نيلي';

  @override
  String get wspColorPurple => 'بنفسجي';

  @override
  String get wspColorRose => 'وردي';

  @override
  String get wspColorBrown => 'بني';

  @override
  String get wspColorAmber => 'كهرماني';

  @override
  String get wspColorOlive => 'زيتوني';

  @override
  String get wspColorGreen => 'أخضر';

  @override
  String get wspColorTeal => 'أزرق مخضر';

  @override
  String get wspColorSlate => 'رمادي مزرق';

  @override
  String get onbPromise =>
      'وزّع المهام على فريقك، وتابعها حتى الاعتماد، واعرف ما ينتظرك.';

  @override
  String onbSwitchLanguage(String language) {
    return 'تغيير اللغة إلى $language';
  }

  @override
  String get onbNameRequired => 'أدخل اسمك.';

  @override
  String get onbEmailRequired => 'أدخل بريدك الإلكتروني.';

  @override
  String get onbPasswordRequired => 'أدخل كلمة المرور.';

  @override
  String get onbNewPasswordRequired => 'اختر كلمة مرور.';

  @override
  String get onbPasswordRule => '6 أحرف على الأقل، وكلما طالت كانت أقوى.';

  @override
  String onbResetSentMessage(String email) {
    return 'إذا كان هناك حساب مرتبط بالبريد $email، فسيصله رابط لإعادة تعيين كلمة المرور.';
  }

  @override
  String get onbResendLink => 'إعادة إرسال الرابط';

  @override
  String onbResendIn(String time) {
    return 'يمكنك إعادة الإرسال بعد $time.';
  }

  @override
  String get onbResentNotice => 'أُعيد إرسال الطلب.';

  @override
  String get onbUseOtherEmail => 'استخدام بريد آخر';

  @override
  String onbVerifyMessage(String email) {
    return 'أرسلنا رابطًا إلى $email. افتحه لتأكيد هذا البريد.';
  }

  @override
  String get onbVerifyAuto => 'ستتابع هذه الصفحة تلقائيًا بعد التأكيد.';

  @override
  String get onbVerifyContinue => 'أكّدته، متابعة';

  @override
  String get onbVerifySpam =>
      'لم تصلك الرسالة؟ ابحث في مجلد الرسائل غير المرغوب فيها.';

  @override
  String get onbUseOtherAccount => 'استخدام حساب آخر';

  @override
  String onbWelcomeName(String name) {
    return 'أهلًا، $name';
  }

  @override
  String get onbWelcome => 'أهلًا بك';

  @override
  String get onbStartMessage =>
      'أنشئ مساحة عمل لفريقك، أو انضم إلى واحدة عندما تُدعى إليها.';

  @override
  String get onbStartInvitedMessage =>
      'انضم إلى مساحة عمل دُعيت إليها، أو أنشئ مساحتك.';

  @override
  String get onbInvitations => 'الدعوات';

  @override
  String get onbInvitationsError => 'لم تُحمَّل دعواتك.';

  @override
  String onbInvitedBy(String name) {
    return 'دعوة من $name';
  }

  @override
  String onbInvitedRole(String role) {
    return 'الدور: $role';
  }

  @override
  String get onbJoin => 'انضمام';

  @override
  String onbJoinNamed(String workspace) {
    return 'الانضمام إلى $workspace';
  }

  @override
  String get onbDecline => 'رفض';

  @override
  String onbDeclineNamed(String workspace) {
    return 'رفض الدعوة إلى $workspace';
  }

  @override
  String get onbCreateWorkspace => 'إنشاء مساحة';

  @override
  String get onbWorkspaceGone => 'لم تعد مساحة العمل هذه موجودة.';

  @override
  String get onbWorkspaceUnknown => 'مساحة عمل';

  @override
  String get pplMembersTitle => 'الأعضاء';

  @override
  String pplPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخص',
      many: '$count شخصًا',
      few: '$count أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
      zero: 'لا أحد',
    );
    return '$_temp0';
  }

  @override
  String pplPeopleIn(String workspace, String people) {
    return '$people في $workspace';
  }

  @override
  String get pplSearch => 'ابحث بالاسم أو البريد الإلكتروني';

  @override
  String get pplYou => 'أنت';

  @override
  String get pplNoMatch => 'لا أحد يطابق البحث';

  @override
  String get pplNoMatchHint => 'جرّب اسمًا آخر، أو اعرض الجميع.';

  @override
  String get pplShowEveryone => 'عرض الجميع';

  @override
  String pplActionsFor(String name) {
    return 'إجراءات $name';
  }

  @override
  String get pplChangeRole => 'تغيير الدور';

  @override
  String pplRoleFor(String name) {
    return 'دور $name';
  }

  @override
  String get pplRemove => 'إزالة من مساحة العمل';

  @override
  String pplRemoveTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String pplRemoveMessage(String workspace) {
    return 'لن يتمكن هذا العضو من الوصول إلى $workspace بعد الآن. تبقى المهام التي عمل عليها.';
  }

  @override
  String get pplRemoveConfirm => 'إزالة';

  @override
  String get pplInvite => 'دعوة';

  @override
  String get pplInviteTitle => 'دعوة شخص';

  @override
  String get pplRole => 'الدور';

  @override
  String get pplRoleHint => 'اختر دورًا';

  @override
  String get pplRolesLimited => 'تظهر هنا فقط الأدوار التي تملك كل أذوناتها.';

  @override
  String pplInviteSent(String email) {
    return 'أُرسلت الدعوة إلى $email';
  }

  @override
  String get pplErrEmailEmpty => 'أدخل بريدًا إلكترونيًا.';

  @override
  String get pplErrEmailInvalid => 'هذا البريد الإلكتروني غير مكتمل.';

  @override
  String get pplErrSelf => 'هذا بريدك أنت.';

  @override
  String get pplErrMember => 'هذا الشخص عضو بالفعل.';

  @override
  String get pplErrInvited => 'لدى هذا الشخص دعوة لم يرد عليها بعد.';

  @override
  String get pplErrNoAccount =>
      'لا يوجد حساب في TeamTasks بهذا البريد. اطلب من صاحبه إنشاء حساب ثم ادعه.';

  @override
  String get pplErrRole => 'اختر دورًا.';

  @override
  String get pplPendingTitle => 'دعوات بانتظار الرد';

  @override
  String get pplPendingError => 'تعذّر تحميل الدعوات';

  @override
  String pplPendingLine(String role, String when) {
    return '$role · $when';
  }

  @override
  String get pplRevoke => 'سحب';

  @override
  String pplRevokeFor(String email) {
    return 'سحب دعوة $email';
  }

  @override
  String get pplRevokeTitle => 'سحب هذه الدعوة؟';

  @override
  String pplRevokeMessage(String email) {
    return 'لن يتمكن $email من الانضمام بها. يمكنك إرسال دعوة جديدة لاحقًا.';
  }

  @override
  String get pplLoadError => 'تعذّر تحميل مساحة العمل';

  @override
  String get pplRolesTitle => 'الأدوار والأذونات';

  @override
  String get pplRolesSection => 'الأدوار';

  @override
  String get pplNoRoles => 'لا توجد أدوار بعد';

  @override
  String get pplNoRolesHint => 'يحدد الدور ما يمكن للشخص فعله ومن يراجع عمله.';

  @override
  String get pplChainTitle => 'من يراجع عمل من';

  @override
  String pplChainLink(String role, String manager) {
    return '$role يتبع $manager';
  }

  @override
  String pplChainTop(String role) {
    return '$role ينهي العمل مباشرة';
  }

  @override
  String pplReportsTo(String role) {
    return 'يتبع $role';
  }

  @override
  String get pplCompletesDirectly => 'ينهي العمل مباشرة';

  @override
  String pplRoleSummary(String people, String line) {
    return '$people · $line';
  }

  @override
  String get pplYourRole => 'دورك';

  @override
  String get pplReportsToLabel => 'يتبع';

  @override
  String get pplReportsToNone => 'لا أحد: ينهي العمل مباشرة';

  @override
  String get pplReportsToHelp => 'هذا الدور يراجع أعمالهم المنجزة.';

  @override
  String get pplRoleName => 'اسم الدور';

  @override
  String get pplNameEmpty => 'أدخل اسمًا.';

  @override
  String get pplNameTaken => 'يوجد دور آخر بهذا الاسم.';

  @override
  String pplCycle(String role, String manager) {
    return '$manager يتبع $role بالفعل، لذلك لا يمكن أن يتبع $role دور $manager.';
  }

  @override
  String get pplCycleSave =>
      'بعض الأدوار يتبع بعضها بعضًا في حلقة. غيّر الجهة التي يتبعها أحدها ثم احفظ.';

  @override
  String get pplAddRole => 'إضافة دور';

  @override
  String get pplAddRoleHint => 'مثال: مصمم';

  @override
  String get pplDeleteRole => 'حذف الدور';

  @override
  String pplDeleteTitle(String role) {
    return 'حذف $role؟';
  }

  @override
  String get pplDeleteMessage =>
      'الأدوار التي تتبعه ستنهي العمل مباشرة. يُحذف الدور عند الحفظ.';

  @override
  String pplDeleteMembers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شخص لديهم هذا الدور. أعطهم دورًا آخر أولًا.',
      many: '$count شخصًا لديهم هذا الدور. أعطهم دورًا آخر أولًا.',
      few: '$count أشخاص لديهم هذا الدور. أعطهم دورًا آخر أولًا.',
      two: 'شخصان لديهما هذا الدور. أعطهما دورًا آخر أولًا.',
      one: 'شخص واحد لديه هذا الدور. أعطه دورًا آخر أولًا.',
    );
    return '$_temp0';
  }

  @override
  String pplDeleteInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعوة معلقة بهذا الدور. اسحبها أولًا.',
      many: '$count دعوة معلقة بهذا الدور. اسحبها أولًا.',
      few: '$count دعوات معلقة بهذا الدور. اسحبها أولًا.',
      two: 'دعوتان معلقتان بهذا الدور. اسحبهما أولًا.',
      one: 'دعوة واحدة معلقة بهذا الدور. اسحبها أولًا.',
    );
    return '$_temp0';
  }

  @override
  String get pplUnsaved => 'تغييرات غير محفوظة';

  @override
  String get pplSave => 'حفظ';

  @override
  String get pplDiscard => 'تجاهل';

  @override
  String get pplDiscardMessage => 'تعود كل الأدوار إلى آخر ما حُفظ.';

  @override
  String get pplKeepEditing => 'متابعة التعديل';

  @override
  String pplConflict(String roles) {
    return 'غيّر شخص آخر أيضًا: $roles. تبقى نسختك حتى تحفظ أو تتجاهل.';
  }

  @override
  String pplConflictDeleted(String roles) {
    return 'حذف شخص آخر: $roles، فلم تعد تعديلاتك عليه قائمة.';
  }

  @override
  String get pplLockOwn => 'هذا دورك أنت. تغيير أذوناته متاح لشخص آخر فقط.';

  @override
  String get pplLockNotHeld => 'لا تملك هذا الإذن، لذلك لا يمكنك تغييره لغيرك.';

  @override
  String get pplLockAdmin =>
      'لدور المدير هذا أذونات لا تملكها، لذلك لا يمكنك تقييده.';

  @override
  String get pplReadOnly => 'يمكنك الاطلاع على الأدوار دون تغييرها.';

  @override
  String get pplAllowed => 'مسموح';

  @override
  String get pplNotAllowed => 'غير مسموح';

  @override
  String get pplPermissions => 'الأذونات';

  @override
  String get pplMatrixNote =>
      'يشير القفل إلى ما لا يمكنك تغييره: دورك أنت، والأذونات التي لا تملكها.';

  @override
  String pplCellOn(String role, String permission) {
    return '$role: $permission، مفعّل';
  }

  @override
  String pplCellOff(String role, String permission) {
    return '$role: $permission، غير مفعّل';
  }

  @override
  String get pplPermWorkspaceEdit => 'تعديل بيانات مساحة العمل';

  @override
  String get pplPermWorkspaceEditDesc => 'يمكنه تغيير الاسم والوصف واللون.';

  @override
  String get pplPermWorkspaceDelete => 'حذف مساحة العمل';

  @override
  String get pplPermWorkspaceDeleteDesc =>
      'يمكنه حذف مساحة العمل بكل ما فيها. هذا الإذن يجعل الدور دور مدير.';

  @override
  String get pplPermTasksAdd => 'إنشاء المهام';

  @override
  String get pplPermTasksAddDesc =>
      'يمكنه إنشاء المهام وإسنادها إلى من يتبعونه.';

  @override
  String get pplPermTasksEdit => 'تعديل المهام';

  @override
  String get pplPermTasksEditDesc =>
      'يمكنه تغيير أي مهمة: عنوانها وتفاصيلها وموعدها والمسؤول عنها.';

  @override
  String get pplPermTasksDelete => 'حذف المهام';

  @override
  String get pplPermTasksDeleteDesc => 'يمكنه حذف أي مهمة لدى الجميع.';

  @override
  String get pplPermRolesAdd => 'إضافة أدوار';

  @override
  String get pplPermRolesAddDesc => 'يمكنه إنشاء أدوار بأذونات يملكها هو.';

  @override
  String get pplPermRolesEdit => 'تعديل الأدوار';

  @override
  String get pplPermRolesEditDesc =>
      'يمكنه إعادة تسمية الأدوار وتغيير أذوناتها وتحديد من يتبع من.';

  @override
  String get pplPermRolesDelete => 'حذف الأدوار';

  @override
  String get pplPermRolesDeleteDesc => 'يمكنه حذف الأدوار التي لا يحملها أحد.';

  @override
  String get pplPermPeopleAdd => 'دعوة الأشخاص';

  @override
  String get pplPermPeopleAddDesc => 'يمكنه دعوة الأشخاص وسحب الدعوات.';

  @override
  String get pplPermPeopleEdit => 'تغيير أدوار الأشخاص';

  @override
  String get pplPermPeopleEditDesc =>
      'يمكنه إعطاء الأعضاء الآخرين دورًا مختلفًا.';

  @override
  String get pplPermPeopleDelete => 'إزالة الأشخاص';

  @override
  String get pplPermPeopleDeleteDesc =>
      'يمكنه إزالة الأعضاء الآخرين من مساحة العمل.';

  @override
  String get tdtPriority => 'الأولوية';

  @override
  String tdtMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count دقيقة',
      many: 'منذ $count دقيقة',
      few: 'منذ $count دقائق',
      two: 'منذ دقيقتين',
      one: 'منذ دقيقة',
    );
    return '$_temp0';
  }

  @override
  String tdtHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count ساعة',
      many: 'منذ $count ساعة',
      few: 'منذ $count ساعات',
      two: 'منذ ساعتين',
      one: 'منذ ساعة',
    );
    return '$_temp0';
  }

  @override
  String tdtDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'منذ $count يوم',
      many: 'منذ $count يومًا',
      few: 'منذ $count أيام',
      two: 'منذ يومين',
      one: 'منذ يوم',
    );
    return '$_temp0';
  }

  @override
  String stgDeleteTypeWord(String word) {
    return 'اكتب «$word» للتأكيد';
  }

  @override
  String get polBCompletedReadOnly =>
      'المهمة مكتملة، والمهمة المكتملة متاحة للقراءة والتعليق فقط.';

  @override
  String polCInvitation(String workspace, String person, String role) {
    return 'دعوة إلى $workspace من $person بدور $role';
  }

  @override
  String polCInvitationPlain(String workspace, String person) {
    return 'دعوة إلى $workspace من $person';
  }

  @override
  String polCDeleteNeeds(String word) {
    return 'لحذف الحساب، أدخل كلمة مرورك واكتب $word.';
  }

  @override
  String get polCDeleteBlocked => 'غير متاح ما دمت مديرًا في مساحة عمل.';

  @override
  String polCCellLocked(String cell, String reason) {
    return '$cell، مقفل. $reason';
  }

  @override
  String polBStep(String title, int index, int total) {
    return '$title، الخطوة $index من $total';
  }

  @override
  String polBStepDone(String title, int index, int total) {
    return '$title، الخطوة $index من $total، تمت';
  }

  @override
  String polBSection(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة',
      many: '$count مهمة',
      few: '$count مهام',
      two: 'مهمتان',
      one: 'مهمة واحدة',
      zero: 'لا مهام',
    );
    return '$title، $_temp0';
  }

  @override
  String polDCountAtLeast(int count) {
    return '$count أو أكثر';
  }
}
