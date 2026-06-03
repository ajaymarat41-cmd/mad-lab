import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../main.dart';
import 'classroom_screen.dart';
import 'auditorium_screen.dart';

class BlockScreen extends StatelessWidget {
  final String action;
  final String userEmail;
  final String role;

  const BlockScreen({
    super.key,
    required this.action,
    required this.userEmail,
    required this.role,
  });

  final List<String> blocks = const [
    "PG Block",
    "APS Block",
    "Science Block",
    "Mechanical Block",
    "PJ Block",
  ];

  // 🔴 LOGOUT
  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff3f4f6),

      appBar: AppBar(
        backgroundColor: Colors.blue,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),

        title: Text(
          action == "take" ? "Take Extra Class" : "View Classrooms",
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          IconButton(
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(18),

            child: Column(
              children: [
                const SizedBox(height: 10),

                Text(
                  action == "take"
                      ? "Select Block For Extra Class"
                      : "Available Classroom Blocks",
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 25),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),

                  itemCount: blocks.length + 1,

                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 15,
                    mainAxisSpacing: 15,
                    childAspectRatio: 0.90,
                  ),

                  itemBuilder: (context, index) {
                    // 🎭 AUDITORIUM
                    if (index == blocks.length) {
                      return blockCard(
                        context,
                        title: "Auditorium",
                        icon: Icons.mic,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AuditoriumScreen(
                                action: action,
                                userEmail: userEmail,
                                role: role,
                              ),
                            ),
                          );
                        },
                      );
                    }

                    // 🏫 BLOCK
                    final block = blocks[index];

                    return blockCard(
                      context,
                      title: block,
                      icon: Icons.school,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ClassroomScreen(
                              block: block,
                              userEmail: userEmail,
                              role: role,
                              action: action,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 🎴 BLOCK CARD
  Widget blockCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,

      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
        ),

        child: Padding(
          padding: const EdgeInsets.all(10),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.blue,

                child: Icon(icon, color: Colors.white, size: 32),
              ),

              const SizedBox(height: 12),

              Flexible(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
