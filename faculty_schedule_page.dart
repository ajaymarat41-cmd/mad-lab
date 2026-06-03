import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FacultySchedulePage extends StatefulWidget {
  final String userEmail;

  const FacultySchedulePage({super.key, required this.userEmail});

  @override
  State<FacultySchedulePage> createState() => _FacultySchedulePageState();
}

class _FacultySchedulePageState extends State<FacultySchedulePage> {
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

  String getTodayDate() {
    return DateTime.now().toString().split(" ")[0];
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
    String today = getTodayDate();

    return Scaffold(
      backgroundColor: const Color(0xfff3f4f6),

      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text("Today's Schedule"),
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection("allocations")
            .where("facultyEmail", isEqualTo: widget.userEmail)
            .where("date", isEqualTo: today)
            .snapshots(),

        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(
              child: Text(
                "No Classes Today",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),

            itemCount: docs.length,

            itemBuilder: (context, index) {
              final data = docs[index];

              bool cancelled = data["status"] == "cancelled";

              bool active = isCurrentSlot(data["slot"] ?? "");

              bool extraClass = data["extraClass"] == true;

              Color cardColor = Colors.white;

              if (cancelled) {
                cardColor = Colors.grey.shade300;
              } else if (extraClass) {
                cardColor = Colors.orange.shade100;
              } else if (active) {
                cardColor = Colors.green.shade100;
              }

              return Card(
                color: cardColor,

                margin: const EdgeInsets.only(bottom: 15),

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),

                child: Padding(
                  padding: const EdgeInsets.all(15),

                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              data["subject"] ?? "",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),

                          if (extraClass)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.orange,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                "EXTRA",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 11,
                                ),
                              ),
                            ),

                          const SizedBox(width: 8),

                          if (active)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Text(
                                "LIVE",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Text(
                        "Section: ${data["section"] ?? ""}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      Text(
                        "Room: ${data["room"] ?? ""} (${data["block"] ?? ""})",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      Text(
                        "Time: ${data["slot"] ?? ""}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      if (active)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            "${remainingMinutes(data["slot"] ?? "")} min remaining",
                            style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),

                      const SizedBox(height: 15),

                      if (!cancelled)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              await FirebaseFirestore.instance
                                  .collection("allocations")
                                  .doc(docs[index].id)
                                  .update({"status": "cancelled"});

                              if (mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text("Class Cancelled"),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                            ),
                            child: const Text(
                              "Not Taking",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),

                      if (cancelled)
                        const Text(
                          "Class Cancelled",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
