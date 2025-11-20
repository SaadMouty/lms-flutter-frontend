import 'package:flutter/material.dart';
import 'package:teachercourse/Features/ProfilePage/presentation/views/widgets/logout_icon.dart';
import 'package:teachercourse/constants.dart';
import 'package:teachercourse/services/user_service.dart';
import 'package:teachercourse/widgets/custom_text_field.dart';
import 'package:teachercourse/widgets/file_picker_widget.dart';

class UpdateProfileSection extends StatefulWidget {
  const UpdateProfileSection({super.key});

  @override
  State<UpdateProfileSection> createState() => _UpdateProfileSectionState();
}

class _UpdateProfileSectionState extends State<UpdateProfileSection> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _specController = TextEditingController();

  String? _pickedCvPath;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadCurrentProfile();
  }

  Future<void> _loadCurrentProfile() async {
    try {
      final profile = await UserService.getProfile();
      if (!mounted || profile == null) return;

      _fullNameController.text   = profile['full_name']?.toString() ?? '';
      _bioController.text        = profile['bio']?.toString() ?? '';
      _ageController.text        = profile['age']?.toString() ?? '';
      _specController.text       = profile['specialization']?.toString() ?? '';
      setState(() {});
    } catch (_) {

    }
  }

  bool _isInt(String s) => int.tryParse(s) != null;

  Future<void> _handleUpdate() async {

    final fullName      = _fullNameController.text.trim();
    final bio           = _bioController.text.trim();
    final age           = _ageController.text.trim();
    final specialization= _specController.text.trim();
    final filePath      = _pickedCvPath;

    final sendFullName       = fullName.isNotEmpty ? fullName : null;
    final sendBio            = bio.isNotEmpty ? bio : null;
    final sendAge            = age.isNotEmpty ? age : null;
    final sendSpecialization = specialization.isNotEmpty ? specialization : null;
    final sendFile           = (filePath != null && filePath.isNotEmpty) ? filePath : null;

    if (sendFullName == null &&
        sendBio == null &&
        sendAge == null &&
        sendSpecialization == null &&
        sendFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('please update at least one field')),
      );
      return;
    }

    // فاليديشن بسيط
    if (sendFullName != null && sendFullName.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('name must be 3 letters at least')),
      );
      return;
    }
    if (sendAge != null && !_isInt(sendAge)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('age must be an int')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final res = await UserService.updateProfile(
        fullName: sendFullName,
        bio: sendBio,
        age: sendAge,
        specialization: sendSpecialization,
        filePath: sendFile,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res['message']?.toString() ?? 'done')),
      );


      setState(() => _pickedCvPath = null);
      await _loadCurrentProfile();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(' failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppConstants.deviceWidth(context) * .9,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // عنوان
            const Text(
              'Update Your Profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),

            // الاسم الكامل
            CustomFormTextField(
              controller: _fullNameController,
              hintText: 'Full name',
              filledColor: Colors.white,
              hintTextColor: Colors.black.withOpacity(.5),
              hintTextSize: 18,
              obscureText: false,
              validator: (_) => null,
            ),
            const SizedBox(height: 12),

            // النبذة
            CustomFormTextField(
              controller: _bioController,
              hintText: 'Bio',
              filledColor: Colors.white,
              hintTextColor: Colors.black.withOpacity(.5),
              hintTextSize: 18,
              obscureText: false,
              validator: (_) => null,
            ),
            const SizedBox(height: 12),

            // العمر
            CustomFormTextField(
              controller: _ageController,
              hintText: 'Age',
              filledColor: Colors.white,
              hintTextColor: Colors.black.withOpacity(.5),
              hintTextSize: 18,
              obscureText: false,
              keyboardType: TextInputType.number,
              validator: (_) => null,
            ),
            const SizedBox(height: 12),

            // التخصّص
            CustomFormTextField(
              controller: _specController,
              hintText: 'Specialization',
              filledColor: Colors.white,
              hintTextColor: Colors.black.withOpacity(.5),
              hintTextSize: 18,
              obscureText: false,
              validator: (_) => null,
            ),
            const SizedBox(height: 16),

            // اختيار CV
            Row(
              children: [
                Expanded(
                  child: Text(
                    _pickedCvPath == null ? 'No CV selected' : _pickedCvPath!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                FilePickerWidget(
                  onFilePicked: (path) => setState(() => _pickedCvPath = path),
                ),
              ],
            ),
            const SizedBox(height: 20),


            SizedBox(
              height: 48,
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kSecondaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _handleUpdate,
                      icon: const Icon(Icons.save),
                      label: const Text('UPDATE'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
