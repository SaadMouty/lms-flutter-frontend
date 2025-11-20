import 'package:flutter/material.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/add_course_view.dart';
import 'package:teachercourse/constants.dart';

class NewTaskButton extends StatelessWidget {
  const NewTaskButton({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: () {
          Navigator.pushNamed(context, AddCourseView.id);
        },
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 25, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
          ),
        ),
        child: const Text(
          'New Task',
          style: TextStyle(fontSize: 18, color: kPrimaryColor),
        ),
      ),
    );
  }
}
