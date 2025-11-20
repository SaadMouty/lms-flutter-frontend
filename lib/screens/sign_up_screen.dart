import 'package:flutter/material.dart';
import 'package:teachercourse/constants.dart';
import 'package:teachercourse/screens/otp_screen.dart';
import 'package:teachercourse/services/user_service.dart';
import 'package:teachercourse/widgets/custom_button.dart';
import 'package:teachercourse/widgets/custom_text_field.dart';
import 'package:teachercourse/widgets/file_picker_widget.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  static String id = 'Signup screen';

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  String? selectedGender;
  String? selectedFilePath;
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();

  // Controllers for the form fields
  final TextEditingController fullNameController = TextEditingController();
  final TextEditingController userNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController bioController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController specializationController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  Future<void> handleSignUp() async {
    if (_formKey.currentState!.validate()) {
      if (selectedFilePath == null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Please enter your CV')));
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        final response = await UserService.signUp(
          fullName: fullNameController.text.trim(),
          userName: userNameController.text.trim(),
          email: emailController.text.trim(),
          age: ageController.text.trim(),
          gender: selectedGender ?? '',
          password: passwordController.text,
          passwordConfirmation: confirmPasswordController.text,
          bio: bioController.text.trim(),
          specialization: specializationController.text.trim(),
          filePath: selectedFilePath!,
        );

        if (response["statusNumber"] == 200) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => OTPPage(
                email: emailController.text.trim(),
              ),
            ),
          );
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Registration successful, please verify your email.")));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(response["message"] ?? "Sign up failed")));
        }
      } catch (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Sign up error: $e')));
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryColor,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: Padding(
          padding: const EdgeInsets.only(top: 40.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Sign up',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 80,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 50),
                CustomFormTextField(
                  controller: fullNameController,
                  hintText: 'Full Name',
                  filledColor: Colors.white,
                  hintTextColor: Colors.black.withOpacity(.5),
                  hintTextSize: 25,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please Enter Your Fullname';
                    }
                    if (value.length < 5) {
                      return 'Full name must be more than 5 characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                CustomFormTextField(
                  controller: userNameController,
                  hintText: 'User Name',
                  filledColor: Colors.white,
                  hintTextColor: Colors.black.withOpacity(.5),
                  hintTextSize: 25,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please Enter Your Username';
                    }
                    if (value.length < 3) {
                      return 'Username Must Be Atleast 3 Characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                CustomFormTextField(
                  controller: emailController,
                  hintText: 'Email',
                  filledColor: Colors.white,
                  hintTextColor: Colors.black.withOpacity(.5),
                  hintTextSize: 25,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please Enter Your Email';
                    }
                    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                    if (!emailRegex.hasMatch(value)) {
                      return 'Please Enter a Valid Email';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 250,
                      child: CustomFormTextField(
                        controller: specializationController,
                        hintText: 'Specialization',
                        filledColor: Colors.white,
                        hintTextColor: Colors.black.withOpacity(.5),
                        hintTextSize: 25,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please Enter Your Specialization';
                          }
                          return null;
                        },
                      ),
                    ),
                    FilePickerWidget(
                      onFilePicked: (filePath) {
                        setState(() {
                          selectedFilePath = filePath;
                        });
                      },
                    )
                  ],
                ),
                const SizedBox(height: 20),
                CustomFormTextField(
                  validator: (value) => null,
                  controller: bioController,
                  hintText: 'Bio',
                  filledColor: Colors.white,
                  hintTextColor: Colors.black.withOpacity(.5),
                  hintTextSize: 25,
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: 175,
                      child: CustomFormTextField(
                        keyboardType: TextInputType.phone,
                        controller: ageController,
                        hintText: 'Age',
                        filledColor: Colors.white,
                        hintTextColor: Colors.black.withOpacity(.5),
                        hintTextSize: 25,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please Enter Your Age';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(
                      width: 175,
                      child: DropdownButtonFormField<String>(
                        validator: (value) {
                          if (value == null ||
                              (value != 'male' && value != 'female')) {
                            return 'Please Select a valid gender';
                          }
                          return null;
                        },
                        value: selectedGender,
                        hint: const Text(
                          'Gender',
                          style: TextStyle(fontSize: 22),
                        ),
                        decoration: InputDecoration(
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        items: ['male', 'female']
                            .map((gender) => DropdownMenuItem(
                                  value: gender,
                                  child: Text(gender),
                                ))
                            .toList(),
                        onChanged: (val) {
                          setState(() {
                            selectedGender = val;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                CustomFormTextField(
                  controller: passwordController,
                  hintText: 'Password',
                  filledColor: Colors.white,
                  hintTextColor: Colors.black.withOpacity(.5),
                  hintTextSize: 25,
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please Enter Your Password';
                    }
                    if (value.length < 8) {
                      return 'Password Must be Atleast 8 Characters';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                CustomFormTextField(
                  controller: confirmPasswordController,
                  hintText: 'Confirm Password',
                  filledColor: Colors.white,
                  hintTextColor: Colors.black.withOpacity(.5),
                  hintTextSize: 25,
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please Confirm Your Password';
                    }
                    if (value != passwordController.text) {
                      return 'Passwords don\'nt match';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: 400,
                  child: _isLoading
                      ? Center(child: CircularProgressIndicator())
                      : CustomButton(
                          buttonBackgroundColor: kSecondaryColor,
                          insideText: 'Sign up',
                          textColor: Colors.white,
                          onPressed: handleSignUp,
                        ),
                ),
                const SizedBox(height: 50),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Already have an account? ',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        'Log in',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
