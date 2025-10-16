import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class UploadFileScreen extends StatefulWidget {
  const UploadFileScreen({super.key});

  @override
  State<UploadFileScreen> createState() => _UploadFileScreenState();
}

class _UploadFileScreenState extends State<UploadFileScreen> {
  File? selectedFile;
  bool isUploading = false;
  String? uploadedUrl;

  Future<void> pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
      });
    }
  }

  Future<void> uploadFile() async {
    if (selectedFile == null) return;

    setState(() {
      isUploading = true;
    });

    var uri = Uri.parse('http://192.168.29.75:5000/upload');
    var request = http.MultipartRequest('POST', uri);

    request.headers['Authorization'] = 'Bearer dummy-auth-token';
    request.files.add(await http.MultipartFile.fromPath('file', selectedFile!.path));

    var response = await request.send();

    setState(() {
      isUploading = false;
    });

    if (response.statusCode == 200) {
      final respStr = await response.stream.bytesToString();
      final data = jsonDecode(respStr);

      final fileUrl = 'http://192.168.29.75:5000${data['filePath']}';

      setState(() {
        uploadedUrl = fileUrl;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File uploaded!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed: ${response.statusCode}')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B0C28),
      appBar: AppBar(
        title: const Text('Upload Document'),
        backgroundColor: const Color(0xFF0B0C28),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: pickFile,
              child: const Text("Pick File"),
            ),
            const SizedBox(height: 20),
            Text(
              selectedFile != null ? selectedFile!.path.split('/').last : 'No file selected',
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: isUploading ? null : uploadFile,
              child: isUploading
                  ? const CircularProgressIndicator()
                  : const Text("Upload"),
            ),
          ],
        ),
      ),
    );
  }
}
