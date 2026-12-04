import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_tokens.g.dart';
import '../l10n/gen/app_localizations.dart';
import '../presentation/providers/student_providers.dart';

/// Asks "Log out?" first, so a stray tap never signs the student out.
Future<void> confirmLogout(BuildContext context, WidgetRef ref) async {
  final l = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      icon: const Icon(Icons.logout_rounded, color: AppTokens.errorText, size: 32),
      title: Text(l.mLogoutTitle, textAlign: TextAlign.center),
      content: Text(l.mLogoutBody, textAlign: TextAlign.center),
      actionsAlignment: MainAxisAlignment.center,
      actions: [
        TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
        FilledButton(style: FilledButton.styleFrom(backgroundColor: AppTokens.error, foregroundColor: AppTokens.textOnError), onPressed: () => Navigator.pop(c, true), child: Text(l.logout)),
      ],
    ),
  );
  if (ok == true) await logoutStudent(ref);
}
