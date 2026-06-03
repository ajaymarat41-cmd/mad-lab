import 'package:flutter/material.dart';
import 'audi_booking_screen.dart';

class AuditoriumScreen extends StatelessWidget {
  final String action; // "take" or "view"
  final String userEmail;
  final String role;

  const AuditoriumScreen({
    super.key,
    required this.action,
    required this.userEmail,
    required this.role,
  });

  // 🔴 LOGOUT
  void logout(BuildContext context) {
    Navigator.popUntil(context, (route) => route.isFirst);
  }

  // 👉 OPEN AUDI BOOKING
  void openAudi(BuildContext context, String audi) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AudiBookingScreen(audi: audi, userEmail: userEmail, role: role),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff3f4f6),

      appBar: AppBar(
        title: const Text("Auditorium"),
        backgroundColor: Colors.blue,
        actions: [
          TextButton(
            onPressed: () => logout(context),
            child: const Text("Logout", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),

      body: Column(
        children: [
          const SizedBox(height: 20),

          // 🔙 BACK BUTTON (ROLE BASED)
          TextButton(
            onPressed: () {
              Navigator.pop(context); // works like your HTML
            },
            child: Text(
              role == "faculty"
                  ? "⬅ Back to Blocks (Take)"
                  : "⬅ Back to Blocks (View)",
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            "Select Auditorium",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 30),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _audiCard(context, "Audi 1"),
              const SizedBox(width: 20),
              _audiCard(context, "Audi 2"),
            ],
          ),
        ],
      ),
    );
  }

  // 🎴 CARD
  Widget _audiCard(BuildContext context, String title) {
    return GestureDetector(
      onTap: () => openAudi(context, title),
      child: Container(
        width: 150,
        height: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 6)],
        ),
        child: Center(
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}
