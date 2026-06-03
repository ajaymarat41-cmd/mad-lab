import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'screens/signup.dart';
import 'screens/faculty_dashboard.dart';
import 'screens/student_dashboard.dart';
import 'screens/admin_dashboard.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,

      home: const AuthCheck(),
    );
  }
}

// ✅ AUTO LOGIN CHECK
class AuthCheck extends StatelessWidget {
  const AuthCheck({super.key});

  final String adminEmail = "admin@bmsce.ac.in";

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),

      builder: (context, snapshot) {
        // ⏳ LOADING
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // ❌ NOT LOGGED IN
        if (!snapshot.hasData) {
          return LoginPage();
        }

        final user = snapshot.data!;

        // 🔴 ADMIN
        if (user.email == adminEmail) {
          return const AdminDashboard();
        }

        // 🔥 ROLE CHECK
        return FutureBuilder<QuerySnapshot>(
          future: FirebaseFirestore.instance
              .collection("users")
              .where("email", isEqualTo: user.email)
              .get(),

          builder: (context, roleSnapshot) {
            if (!roleSnapshot.hasData) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (roleSnapshot.data!.docs.isEmpty) {
              return LoginPage();
            }

            String role = roleSnapshot.data!.docs.first["role"];

            // 👨‍🏫 FACULTY
            if (role == "faculty") {
              return FacultyDashboard(userEmail: user.email!, role: "faculty");
            }

            // 🎓 STUDENT
            return StudentDashboard(userEmail: user.email!, role: "student");
          },
        );
      },
    );
  }
}

// 🔐 LOGIN PAGE
class LoginPage extends StatelessWidget {
  LoginPage({super.key});

  final TextEditingController emailController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  final String adminEmail = "admin@bmsce.ac.in";

  final String adminPassword = "admin123";

  // 🔥 MESSAGE
  void showMsg(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,

          style: const TextStyle(color: Colors.white, fontSize: 16),
        ),

        backgroundColor: Colors.black87,

        behavior: SnackBarBehavior.floating,

        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).size.height - 120,

          left: 20,
          right: 20,
        ),

        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),

        duration: const Duration(seconds: 2),
      ),
    );
  }

  // 🔐 LOGIN
  Future<void> login(BuildContext context) async {
    String email = emailController.text.trim();

    String password = passwordController.text.trim();

    // ❌ EMPTY CHECK
    if (email.isEmpty || password.isEmpty) {
      showMsg(context, "Enter all fields");

      return;
    }

    // 🔴 ADMIN LOGIN
    if (email == adminEmail && password == adminPassword) {
      Navigator.pushReplacement(
        context,

        MaterialPageRoute(builder: (_) => const AdminDashboard()),
      );

      return;
    }

    try {
      // 🔥 FIREBASE LOGIN
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 🔥 GET USER ROLE
      final userData = await FirebaseFirestore.instance
          .collection("users")
          .where("email", isEqualTo: email)
          .get();

      if (userData.docs.isEmpty) {
        showMsg(context, "User data not found");

        return;
      }

      String role = userData.docs.first["role"];

      // 👨‍🏫 FACULTY
      if (role == "faculty") {
        Navigator.pushReplacement(
          context,

          MaterialPageRoute(
            builder: (_) => FacultyDashboard(userEmail: email, role: "faculty"),
          ),
        );
      }
      // 🎓 STUDENT
      else {
        Navigator.pushReplacement(
          context,

          MaterialPageRoute(
            builder: (_) => StudentDashboard(userEmail: email, role: "student"),
          ),
        );
      }
    } on FirebaseAuthException catch (e) {
      showMsg(context, e.message ?? "Login Failed");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,

      backgroundColor: const Color(0xfff3f4f6),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // 🔵 HEADER
              Container(
                width: double.infinity,

                padding: const EdgeInsets.symmetric(vertical: 30),

                color: Colors.blue,

                child: Column(
                  children: [
                    // 🏫 LOGO
                    Image.asset("assets/images/bmsce-logo.png", height: 80),

                    const SizedBox(height: 12),

                    const Text(
                      "BMSCE - Empty Classroom Tracker",

                      textAlign: TextAlign.center,

                      style: TextStyle(
                        color: Colors.white,

                        fontSize: 24,

                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 50),

              // 📦 LOGIN CARD
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),

                child: Container(
                  padding: const EdgeInsets.all(25),

                  decoration: BoxDecoration(
                    color: Colors.white,

                    borderRadius: BorderRadius.circular(18),

                    boxShadow: const [
                      BoxShadow(color: Colors.black12, blurRadius: 8),
                    ],
                  ),

                  child: Column(
                    children: [
                      const Text(
                        "Login",

                        style: TextStyle(
                          fontSize: 30,

                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 30),

                      // 📧 EMAIL
                      TextField(
                        controller: emailController,

                        decoration: InputDecoration(
                          hintText: "Email",

                          prefixIcon: const Icon(Icons.email),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // 🔑 PASSWORD
                      TextField(
                        controller: passwordController,

                        obscureText: true,

                        decoration: InputDecoration(
                          hintText: "Password",

                          prefixIcon: const Icon(Icons.lock),

                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // 🔘 LOGIN BUTTON
                      SizedBox(
                        width: double.infinity,

                        height: 55,

                        child: ElevatedButton(
                          onPressed: () => login(context),

                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue,

                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),

                          child: const Text(
                            "Login",

                            style: TextStyle(
                              fontSize: 20,

                              color: Colors.white,

                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 18),

                      // 🆕 SIGNUP
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) => const SignupPage(),
                            ),
                          );
                        },

                        child: const Text(
                          "Create New Account",

                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
