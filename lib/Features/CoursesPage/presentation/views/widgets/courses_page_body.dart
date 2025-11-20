import 'package:flutter/material.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/widgets/my_courses_list_view.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/widgets/new_course_button.dart';
import 'package:teachercourse/constants.dart';


class CoursesPageBody extends StatelessWidget {
  const CoursesPageBody({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 10,
        backgroundColor: kPrimaryColor,
      ),
      backgroundColor: kPrimaryColor,
      body: const Column(
        children: [
          Expanded(
            child: MyCoursesListView(),
          ),

          NewCourseButton(),
        ],
      ),
    );
  }
}
