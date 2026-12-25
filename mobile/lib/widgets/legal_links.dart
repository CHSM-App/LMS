import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/env.dart';
import '../l10n/gen/app_localizations.dart';

Future<void> _openInBrowser(String url) => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

/// "Terms of Use  ·  Privacy Policy": opens the website pages (the API serves them in en/mr/hi).
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key, this.open = _openInBrowser});

  final Future<void> Function(String url) open;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        TextButton(onPressed: () => open('${Env.webOrigin}/terms'), child: Text(l.legalTermsLink)),
        TextButton(onPressed: () => open('${Env.webOrigin}/privacy'), child: Text(l.legalPrivacyLink)),
      ],
    );
  }
}
