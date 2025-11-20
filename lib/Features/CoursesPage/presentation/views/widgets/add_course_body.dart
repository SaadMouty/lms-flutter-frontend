import 'dart:io';
import 'dart:ui';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:teachercourse/constants.dart';
import 'package:teachercourse/services/user_service.dart';

class AddCourseBody extends StatefulWidget {
  const AddCourseBody({Key? key}) : super(key: key);

  @override
  State<AddCourseBody> createState() => _AddCourseBodyState();
}

class _AddCourseBodyState extends State<AddCourseBody> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();

  File? _thumbnail;
  List<File> _selectedVideos = [];
  List<File> selectedMaterials = [];

  bool _loading = false;

  final Map<String, String> categoryMap = const {
    'Programming': '1',
    'Design': '2',
    'Marketing': '3',
    'Business': '4',
    'Languages': '5',
  };

  String? _selectedCategory;


  Future<void> _pickThumbnail() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _thumbnail = File(picked.path);
      });
    }
  }


  Future<void> _pickVideos() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.video,
      allowMultiple: true,
    );
    if (picked != null && picked.files.isNotEmpty) {
      setState(() {
        _selectedVideos.addAll(
          picked.files.where((f) => f.path != null).map((f) => File(f.path!)),
        );
      });
    }
  }


  Future<void> _pickPDFs() async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: [
        'pdf',
        'ppt',
        'pptx',
        'doc',
        'docx',
        'txt',
        'xls',
        'xlsx',
      ],
      allowMultiple: true,
    );
    if (picked != null && picked.files.isNotEmpty) {
      setState(() {
        selectedMaterials = picked.files
            .where((f) => f.path != null)
            .map((f) => File(f.path!))
            .toList();
      });
    }
  }


  Future<void> _createCourse() async {
    if (!_formKey.currentState!.validate()) return;

    if (_thumbnail == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a course thumbnail!')),
      );
      return;
    }

    if (_selectedCategory == null) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a category!')),
      );
      return;
    }

    final String categoryId = categoryMap[_selectedCategory]!;
    setState(() => _loading = true);

    try {
      final result = await UserService.createCourse(
        title: _titleController.text.trim(),
        description: _descController.text.trim(),
        price: _priceController.text.trim(),
        categoryId: categoryId, 
        thumbnail: _thumbnail!,
        videos: _selectedVideos,
        materials: selectedMaterials,
      );

      setState(() => _loading = false);

      if ((result['success'] == true) || (result['status'] == true)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text(' Course Created Successfully!')),
        );
        _titleController.clear();
        _descController.clear();
        _priceController.clear();
        setState(() {
          _thumbnail = null;
          _selectedVideos.clear();
          selectedMaterials.clear();
          _selectedCategory = null;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${result['message'] ?? 'Unknown error'}')),
        );
      }
    } catch (e) {
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kPrimaryColor,
      appBar: AppBar(
        title: const Text(
          "Create New Course",
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: kPrimaryColor,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        centerTitle: true,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 22),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Thumbnail
                  const Text(
                    "Course Thumbnail",
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    onTap: _pickThumbnail,
                    child: GlassBox(
                      height: 120,
                      child: _thumbnail == null
                          ? const Center(
                              child: Icon(Icons.add_photo_alternate, size: 48, color: Colors.white),
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(kButtonRadius),
                              child: Image.file(_thumbnail!, fit: BoxFit.cover),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Title
                  CourseTitle(titleController: _titleController),
                  const SizedBox(height: 18),

                  // Description
                  CourseDescription(descController: _descController),
                  const SizedBox(height: 18),

                  // Price
                  CoursesPrice(priceController: _priceController),
                  const SizedBox(height: 18),

                  // Videos
                  const Text("Course Videos",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  GlassBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.15),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                        shadowColor: Colors.transparent,
                      ),
                      onPressed: _pickVideos,
                      icon: const Icon(Icons.video_library, color: Colors.white),
                      label: const Text("Add Videos", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  if (_selectedVideos.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Wrap(
                        children: _selectedVideos
                            .map((v) => Chip(
                                  label: Text(v.path.split('/').last),
                                  backgroundColor: Colors.blueAccent.withOpacity(0.18),
                                ))
                            .toList(),
                      ),
                    ),
                  const SizedBox(height: 18),

                  // PDFs
                  const Text("Course PDFs",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  GlassBox(
                    height: 54,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.15),
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 48),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        elevation: 0,
                        shadowColor: Colors.transparent,
                      ),
                      onPressed: _pickPDFs,
                      icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                      label: const Text("Add PDFs", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  if (selectedMaterials.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Wrap(
                        children: selectedMaterials
                            .map((p) => Chip(
                                  label: Text(p.path.split('/').last),
                                  backgroundColor: Colors.white,
                                ))
                            .toList(),
                      ),
                    ),


                  const SizedBox(height: 18),
                  const Text("Course Category",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  GlassBox(
                    height: 60,
                    child: DropdownButtonFormField<String>(
                      value: _selectedCategory,
                      dropdownColor: kPrimaryColor,
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                      hint: const Text("Select Category", style: TextStyle(color: Colors.white)),
                      style: const TextStyle(color: Colors.white),
                      items: categoryMap.keys.map((catName) {
                        return DropdownMenuItem<String>(
                          value: catName,
                          child: Text(catName, style: const TextStyle(color: Colors.white)),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedCategory = val),
                      validator: (val) => (val == null || val.isEmpty) ? "Please select a category" : null,
                    ),
                  ),

                  const SizedBox(height: 26),

                  // Submit
                  GlassBox(
                    height: 55,
                    borderRadius: 17,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 53),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 10,
                        shadowColor: Colors.white,
                      ),
                      onPressed: _loading ? null : _createCourse,
                      icon: _loading
                          ? const CircularProgressIndicator(color: kPrimaryColor)
                          : const Icon(Icons.save, color: kPrimaryColor),
                      label: Text(
                        _loading ? "Creating..." : "Create Course",
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 17, color: kPrimaryColor),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
          if (_loading)
            Container(
              color: Colors.black45,
              child: const Center(child: CircularProgressIndicator(color: Colors.white)),
            ),
        ],
      ),
    );
  }
}



class CoursesAddVideos extends StatelessWidget {
  const CoursesAddVideos({super.key});

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      height: 54,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.white.withOpacity(0.15),
          foregroundColor: Colors.blueAccent,
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kButtonRadius)),
          elevation: 0,
          shadowColor: Colors.transparent,
        ),
        onPressed: () {
          // TODO: إضافة منطق رفع فيديوهات
        },
        icon: const Icon(Icons.video_library, color: Colors.white),
        label: const Text("Add Videos", style: TextStyle(color: Colors.white)),
      ),
    );
  }
}

class CoursesPrice extends StatelessWidget {
  const CoursesPrice({super.key, required TextEditingController priceController})
      : _priceController = priceController;

  final TextEditingController _priceController;

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      child: TextFormField(
        controller: _priceController,
        style: const TextStyle(color: Colors.white),
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Price (SYP)',
          labelStyle: const TextStyle(color: Colors.white),
          filled: true,
          fillColor: Colors.white.withOpacity(0.06),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: const BorderSide(color: Colors.white),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: const BorderSide(color: Colors.white),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: const BorderSide(color: Colors.white),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: const BorderSide(color: Colors.white),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: const BorderSide(color: Colors.white),
          ),
        ),
        validator: (val) => val!.isEmpty ? "Enter price" : null,
      ),
    );
  }
}

class CourseDescription extends StatelessWidget {
  const CourseDescription({super.key, required TextEditingController descController})
      : _descController = descController;

  final TextEditingController _descController;

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      child: TextFormField(
        controller: _descController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: 'Course Description',
          labelStyle: const TextStyle(color: Colors.white),
          filled: true,
          fillColor: Colors.white.withOpacity(0.06),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: const BorderSide(color: Colors.white),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.24)),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.24)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.24)),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.24)),
          ),
        ),
        maxLines: 3,
        validator: (val) => val!.isEmpty ? "Enter a description" : null,
      ),
    );
  }
}

class CourseTitle extends StatelessWidget {
  const CourseTitle({super.key, required TextEditingController titleController})
      : _titleController = titleController;

  final TextEditingController _titleController;

  @override
  Widget build(BuildContext context) {
    return GlassBox(
      child: TextFormField(
        controller: _titleController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: 'Course Title',
          labelStyle: const TextStyle(color: Colors.white),
          filled: true,
          fillColor: Colors.white.withOpacity(0.06),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.24)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: const BorderSide(color: Colors.white),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: const BorderSide(color: Colors.white),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: const BorderSide(color: Colors.white),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(kButtonRadius),
            borderSide: const BorderSide(color: Colors.white),
          ),
        ),
        validator: (val) => val!.isEmpty ? "Enter a title" : null,
      ),
    );
  }
}

// GlassBox Widget
class GlassBox extends StatelessWidget {
  final Widget child;
  final double? height;
  final double? borderRadius;

  const GlassBox({
    super.key,
    required this.child,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      margin: const EdgeInsets.symmetric(vertical: 7),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius ?? 15),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.14),
              borderRadius: BorderRadius.circular(borderRadius ?? kButtonRadius),
              border: Border.all(
                color: Colors.white.withOpacity(0.24),
                width: 1,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
