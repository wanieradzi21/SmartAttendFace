import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'SaveDetails.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart'; // Import the image_picker package
import 'dart:io';

class StudentDetailsScreen extends StatefulWidget {
  const StudentDetailsScreen({Key? key}) : super(key: key);

  @override
  _StudentDetailsScreenState createState() => _StudentDetailsScreenState();
}

class _StudentDetailsScreenState extends State<StudentDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _ICNumController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _matricNumberController = TextEditingController();
  final TextEditingController _facultyController = TextEditingController();

  String? selectedYear;
  String? selectedSection;
  String? selectedGender;
  String? selectedCourse;
  bool isLoading = false;
  bool emailFilled = false;
  bool photoUploaded = false;
  File? _imageFile;
  String? _uploadedPhotoUrl;

  final Map<String, List<String>> sectionOptions = {
    'Year 1': ['S1G1', 'S1G2', 'S2G1', 'S2G2'],
    'Year 2': ['S1G1', 'S1G2', 'S2G1', 'S2G2'],
    'Year 3': ['S1G1', 'S1G2', 'S2G1', 'S2G2'],
  };

  final List<String> courses = ['BITS','BITZ', 'BITC'];
  final List<String> genderOptions = ['Male', 'Female'];

  @override
  void initState() {
    super.initState();
    _loadStudentDetails();
  }

  Future<void> _loadStudentDetails() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance.collection('students').doc(user.uid).get();
      if (doc.exists) {
        setState(() {
          emailFilled = doc['email'] != null && doc['email'] == user.email;
          _fullNameController.text = emailFilled ? doc['fullName'] ?? '' : '';
          _ICNumController.text = emailFilled ? doc['ICNum'] ?? '' : '';
          _phoneNumberController.text = emailFilled ? doc['phoneNumber'] ?? '' : '';
          _matricNumberController.text = emailFilled ? doc['matricNumber'] ?? '' : '';
          selectedYear = doc['year'];
          selectedSection = doc['section'];
          selectedGender = doc['gender'] ?? 'Male';
          selectedCourse = doc['course'];
          _facultyController.text = doc['faculty'] ?? '';

          _uploadedPhotoUrl = doc['photoUrl'];
          photoUploaded = _uploadedPhotoUrl != null && _uploadedPhotoUrl!.isNotEmpty;
        });
      }
    }
  }

  Future<void> _saveDetails() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        isLoading = true;
      });

      final saveDetails = SaveDetails();

      try {
        String? imageUrl;
        if (_imageFile != null && !photoUploaded) {
          imageUrl = await uploadImageToFirebase(_imageFile!);
        } else if (_uploadedPhotoUrl != null) {
          imageUrl = _uploadedPhotoUrl;
        }

        List<Map<String, String>> subjects = [
          {
            "year": "Year 1",
            "semester": "Semester 1",
            "code": "CS101",
            "name": "Intro to Computer Science",
            "lecturer": "Dr. Smith"
          },
          // Add more subjects as needed
        ];

        await saveDetails.saveStudentDetailsWithSubjects(
          fullName: _fullNameController.text,
          ICNum: _ICNumController.text,
          phoneNumber: _phoneNumberController.text,
          matricNumber: _matricNumberController.text,
          year: selectedYear!,
          section: selectedSection!,
          gender: selectedGender!,
          course: selectedCourse!,
          faculty: _facultyController.text,
          photoUrl: imageUrl,
          selectedSubjects: subjects,
        );

        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text("Thank you!"),
              content: const Text("Your information has been saved."),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text("OK"),
                ),
              ],
            );
          },
        );
      } catch (e) {
        print("Error saving details: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to save details")),
        );
      } finally {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<String?> uploadImageToFirebase(File imageFile) async {
    try {
      final storageRef = FirebaseStorage.instance.ref();
      final imageRef = storageRef.child('student_photos/${DateTime.now().millisecondsSinceEpoch}.jpg');
      await imageRef.putFile(imageFile);
      return await imageRef.getDownloadURL();
    } catch (e) {
      print("Error uploading image: $e");
      return null;
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  Future<void> _takePhoto() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.camera);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Student Details")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              buildTextField(controller: _fullNameController, label: "Full Name", readOnly: emailFilled),
              const SizedBox(height: 16),
              buildTextField(controller: _ICNumController, label: "IC Number", readOnly: emailFilled),
              const SizedBox(height: 16),
              buildDropdownField(
                label: "Gender",
                value: selectedGender,
                items: genderOptions,
                onChanged: (value) {
                  setState(() {
                    selectedGender = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              buildTextField(controller: _phoneNumberController, label: "Phone Number", readOnly: emailFilled),
              const SizedBox(height: 16),
              buildTextField(controller: _matricNumberController, label: "Matric Number", readOnly: emailFilled),
              const SizedBox(height: 16),
              buildDropdownField(
                label: "Year",
                value: selectedYear,
                items: sectionOptions.keys.toList(),
                onChanged: (value) {
                  setState(() {
                    selectedYear = value;
                    selectedSection = null;
                  });
                },
              ),
              const SizedBox(height: 16),
              buildDropdownField(
                label: "Section/Group",
                value: selectedSection,
                items: selectedYear == null ? [] : sectionOptions[selectedYear]!,
                onChanged: (value) {
                  setState(() {
                    selectedSection = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              buildDropdownField(
                label: "Course",
                value: selectedCourse,
                items: courses,
                onChanged: (value) {
                  setState(() {
                    selectedCourse = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _facultyController,
                decoration: const InputDecoration(labelText: "Faculty"),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter Faculty';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              photoUploaded
                  ? Column(
                children: [
                  _uploadedPhotoUrl != null
                      ? Image.network(_uploadedPhotoUrl!, width: 100, height: 100)
                      : const Text("No photo uploaded"),
                  const SizedBox(height: 8),
                  const Text("Photo has been uploaded", style: TextStyle(fontSize: 16, color: Colors.green)),
                ],
              )
                  : Row(
                children: [
                  _imageFile == null
                      ? const Text("No image selected")
                      : Image.file(_imageFile!, width: 100, height: 100),
                  IconButton(
                    icon: const Icon(Icons.camera_alt),
                    onPressed: _takePhoto,
                  ),
                  IconButton(
                    icon: const Icon(Icons.photo),
                    onPressed: _pickImage,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.purpleAccent,
                  disabledForegroundColor: Colors.grey.withOpacity(0.38),
                  disabledBackgroundColor: Colors.grey.withOpacity(0.12),
                  minimumSize: const Size(100, 45), // Optional: Set width and height
                ),
                onPressed: isLoading ? null : _saveDetails,
                child: isLoading
                    ? const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white), // Spinner color
                )
                    : const Text(
                  "Save Details",
                  style: TextStyle(
                    fontSize: 17, // Match font size from earlier example
                  ),
                ),
              )

            ],
          ),
        ),
      ),
    );
  }

  Widget buildTextField({required TextEditingController controller, required String label, bool readOnly = false}) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      decoration: InputDecoration(labelText: label),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter $label';
        }
        return null;
      },
    );
  }

  Widget buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(labelText: label),
      value: value,
      items: items.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select $label';
        }
        return null;
      },
    );
  }
}
