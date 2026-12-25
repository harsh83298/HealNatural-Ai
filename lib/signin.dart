import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  String username = '';
  String firstName = '';
  String secondName = '';
  String lastName = '';
  String email = '';
  String password = '';
  DateTime? dob;
  String? gender;

  final List<String> genderOptions = ['Male', 'Female', 'Other'];

  Future<void> _selectDOB(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != dob) {
      setState(() {
        dob = picked;
      });
    }
  }

  Future<void> _submitForm() async {
    if (_formKey.currentState!.validate() && dob != null && gender != null) {
      _formKey.currentState!.save();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Submitting...')),
      );

      try {
        final response = await http.post(
          Uri.parse('http://127.0.0.1:5000/signup'),
          headers: {"Content-Type": "application/json"},
          body: jsonEncode({
            "username": username,
            "first_name": firstName,
            "second_name": secondName,
            "last_name": lastName,
            "email": email,
            "password": password,
            "dob": dob!.toIso8601String().substring(0, 10),
            "gender": gender
          }),
        );

        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');

        final responseData = jsonDecode(response.body);

        if (response.statusCode == 200 || response.statusCode == 201) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('✅ ${responseData['message']}')),
          );
          Navigator.pushReplacementNamed(context, '/login');
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Error: ${responseData['message']}')),
          );
        }
      } catch (error) {
        print("Caught error: $error");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('⚠️ Request failed: $error')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkMode ? Colors.white : Colors.black;

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/signup_bg.jpg',
            fit: BoxFit.cover,
          ),
          Container(
            color: Colors.black.withOpacity(0.3),
          ),
          Align(
  alignment: Alignment.centerLeft,
  child: SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(90, 20, 20, 20), // More padding on left
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 400),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  elevation: 10,
                  color: const Color.fromARGB(195, 53, 189, 243).withOpacity(0.2),
                  child: Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(
                            child: Text(
                              "Sign Up",
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          _buildTextFormField('Username', (value) => username = value!, textColor),
                          _buildTextFormField('First Name', (value) => firstName = value!, textColor),
                          _buildTextFormField('Second Name', (value) => secondName = value!, textColor),
                          _buildTextFormField('Last Name', (value) => lastName = value!, textColor),
                          _buildEmailFormField(textColor),
                          _buildPasswordFormField(textColor),
                          const SizedBox(height: 16),
                          GestureDetector(
                            onTap: () => _selectDOB(context),
                            child: AbsorbPointer(
                              child: TextFormField(
                                decoration: InputDecoration(
                                  labelText: dob == null ? 'Date of Birth' : 'DOB: ${dob!.toLocal()}'.split(' ')[0],
                                  labelStyle: TextStyle(color: textColor),
                                ),
                                validator: (_) => dob == null ? 'Please select date of birth' : null,
                                style: TextStyle(color: textColor),
                              ),
                            ),
                          ),
                          _buildGenderDropdown(textColor),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: _submitForm,
                            child: const Text('Submit'),
                          ),
                          const SizedBox(height: 10),
                          Center(
                            child: TextButton(
                              onPressed: () {
                                Navigator.pushReplacementNamed(context, '/login');
                              },
                              child: Text(
                                "Already registered? Login",
                                style: TextStyle(
                                  color: isDarkMode ? Colors.white : Colors.blueAccent,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  TextFormField _buildTextFormField(String label, Function(String?) onSaved, Color textColor) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: textColor),
      ),
      onSaved: onSaved,
      validator: (value) => value!.isEmpty ? 'Please enter $label' : null,
      style: TextStyle(color: textColor),
    );
  }

  TextFormField _buildEmailFormField(Color textColor) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: 'Email',
        labelStyle: TextStyle(color: textColor),
      ),
      keyboardType: TextInputType.emailAddress,
      onSaved: (value) => email = value!,
      validator: (value) => value!.isEmpty ? 'Please enter email' : null,
      style: TextStyle(color: textColor),
    );
  }

  TextFormField _buildPasswordFormField(Color textColor) {
    return TextFormField(
      decoration: InputDecoration(
        labelText: 'Password',
        labelStyle: TextStyle(color: textColor),
      ),
      obscureText: true,
      onSaved: (value) => password = value!,
      validator: (value) => value!.length < 6 ? 'Password must be at least 6 characters' : null,
      style: TextStyle(color: textColor),
    );
  }

  DropdownButtonFormField<String> _buildGenderDropdown(Color textColor) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: 'Gender',
        labelStyle: TextStyle(color: textColor),
      ),
      items: genderOptions.map((String value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(
            value,
            style: TextStyle(color: textColor),
          ),
        );
      }).toList(),
      onChanged: (val) {
        setState(() {
          gender = val;
        });
      },
      validator: (value) => value == null ? 'Please select gender' : null,
    );
  }
}