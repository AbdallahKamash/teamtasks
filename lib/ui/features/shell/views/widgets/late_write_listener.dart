import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:teamtasks/data/services/data_errors.dart';
import 'package:teamtasks/data/services/late_write_errors.dart';
import 'package:teamtasks/l10n/l10n_ext.dart';
import 'package:teamtasks/ui/core/design_system/components/tt_snackbar.dart';

/// Tells the user about changes the server refused after the app had already
/// shown them as done.
///
/// Sits around the whole app, not inside the shell: signing out reports the
/// changes it had to discard when the shell is already gone.
class LateWriteListener extends StatefulWidget {
  const LateWriteListener({super.key, required this.child});

  final Widget child;

  @override
  State<LateWriteListener> createState() => _LateWriteListenerState();
}

class _LateWriteListenerState extends State<LateWriteListener> {
  late final StreamSubscription<LateWriteError> _errors;

  @override
  void initState() {
    super.initState();
    _errors = LateWriteErrors.stream.listen(_report);
  }

  @override
  void dispose() {
    unawaited(_errors.cancel());
    super.dispose();
  }

  void _report(LateWriteError error) {
    if (!mounted) return;
    final l10n = context.l10n;
    TTSnackbar.showGlobal(
      error.error is UnsyncedChangesDiscardedException
          ? l10n.acctUnsyncedDiscardedMessage
          : l10n.shellLateWriteError,
      tone: TTSnackTone.error,
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
