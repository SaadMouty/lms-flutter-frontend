import 'package:flutter/material.dart';
import 'package:teachercourse/Features/CoursesPage/presentation/views/courses_view.dart';
import 'package:teachercourse/Features/HomePage/presentation/views/widgets/card_chart.dart';
import 'package:teachercourse/Features/ProfilePage/presentation/views/profile_page.dart';
import 'package:teachercourse/constants.dart';
import 'package:teachercourse/core/utils/styles.dart';
import 'package:teachercourse/services/user_service.dart';

class HomeViewBody extends StatefulWidget {
  const HomeViewBody({Key? key}) : super(key: key);
  @override
  State<HomeViewBody> createState() => _HomeViewBodyState();
}

class _HomeViewBodyState extends State<HomeViewBody> {
  int _selectedIndex = 0;
  String? fullname;
  final List<Widget> _screens = [
    const HomeViewBody(),
    CoursesPage(), 
    const ProfilePage(),
  ];

  void _onNavTapped(int index) {
    setState(
      () {
        _selectedIndex = index;
      },
    );
  }

// get full name to display
  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  void loadProfile() async {
    try {
      final profile = await UserService.getProfile();
      setState(() {
        fullname = profile?['full_name'] ?? 'User';
      });
    } catch (e) {
      setState(() {
        fullname = 'User';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
      ),
      backgroundColor: kPrimaryColor,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              fullname == null ? 'Loading...' : 'Hello $fullname !',
              style: Styles.title30,
            ),
            const SizedBox(height: 30),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 20,
                mainAxisSpacing: 20,
                childAspectRatio: 1,
                physics: const NeverScrollableScrollPhysics(),
                children: const [
                  GlassCard(
                    icon: Icons.book,
                    title: 'Courses Count',
                    value: '4',
                  ),
                  GlassCard(
                    icon: Icons.attach_money_outlined,
                    title: 'Total Profit',
                    value: '35 \$',
                  ),
                  GlassCard(
                    icon: Icons.remove_red_eye,
                    title: 'Total Views',
                    value: '30',
                  ),
                  GlassCard(
                    icon: Icons.person,
                    title: 'Subscribers',
                    value: '20',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
