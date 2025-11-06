import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SubjectRegistration extends StatefulWidget {
  @override
  _SubjectRegistrationState createState() => _SubjectRegistrationState();
}

class _SubjectRegistrationState extends State<SubjectRegistration> {
  final List<String> semesters = ["Semester 1", "Semester 2"];

  String? selectedSemester;
  List<Map<String, String>> availableSubjects = [];
  List<String> selectedSubjects = [];

  // Subject data for different year/semester combinations
  Map<String, List<Map<String, String>>> subjectsByYearAndSemester = {
    "Year 1 Semester 1": [
      {"code": "CS101", "name": "Intro to Computer Science", "lecturer": "Dr. Smith"},
      {"code": "MATH101", "name": "Calculus I", "lecturer": "Prof. Johnson"},
    ],
    "Year 1 Semester 2": [
      {"code": "CS102", "name": "Data Structures", "lecturer": "Dr. Brown"},
      {"code": "MATH102", "name": "Calculus II", "lecturer": "Prof. Lee"},
    ],
    "Year 2 Semester 1": [
      {"code": "CS201", "name": "Algorithms", "lecturer": "Dr. Green"},
      {"code": "MATH201", "name": "Linear Algebra", "lecturer": "Prof. White"},
    ],
    "Year 2 Semester 2": [
      {"code": "CS202", "name": "Computer Networks", "lecturer": "Dr. Black"},
      {"code": "MATH202", "name": "Differential Equations", "lecturer": "Prof. Blue"},
    ],
    "Year 3 Semester 1": [
      {"code": "CS301", "name": "Operating Systems", "lecturer": "Dr. Red"},
      {"code": "MATH301", "name": "Discrete Mathematics", "lecturer": "Prof. Grey"},
    ],
    "Year 3 Semester 2": [
      {"code": "CS302", "name": "Database Systems", "lecturer": "Dr. Yellow"},
      {"code": "MATH302", "name": "Statistics", "lecturer": "Prof. Violet"},
    ],
  };

  // User information to be fetched from Firestore
  String? fullName;
  String? matricNumber;
  String? userYear;
  List<Map<String, String>> savedSubjects = [];

  @override
  void initState() {
    super.initState();
    _loadStudentData();
  }

  Future<void> _loadStudentData() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentSnapshot doc = await FirebaseFirestore.instance
          .collection('students')
          .doc(user.uid)
          .get();

      if (doc.exists) {
        setState(() {
          fullName = doc['fullName'];
          matricNumber = doc['matricNumber'];
          userYear = doc['year']; // Assuming 'year' is stored in the Firestore document
          savedSubjects = List<Map<String, String>>.from(doc['selectedSubjects'] ?? []);
        });
      }
    }
  }

  void updateAvailableSubjects() {
    // Combine subjects from all years for the selected semester
    List<Map<String, String>> allAvailableSubjects = [];
    for (String year in ["Year 1", "Year 2", "Year 3"]) {
      String key = "$year $selectedSemester";
      allAvailableSubjects.addAll(subjectsByYearAndSemester[key] ?? []);
    }

    // Filter out subjects that the student has already registered for
    setState(() {
      availableSubjects = allAvailableSubjects.where((subject) {
        return !savedSubjects.any((savedSubject) => savedSubject['code'] == subject['code']);
      }).toList();
    });
  }

  Future<void> _saveSubjects() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      try {
        // Save only selected subject codes for simplicity
        List<Map<String, String>> selectedSubjectDetails = availableSubjects
            .where((subject) => selectedSubjects.contains(subject['code']))
            .toList();

        await FirebaseFirestore.instance
            .collection('students')
            .doc(user.uid)
            .update({
          'selectedSubjects': selectedSubjectDetails,
        });

        // Show a SnackBar with the success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Subject registration success")),
        );
      } catch (e) {
        print("Failed to save subjects: $e");
        // Show a SnackBar with an error message if saving fails
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Failed to save subjects. Please try again.")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Subject Registration'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Display saved student information
            Text("Student Name: ${fullName ?? 'Loading...'}"),
            Text("Matric Number: ${matricNumber ?? 'Loading...'}"),
            Text("Year: ${userYear ?? 'Loading...'}"), // Show the year selected for the user
            SizedBox(height: 16),

            // Only show Semester dropdown
            DropdownButton<String>(
              hint: Text("Select Semester"),
              value: selectedSemester,
              onChanged: (value) {
                setState(() {
                  selectedSemester = value;
                  updateAvailableSubjects();
                });
              },
              items: semesters.map((semester) {
                return DropdownMenuItem(
                  value: semester,
                  child: Text(semester),
                );
              }).toList(),
            ),
            SizedBox(height: 20),

            // Display available subjects
            Text("Available Subjects:", style: TextStyle(fontSize: 18)),
            Expanded(
              child: ListView.builder(
                itemCount: availableSubjects.length,
                itemBuilder: (context, index) {
                  final subject = availableSubjects[index];
                  return CheckboxListTile(
                    title: Text("${subject['code']} - ${subject['name']}"),
                    subtitle: Text("Lecturer: ${subject['lecturer']}"),
                    value: selectedSubjects.contains(subject['code']),
                    onChanged: (bool? value) {
                      setState(() {
                        if (value == true) {
                          selectedSubjects.add(subject['code']!);
                        } else {
                          selectedSubjects.remove(subject['code']!);
                        }
                      });
                    },
                  );
                },
              ),
            ),

            // Button to save selected subjects
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: Size(210, 50), // Width and height
                foregroundColor: Colors.white,
                backgroundColor: Colors.purpleAccent,
                disabledForegroundColor: Colors.grey.withOpacity(0.38),
                disabledBackgroundColor: Colors.grey.withOpacity(0.12),
              ),
              onPressed: _saveSubjects,
              child: Text(
                  "Register Subjects",
                style: TextStyle(
                  fontSize: 18, // Set the desired font size
                ),
              ),
            )

          ],
        ),
      ),
    );
  }
}
