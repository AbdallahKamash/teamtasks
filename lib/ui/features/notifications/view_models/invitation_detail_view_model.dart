import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:teamtasks/auth/auth_errors.dart';
import 'package:teamtasks/components/app_toast.dart';
import 'package:teamtasks/data/providers/auth_providers.dart';
import 'package:teamtasks/data/providers/repository_providers.dart';
import 'package:teamtasks/models/pending_assignment_model.dart';

part 'invitation_detail_view_model.g.dart';

@riverpod
class InvitationDetailViewModel extends _$InvitationDetailViewModel {
  @override
  bool build(String assignmentId) => false;

  Future<bool> accept(PendingAssignmentModel assignment) async {
    if (state) return false;
    final user = ref.read(authStateProvider).value;
    if (user == null) return false;
    final userData = ref.read(currentUserDataProvider).value;

    state = true;
    try {
      await ref.read(workspaceRepositoryProvider).acceptAssignment(
            assignment,
            user.uid,
            userData?.displayName ?? user.displayName,
            user.email,
            pfp: userData?.pfp ?? user.photoURL,
          );
      Toast.success('تم قبول الدعوة بنجاح');
      return true;
    } catch (e) {
      debugPrint('invitation accept error: $e');
      Toast.error('تعذّر قبول الدعوة', message: describeAuthError(e).message);
      return false;
    } finally {
      if (ref.mounted) state = false;
    }
  }

  Future<bool> reject(String assignmentId) async {
    if (state) return false;
    state = true;
    try {
      await ref.read(workspaceRepositoryProvider).rejectAssignment(assignmentId);
      Toast.info('تم رفض الدعوة');
      return true;
    } catch (e) {
      debugPrint('invitation reject error: $e');
      Toast.error('تعذّر رفض الدعوة', message: describeAuthError(e).message);
      return false;
    } finally {
      if (ref.mounted) state = false;
    }
  }
}
