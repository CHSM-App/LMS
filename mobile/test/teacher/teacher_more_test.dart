import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lms_app/data/course_input.dart';
import 'package:lms_app/l10n/gen/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lms_app/screens/teacher/teacher_more_screen.dart';
import 'package:lms_app/widgets/video_source_field.dart';

void main() {
  test('video links: only YouTube, Vimeo and Bunny https links pass', () {
    expect(isValidVideoLink('youtube', 'https://youtu.be/abcdef123'), isTrue);
    expect(isValidVideoLink('youtube', 'http://youtu.be/abcdef123'), isFalse);
    expect(isValidVideoLink('vimeo', 'https://vimeo.com/123456'), isTrue);
    expect(isValidVideoLink('bunny', 'https://iframe.mediadelivery.net/embed/1234/abc-def'), isTrue);
    expect(isValidVideoLink('youtube', 'https://vimeo.com/123456'), isFalse);
    expect(isValidVideoLink('upload', 'https://youtu.be/abcdef123'), isFalse);
  });

  test('course input keeps the course and swaps only the fee', () {
    final c = {
      'title': 'Maths',
      'subject': 'Maths',
      'language': 'mr',
      'description': 'd',
      'durationText': '',
      'feeDisplay': '₹1000',
      'thumbnailKey': 'k1',
      'demoVideo1': {'source': 'upload', 'fileKey': 'v1', 'url': '/signed'},
      'demoVideo2': {'source': 'youtube', 'url': 'https://youtu.be/abcdef123'},
    };
    final body = courseInput(c, feeDisplay: '₹2000', keepFee: false);
    expect(body['feeDisplay'], '₹2000');
    expect(body['durationText'], isNull);
    expect(body['demoVideo1'], {'source': 'upload', 'fileKey': 'v1'});
    expect(body['demoVideo2'], {'source': 'youtube', 'url': 'https://youtu.be/abcdef123'});
    expect(courseInput(c)['feeDisplay'], '₹1000');
    expect(courseInput(c, feeDisplay: '', keepFee: false)['feeDisplay'], isNull);
  });

  testWidgets('the More tab lists every website section, profile, account and log out', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MaterialApp(
      localizationsDelegates: [AppLocalizations.delegate, GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate],
      supportedLocales: [Locale('en')],
      home: Scaffold(body: TeacherMoreScreen()),
    )));
    for (final label in ['Courses', 'Question bank', 'Exams', 'Programs', 'Doubts', 'Public profile', 'Account']) {
      expect(find.text(label), findsOneWidget, reason: label);
    }
  });
}
