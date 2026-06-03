import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AudiBookingScreen extends StatefulWidget {
  final String audi;
  final String userEmail;
  final String role;

  const AudiBookingScreen({
    super.key,
    required this.audi,
    required this.userEmail,
    required this.role,
  });

  @override
  State<AudiBookingScreen> createState() => _AudiBookingScreenState();
}

class _AudiBookingScreenState extends State<AudiBookingScreen> {
  String selectedDate = DateTime.now().toIso8601String().split("T")[0];

  final List<String> slots = [
    "09:00 - 10:00",
    "10:00 - 11:00",
    "11:00 - 12:00",
    "01:00 - 02:00",
    "02:00 - 03:00",
  ];

  // 📅 PICK DATE
  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked.toIso8601String().split("T")[0];
      });
    }
  }

  // 🔥 BOOK SLOT
  Future<void> bookSlot(String slot) async {
    if (widget.role != "faculty") {
      showMsg("Only faculty can book");
      return;
    }

    String docId = "${widget.audi}_${selectedDate}_$slot";

    final docRef = FirebaseFirestore.instance
        .collection("audi_bookings")
        .doc(docId);

    final doc = await docRef.get();

    if (doc.exists) {
      showMsg("Already booked!");
      return;
    }

    await docRef.set({
      "audi": widget.audi,
      "date": selectedDate,
      "slot": slot,
      "bookedBy": widget.userEmail,
      "timestamp": FieldValue.serverTimestamp(),
    });

    showMsg("Booked successfully");
  }

  // ❌ CANCEL SLOT
  Future<void> cancelSlot(String slot, String bookedBy) async {
    if (widget.role != "faculty") return;

    if (bookedBy != widget.userEmail) {
      showMsg("You cannot cancel others booking!");
      return;
    }

    String docId = "${widget.audi}_${selectedDate}_$slot";

    await FirebaseFirestore.instance
        .collection("audi_bookings")
        .doc(docId)
        .delete();

    showMsg("Booking cancelled");
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("${widget.audi} Booking")),

      body: Column(
        children: [
          const SizedBox(height: 10),

          // 📅 DATE
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Date: $selectedDate"),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: pickDate,
                child: const Text("Select Date"),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // 🔥 REALTIME SLOT LIST
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("audi_bookings")
                  .where("audi", isEqualTo: widget.audi)
                  .where("date", isEqualTo: selectedDate)
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var docs = snapshot.data!.docs;

                return ListView(
                  children: slots.map((slot) {
                    var booking = docs.where((d) => d["slot"] == slot).toList();

                    bool isBooked = booking.isNotEmpty;
                    String bookedBy = isBooked ? booking.first["bookedBy"] : "";

                    bool isMyBooking = bookedBy == widget.userEmail;

                    return GestureDetector(
                      onTap: () {
                        if (!isBooked) {
                          bookSlot(slot);
                        } else if (isMyBooking) {
                          cancelSlot(slot, bookedBy);
                        } else {
                          showMsg("Already booked by another faculty");
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: isBooked ? Colors.red : Colors.green,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              slot,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (isBooked)
                              Text(
                                "Faculty: $bookedBy",
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            if (isMyBooking)
                              const Text(
                                "(Tap to cancel)",
                                style: TextStyle(
                                  color: Colors.white60,
                                  fontSize: 11,
                                ),
                              ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
