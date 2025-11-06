import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_attendface/screens/signin_screen.dart';
import 'package:smart_attendface/screens/home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Attendface',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // Use StreamBuilder to listen for auth changes and show the appropriate screen
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // If the user is logged in, go to HomeScreen; otherwise, go to SignInScreen
          if (snapshot.connectionState == ConnectionState.waiting) {
            // Show loading indicator while waiting for authentication state
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasData) {
            return const SignInScreen();
          } else {
            return const HomeScreen();
          }
        },
      ),
    );
  }
}
