import 'package:flutter/material.dart';
import 'package:teachercourse/Features/ProfilePage/presentation/views/widgets/logout_icon.dart';
import 'package:teachercourse/Features/ProfilePage/presentation/views/widgets/update_profile_section_state.dart';
import 'package:teachercourse/constants.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: kPrimaryColor,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Center(child: UpdateProfileSection()),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              LogoutIcon(),
            ],
          ),
        ],
      ),
    );
  }
}
