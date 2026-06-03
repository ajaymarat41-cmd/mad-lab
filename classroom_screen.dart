import 'dart:async';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ClassroomScreen extends StatefulWidget {
  final String block;
  final String userEmail;
  final String role;
  final String action;

  const ClassroomScreen({
    super.key,
    required this.block,
    required this.userEmail,
    required this.role,
    required this.action,
  });

  @override
  State<ClassroomScreen> createState() => _ClassroomScreenState();
}

class _ClassroomScreenState extends State<ClassroomScreen> {
  Timer? timer;

  @override
  void initState() {
    super.initState();

    timer = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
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
    } catch (e) {
      return false;
    }
  }

  int remainingMinutes(String slot) {
    try {
      final parts = slot.split("-");
      final end = parts[1].trim();

      final p = end.split(":");

      int endHour = int.parse(p[0]);
      int endMinute = int.parse(p[1]);

      final now = DateTime.now();

      int current = now.hour * 60 + now.minute;
      int ending = endHour * 60 + endMinute;

      int remaining = ending - current;

      return remaining < 0 ? 0 : remaining;
    } catch (e) {
      return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, List<String>> floors = {
      "Floor 1": ["101", "102", "103", "104", "105"],
      "Floor 2": ["201", "202", "203", "204", "205"],
      "Floor 3": ["301", "302", "303", "304", "305"],
      "Floor 4": ["401", "402", "403", "404", "405"],
      "Floor 5": ["501", "502", "503", "504", "505"],
    };

    return Scaffold(
      backgroundColor: const Color(0xfff3f4f6),
      appBar: AppBar(backgroundColor: Colors.blue, title: Text(widget.block)),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("allocations")
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final allocations = snapshot.data!.docs;

          return ListView(
            padding: const EdgeInsets.all(10),
            children: floors.keys.map((floor) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: Text(
                      floor,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: floors[floor]!.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          childAspectRatio: 0.65,
                        ),
                    itemBuilder: (context, i) {
                      final room = floors[floor]![i];

                      QueryDocumentSnapshot? activeClass;

                      bool cancelled = false;
                      bool extraClass = false;

                      for (var doc in allocations) {
                        final data = doc.data() as Map<String, dynamic>;

                        bool sameRoom = data["room"] == room;

                        bool sameBlock = data["block"] == widget.block;

                        String today = DateTime.now().toString().split(" ")[0];

                        bool sameDay = data["date"] == today;

                        if (sameRoom &&
                            sameBlock &&
                            sameDay &&
                            isCurrentSlot(data["slot"] ?? "")) {
                          activeClass = doc;
                          cancelled = data["status"] == "cancelled";

                          extraClass = data["extraClass"] == true;

                          break;
                        }
                      }

                      bool occupied = activeClass != null && !cancelled;

                      String faculty = "";
                      String subject = "";
                      String section = "";
                      String slot = "";

                      if (activeClass != null) {
                        final data = activeClass.data() as Map<String, dynamic>;

                        faculty = data["facultyEmail"] ?? "";

                        subject = data["subject"] ?? "";

                        section = data["section"] ?? "";

                        slot = data["slot"] ?? "";

                        if (faculty.contains("@")) {
                          faculty = faculty.split("@")[0];
                        }
                      }

                      Color roomColor = Colors.green;

                      if (cancelled) {
                        roomColor = Colors.grey;
                      } else if (extraClass) {
                        roomColor = Colors.orange;
                      } else if (occupied) {
                        roomColor = Colors.red;
                      }

                      return Container(
                        decoration: BoxDecoration(
                          color: roomColor,
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 5),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  room,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const SizedBox(height: 5),

                                if (occupied)
                                  Text(
                                    faculty,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),

                                if (occupied)
                                  Text(
                                    subject,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),

                                if (occupied)
                                  Text(
                                    section,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                    ),
                                  ),

                                if (occupied)
                                  Text(
                                    "${remainingMinutes(slot)} min left",
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),

                                if (cancelled)
                                  const Text(
                                    "Cancelled",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),

                                if (extraClass)
                                  const Text(
                                    "Extra Class",
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 20),
                ],
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
