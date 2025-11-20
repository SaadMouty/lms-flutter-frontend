import 'package:flutter/material.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/courses_view.dart';
import 'package:teachercourse/Features/HomePage/presentation/views/home_view.dart';
import 'package:teachercourse/Features/HomePage/presentation/views/widgets/navigation_bar.dart';
import 'package:teachercourse/Features/ProfilePage/presentation/views/profile_page.dart';
import 'package:teachercourse/constants.dart';


class MainPage extends StatefulWidget {
  const MainPage({Key? key}) : super(key: key);

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    HomeView(),
    CoursesPage(),
    ProfilePage(),
  ];

  void _onNavTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryColor,
      body: _pages[_selectedIndex],
      bottomNavigationBar: GlassyNavBar(
        currentIndex: _selectedIndex,
        onTap: _onNavTapped,
      ),
    );
  }
}
