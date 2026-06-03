import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../main.dart';
import 'block_screen.dart';
import 'auditorium_screen.dart';
import 'faculty_schedule_page.dart';

class FacultyDashboard extends StatelessWidget {
  final String userEmail;
  final String role;

  const FacultyDashboard({
    super.key,
    required this.userEmail,
    required this.role,
  });

  // 🔴 LOGOUT
  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
      (route) => false,
    );
  }

  // 🔘 DASHBOARD BUTTON
  Widget dashboardButton({
    required String text,
    required IconData icon,
    required VoidCallback onTap,
    required Color color,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String facultyName = userEmail.split("@")[0];

    return Scaffold(
      backgroundColor: const Color(0xfff3f4f6),

      appBar: AppBar(
        backgroundColor: Colors.blue,
        elevation: 0,
        title: const Text(
          "Faculty Dashboard",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 15),

            // 👤 PROFILE CARD
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 8),
                ],
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.blue,
                    child: Text(
                      facultyName.isNotEmpty
                          ? facultyName[0].toUpperCase()
                          : "F",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    "Welcome $facultyName",
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 6),

                  const Text(
                    "Manage your classes and schedule",
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 📅 TODAY'S SCHEDULE
            dashboardButton(
              text: "Today's Schedule",
              icon: Icons.schedule,
              color: Colors.blue,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FacultySchedulePage(userEmail: userEmail),
                  ),
                );
              },
            ),

            const SizedBox(height: 18),

            // 📝 REQUEST EXTRA CLASS
            // 📝 REQUEST EXTRA CLASS
            dashboardButton(
              text: "Request Extra Class",
              icon: Icons.request_page,
              color: Colors.orange,
              onTap: () {
                final subjectController = TextEditingController();
                final sectionController = TextEditingController();
                String selectedSlot = "09:00-09:55";

                final slots = [
                  "09:00-09:55",
                  "10:00-10:55",
                  "11:00-11:55",
                  "12:00-12:55",
                  "02:00-02:55",
                  "03:00-03:55",
                  "04:00-04:55",
                  "05:00-05:55",
                ];

                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Request Extra Class"),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: subjectController,
                          decoration: const InputDecoration(
                            labelText: "Subject",
                          ),
                        ),

                        const SizedBox(height: 10),

                        TextField(
                          controller: sectionController,
                          decoration: const InputDecoration(
                            labelText: "Section",
                          ),
                        ),

                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: selectedSlot,
                          decoration: const InputDecoration(
                            labelText: "Required Time Slot",
                          ),
                          items: slots.map((slot) {
                            return DropdownMenuItem(
                              value: slot,
                              child: Text(slot),
                            );
                          }).toList(),
                          onChanged: (value) {
                            selectedSlot = value!;
                          },
                        ),
                      ],
                    ),

                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Cancel"),
                      ),

                      ElevatedButton(
                        onPressed: () async {
                          await FirebaseFirestore.instance
                              .collection("extra_class_requests")
                              .add({
                                "facultyEmail": userEmail,
                                "subject": subjectController.text.trim(),
                                "section": sectionController.text.trim(),
                                "requestedSlot": selectedSlot,
                                "status": "pending",
                                "createdAt": Timestamp.now(),
                              });

                          Navigator.pop(context);

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text("Request Sent To Admin"),
                            ),
                          );
                        },
                        child: const Text("Send"),
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 18),

            // 👀 VIEW CLASSROOMS
            dashboardButton(
              text: "View Classrooms",
              icon: Icons.visibility,
              color: Colors.green,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BlockScreen(
                      userEmail: userEmail,
                      role: role,
                      action: "view",
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 18),

            // 🎭 AUDITORIUM
            dashboardButton(
              text: "Auditorium",
              icon: Icons.account_balance,
              color: Colors.deepPurple,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AuditoriumScreen(
                      action: "view",
                      userEmail: userEmail,
                      role: role,
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
