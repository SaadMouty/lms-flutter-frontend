import 'package:flutter/material.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/add_course_view.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/course_details_view.dart';
import 'package:teachercourse/screens/home_screen.dart';
import 'package:teachercourse/screens/log_in_screen.dart';
import 'package:teachercourse/screens/sign_up_screen.dart';

void main() {
  runApp(const Test());
}

class Test extends StatelessWidget {
  const Test({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      routes: {
        LoginScreen.id: (context) => LoginScreen(),
        SignUpScreen.id: (context) => SignUpScreen(),
        HomeScreen.id: (context) => HomeScreen(),
        AddCourseView.id: (context) => AddCourseView(),
        CourseDetailsView.id: (context) => CourseDetailsView(),
      },
      initialRoute: LoginScreen.id,
    );
  }
}
