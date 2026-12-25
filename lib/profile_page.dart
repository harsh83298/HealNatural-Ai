import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  _UserProfileScreenState createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isEditing = false;

  // User data
  String username = 'johndoe';
  int age = 25;
  double weight = 70.5;
  String bloodGroup = 'O+';

  // For user-picked image
  File? _image;

  Future<void> _pickImage() async {
    final status = await Permission.photos.request(); // iOS
    final storageStatus = await Permission.storage.request(); // Android

    if (status.isGranted || storageStatus.isGranted) {
      final picker = ImagePicker();
      final pickedImage = await picker.pickImage(source: ImageSource.gallery);

      if (pickedImage != null) {
        setState(() {
          _image = File(pickedImage.path);
        });
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Permission denied to access storage')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('User Profile'),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.check : Icons.edit),
            onPressed: () {
              if (_isEditing && _formKey.currentState!.validate()) {
                _formKey.currentState!.save();
              }
              setState(() => _isEditing = !_isEditing);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            GestureDetector(
              onTap: _isEditing ? _pickImage : null,
              child: CircleAvatar(
                radius: 50,
                backgroundImage: _image != null
                    ? FileImage(_image!)
                    : const AssetImage('assets/placeholder.png') as ImageProvider,
                child: _isEditing && _image == null
                    ? const Icon(Icons.camera_alt, size: 30, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(height: 20),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    initialValue: username,
                    enabled: _isEditing,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      border: OutlineInputBorder(),
                    ),
                    onSaved: (value) => username = value ?? username,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: age.toString(),
                    enabled: _isEditing,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Age',
                      border: OutlineInputBorder(),
                    ),
                    onSaved: (value) => age = int.tryParse(value ?? '') ?? age,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: weight.toString(),
                    enabled: _isEditing,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Weight (kg)',
                      border: OutlineInputBorder(),
                    ),
                    onSaved: (value) => weight = double.tryParse(value ?? '') ?? weight,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    initialValue: bloodGroup,
                    enabled: _isEditing,
                    decoration: const InputDecoration(
                      labelText: 'Blood Group',
                      border: OutlineInputBorder(),
                    ),
                    onSaved: (value) => bloodGroup = value ?? bloodGroup,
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
