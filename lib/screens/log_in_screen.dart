import 'package:flutter/material.dart';
import 'package:teachercourse/constants.dart';
import 'package:teachercourse/helper/TokenStorage.dart';
import 'package:teachercourse/main_page.dart';
import 'package:teachercourse/screens/sign_up_screen.dart';
import 'package:teachercourse/services/user_service.dart';
import 'package:teachercourse/widgets/custom_button.dart';
import 'package:teachercourse/widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  static String id = 'Login Page';

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _isLoading = false;

  Future<void> handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      final email = emailController.text.trim();
      final password = passwordController.text.trim();

      try {
        final response = await UserService.logIn(email, password);
        print("RESPONSE FROM LOGIN API: $response");

        // استخراج التوكن بأمان تام مع طباعة في كل خطوة
        var apiToken = response["data"]?["teacher"]?["api"];
        print('apiToken: $apiToken');
        if (response["statusNumber"] == 200 && apiToken != null) {
          await TokenStorage.saveToken(apiToken);
          print("Navigating to HomeScreen!");
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const MainPage()),
          );
        } else {
          print(
              "Login failed: statusNumber=${response["statusNumber"]}, api=$apiToken");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response["message"] ?? 'Login failed')),
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login error: $e')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Please fix the errors')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kPrimaryColor,
      ),
      backgroundColor: kPrimaryColor,
      body: Padding(
        padding: const EdgeInsets.only(
          left: 22,
          right: 22,
        ),
        child: Padding(
          padding: const EdgeInsets.only(top: 40.0),
          child: ListView(
            children: [
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Log in',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 80,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 80),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    CustomFormTextField(
                      controller: emailController,
                      hintText: 'Email Address',
                      filledColor: Colors.white,
                      hintTextColor: Colors.black.withOpacity(.5),
                      hintTextSize: 25,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        String pattern = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$';
                        RegExp regex = RegExp(pattern);
                        if (!regex.hasMatch(value)) {
                          return 'Please enter a valid email address';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    CustomFormTextField(
                      controller: passwordController,
                      obscureText: true,
                      hintText: 'Password',
                      filledColor: Colors.white,
                      hintTextColor: Colors.black.withOpacity(.5),
                      hintTextSize: 25,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your password';
                        }
                        if (value.length < 8) {
                          return 'Password must be at least 8 characters';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const SizedBox(height: 150),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : CustomButton(
                      buttonBackgroundColor: kSecondaryColor,
                      insideText: 'Login',
                      textColor: Colors.white,
                      onPressed: handleLogin,
                    ),
              const SizedBox(height: 50),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Don\'t have an account? ',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(context, SignUpScreen.id);
                    },
                    child: const Text(
                      'Sign up',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
