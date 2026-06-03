import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../main.dart';
import 'add_classroom_page.dart';
import 'timetable_page.dart';
import 'classroom_screen.dart';
import 'block_screen.dart';
import 'report_page.dart';

class AdminDashboard extends StatelessWidget {
  const AdminDashboard({super.key});

  Future<void> logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginPage()),
      (route) => false,
    );
  }

  bool isCurrentSlot(String slot) {
    try {
      final now = TimeOfDay.now();

      final parts = slot.split("-");

      final start = parts[0].trim();
      final end = parts[1].trim();

      TimeOfDay parse(String t) {
        final p = t.split(":");

        return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
      }

      final s = parse(start);
      final e = parse(end);

      int nowMin = now.hour * 60 + now.minute;
      int startMin = s.hour * 60 + s.minute;
      int endMin = e.hour * 60 + e.minute;

      return nowMin >= startMin && nowMin <= endMin;
    } catch (_) {
      return false;
    }
  }

  Future<Map<String, int>> getStats() async {
    final users = await FirebaseFirestore.instance.collection("users").get();

    final allocations = await FirebaseFirestore.instance
        .collection("allocations")
        .get();

    int activeAllocations = 0;

    String today = DateTime.now().toString().split(" ")[0];

    for (var doc in allocations.docs) {
      final data = doc.data();

      bool sameDay = data["date"] == today;

      bool cancelled = data["status"] == "cancelled";

      bool activeSlot = isCurrentSlot(data["slot"] ?? "");

      if (sameDay && !cancelled && activeSlot) {
        activeAllocations++;
      }
    }

    return {"users": users.docs.length, "allocations": activeAllocations};
  }

  Widget statCard({
    required String title,
    required int value,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      width: 160,
      height: 160,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8)],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 45),
          const SizedBox(height: 15),
          Text(
            value.toString(),
            style: const TextStyle(
              fontSize: 32,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget dashboardButton({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: Colors.white),
        label: Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff3f4f6),

      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.blue,
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          IconButton(
            onPressed: () => logout(context),
            icon: const Icon(Icons.logout, color: Colors.white),
          ),
        ],
      ),

      body: FutureBuilder<Map<String, int>>(
        future: getStats(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Admin Analytics",
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 25),

                Center(
                  child: Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: [
                      statCard(
                        title: "Users",
                        value: data["users"]!,
                        color: Colors.blue,
                        icon: Icons.people,
                      ),
                      statCard(
                        title: "Live Allocations",
                        value: data["allocations"]!,
                        color: Colors.orange,
                        icon: Icons.schedule,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                dashboardButton(
                  title: "Add Classroom",
                  icon: Icons.add_business,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AddClassroomPage()),
                    );
                  },
                ),

                const SizedBox(height: 15),

                dashboardButton(
                  title: "Extra Class Requests",
                  icon: Icons.request_page,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => Scaffold(
                          appBar: AppBar(
                            title: const Text("Extra Class Requests"),
                            backgroundColor: Colors.blue,
                          ),
                          body: StreamBuilder<QuerySnapshot>(
                            stream: FirebaseFirestore.instance
                                .collection("extra_class_requests")
                                .orderBy("createdAt", descending: true)
                                .snapshots(),
                            builder: (context, snapshot) {
                              if (!snapshot.hasData) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }

                              final docs = snapshot.data!.docs;

                              if (docs.isEmpty) {
                                return const Center(
                                  child: Text("No Requests Found"),
                                );
                              }

                              return ListView.builder(
                                itemCount: docs.length,
                                itemBuilder: (context, index) {
                                  final data =
                                      docs[index].data()
                                          as Map<String, dynamic>;

                                  return Card(
                                    margin: const EdgeInsets.all(10),
                                    child: ListTile(
                                      leading: const Icon(Icons.person),
                                      title: Text(data["facultyEmail"] ?? ""),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Subject: ${data["subject"] ?? ""}",
                                          ),
                                          Text(
                                            "Section: ${data["section"] ?? ""}",
                                          ),
                                          Text(
                                            "Slot: ${data["requestedSlot"] ?? ""}",
                                          ),
                                          Text("Status: ${data["status"]}"),
                                        ],
                                      ),

                                      trailing: data["status"] == "pending"
                                          ? ElevatedButton(
                                              onPressed: () async {
                                                await FirebaseFirestore.instance
                                                    .collection(
                                                      "extra_class_requests",
                                                    )
                                                    .doc(docs[index].id)
                                                    .update({
                                                      "status": "approved",
                                                    });

                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  const SnackBar(
                                                    content: Text(
                                                      "Request Approved",
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: const Text("Approve"),
                                            )
                                          : const Text(
                                              "Approved",
                                              style: TextStyle(
                                                color: Colors.green,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 15),

                dashboardButton(
                  title: "Allocate Timetable",
                  icon: Icons.schedule,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const TimetablePage()),
                    );
                  },
                ),

                const SizedBox(height: 15),

                dashboardButton(
                  title: "View Classrooms",
                  icon: Icons.visibility,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlockScreen(
                          action: "view",
                          userEmail: "admin@bmsce.ac.in",
                          role: "admin",
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 15),

                dashboardButton(
                  title: "Download Report",
                  icon: Icons.picture_as_pdf,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => ReportPage()),
                    );
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
