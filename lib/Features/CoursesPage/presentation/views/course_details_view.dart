import 'package:flutter/material.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/widgets/course_details_body.dart';

class CourseDetailsView extends StatelessWidget {
  const CourseDetailsView({super.key, this.courseId});


  final int? courseId;

  static const String id = 'course_details';

  int? _extractIdFromArgs(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;

    if (args == null) return null;
    if (args is int) return args;
    if (args is String) return int.tryParse(args);

    if (args is Map) {

      final direct = args['id'];
      if (direct is int) return direct;
      if (direct is String) return int.tryParse(direct);

      final course = args['course'];
      if (course is Map) {
        final cid = course['id'];
        if (cid is int) return cid;
        if (cid is String) return int.tryParse(cid);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final idValue = courseId ?? _extractIdFromArgs(context);

    if (idValue == null) {
      return Scaffold(
        appBar: AppBar(title: const Text(' ')),
        body: const Center(child: Text('no id was passed')),
      );
    }

    return CourseDetailsPage(courseId: idValue);
  }
}
