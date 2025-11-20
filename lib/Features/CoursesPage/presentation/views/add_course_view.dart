import 'package:flutter/material.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/widgets/add_course_body.dart';

class AddCourseView extends StatelessWidget {
  const AddCourseView({super.key});
  static String id = 'Add Course';

  @override
  Widget build(BuildContext context) {
    return AddCourseBody();
  }
}
