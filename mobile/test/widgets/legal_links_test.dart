import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:lms_app/core/env.dart';
import 'package:lms_app/l10n/gen/app_localizations.dart';
import 'package:lms_app/widgets/legal_links.dart';

void main() {
  testWidgets('Terms and Privacy links open the website pages', (tester) async {
    final opened = <String>[];
    await tester.pumpWidget(MaterialApp(
      localizationsDelegates: const [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: LegalLinks(open: (u) async => opened.add(u))),
    ));
    await tester.tap(find.text('Terms of Use'));
    await tester.tap(find.text('Privacy Policy'));
    expect(opened, ['${Env.webOrigin}/terms', '${Env.webOrigin}/privacy']);
  });
}
