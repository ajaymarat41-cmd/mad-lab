import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../main.dart';

// 🔴 CONFIRM LOGOUT
void confirmLogout(BuildContext context) {
  showDialog(
    context: context,

    builder: (_) => AlertDialog(
      title: const Text("Logout"),

      content: const Text("Are you sure you want to logout?"),

      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),

      actions: [
        // ❌ CANCEL
        TextButton(
          onPressed: () {
            Navigator.pop(context);
          },

          child: const Text("Cancel"),
        ),

        // 🔴 LOGOUT
        TextButton(
          onPressed: () async {
            Navigator.pop(context);

            await logout(context);
          },

          child: const Text(
            "Logout",

            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    ),
  );
}

// 🔴 REAL LOGOUT
Future<void> logout(BuildContext context) async {
  await FirebaseAuth.instance.signOut();

  Navigator.pushAndRemoveUntil(
    context,

    MaterialPageRoute(builder: (_) => LoginPage()),

    (route) => false,
  );
}
