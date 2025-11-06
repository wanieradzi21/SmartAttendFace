import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SaveDetails {
  // Method to save all student details and subject registration together
  Future<void> saveStudentDetailsWithSubjects({
    required String fullName,
    required String ICNum,
    required String phoneNumber,
    required String matricNumber,
    required String year,
    required String section,
    required String gender,
    required String course,
    required String faculty,
    String? photoUrl, // Optional photo URL
    required List<Map<String, String>> selectedSubjects,  // List of subjects with details
  }) async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        // Save all data to a single document in the 'students' collection
        await FirebaseFirestore.instance.collection('students').doc(user.uid).set({
          'fullName': fullName,
          'ICNum': ICNum,
          'phoneNumber': phoneNumber,
          'matricNumber': matricNumber,
          'year': year,
          'section': section,
          'gender': gender,
          'course': course,
          'faculty': faculty,
          'photoUrl': photoUrl,
          'email': user.email,  // Store email as well for identification
          'subjects': selectedSubjects,  // Store subjects as a list of maps
          'timestamp': FieldValue.serverTimestamp(),  // Optional: add a timestamp
        });
      }
    } catch (e) {
      print("Error saving student details and subjects: $e");
      rethrow;
    }
  }
}
