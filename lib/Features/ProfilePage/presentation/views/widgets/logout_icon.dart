import 'package:flutter/material.dart';
import 'package:teachercourse/screens/log_in_screen.dart';
import 'package:teachercourse/services/user_service.dart';

class LogoutIcon extends StatelessWidget {
  const LogoutIcon({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () async {
        try {
          await UserService.logOut();

          Navigator.of(context).pushReplacementNamed(LoginScreen.id);
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Logout failed: $e')),
          );
        }
      },
      icon: const Icon(
        Icons.logout,
        color: Colors.white,
      ),
    );
  }
}