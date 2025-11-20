import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:teachercourse/constants.dart';

class FilePickerWidget extends StatefulWidget {
  final void Function(String? filePath) onFilePicked;
  const FilePickerWidget({Key? key, required this.onFilePicked})
      : super(key: key);

  @override
  State<FilePickerWidget> createState() => _FilePickerWidgetState();
}

class _FilePickerWidgetState extends State<FilePickerWidget> {
  String? _pickedFileName;

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['doc', 'docx', 'pdf'],
    );
    if (result != null && result.files.single.path != null) {
      setState(() {
        _pickedFileName = result.files.single.name;
      });
      widget.onFilePicked(result.files.single.path);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _pickFile,
      child: Container(
        height: 60,
        width: 100,
        padding: EdgeInsets.only(top: 10, bottom: 10, left: 20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey),
        ),
        child: Row(
          children: [
            Icon(
              Icons.attach_file,
              color: kPrimaryColor,
            ),
            SizedBox(
              width: 2,
            ),
            Expanded(
                child: Text(
              _pickedFileName ?? 'CV',
              style: TextStyle(
                  color: _pickedFileName == null ? Colors.grey : kPrimaryColor,
                  fontSize: 16),
            )),
          ],
        ),
      ),
    );
  }
}
