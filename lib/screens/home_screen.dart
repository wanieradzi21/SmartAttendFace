import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:smart_attendface/screens/signin_screen.dart';
import 'package:smart_attendface/screens/student_details_screen.dart';
import 'package:smart_attendface/screens/AttendanceRecordsScreen.dart';

import 'SubjectRegistration.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Home"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              FirebaseAuth.instance.signOut().then((value) {
                print("Signed Out");
                Navigator.pushReplacement(
                    context, MaterialPageRoute(builder: (context) => SignInScreen()));
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.3, // Adjusts button height
          ),
          children: [
            buildHomeButton(Icons.schedule, "Class Schedule", () {
              // Handle Class Schedule button action
            }),
            buildHomeButton(Icons.app_registration, "Subject Registration", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => SubjectRegistration()),
              );
              // Handle Subject Registration button action
            }),
            buildHomeButton(Icons.person, "Student Details", () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const StudentDetailsScreen()),
              );
            }),
            buildHomeButton(Icons.list_alt, "Attendance Records", () {
              // Navigate to the Attendance Records screen
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AttendanceRecordsScreen()),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget buildHomeButton(IconData icon, String label, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.deepPurple, Colors.purpleAccent], // Purple gradient
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16), // Rounded corners
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent, // Transparent to show gradient
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(16),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 35, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize:17,color: Colors.white,
                  fontWeight:FontWeight.normal),
            ),
          ],
        ),
      ),
    );
  }


}
