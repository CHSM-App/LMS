import '../../data/repositories/teacher_repository.dart';

/// A module of a course, labelled "Subject › Module" like the website's course/module pickers.
typedef ModuleRef = ({int id, String label});

Future<List<ModuleRef>> courseModules(TeacherRepository repo, int courseId) async {
  final tree = await repo.curriculum(courseId);
  return [
    for (final s in ((tree['subjects'] ?? const []) as List).cast<Map<String, dynamic>>())
      for (final m in ((s['modules'] ?? const []) as List).cast<Map<String, dynamic>>()) (id: m['id'] as int, label: '${s['name']} › ${m['name']}'),
  ];
}
