/// Body for PUT /teacher/courses/{id}, built from a course map as the API returns it (same as the website's toCourseInput).
Map<String, dynamic>? videoInput(Map<String, dynamic>? v) {
  if (v == null) return null;
  return v['source'] == 'upload' ? {'source': 'upload', 'fileKey': v['fileKey']} : {'source': v['source'], 'url': v['url']};
}

Map<String, dynamic> courseInput(Map<String, dynamic> c, {String? feeDisplay, bool keepFee = true}) {
  String? orNull(dynamic s) => (s == null || '$s'.isEmpty) ? null : '$s';
  return {
    'title': c['title'],
    'subject': c['subject'],
    'language': c['language'],
    'description': c['description'],
    'durationText': orNull(c['durationText']),
    'feeDisplay': orNull(keepFee && feeDisplay == null ? c['feeDisplay'] : feeDisplay),
    'thumbnailKey': orNull(c['thumbnailKey']),
    'demoVideo1': videoInput(c['demoVideo1'] as Map<String, dynamic>?),
    'demoVideo2': videoInput(c['demoVideo2'] as Map<String, dynamic>?),
  };
}
