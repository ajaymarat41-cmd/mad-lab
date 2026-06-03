import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class TimetablePage extends StatefulWidget {
  const TimetablePage({super.key});

  @override
  State<TimetablePage> createState() => _TimetablePageState();
}

class _TimetablePageState extends State<TimetablePage> {
  final facultyController = TextEditingController();

  final subjectController = TextEditingController();

  final sectionController = TextEditingController();

  String selectedBlock = "PG Block";

  String selectedRoom = "101";

  String selectedSlot = "09:00-09:55";

  bool isExtraClass = false;

  DateTime selectedDate = DateTime.now();

  final List<String> blocks = [
    "PG Block",
    "APS Block",
    "Science Block",
    "Mechanical Block",
  ];

  final List<String> rooms = [
    "101",
    "102",
    "103",
    "104",
    "105",
    "201",
    "202",
    "203",
    "204",
    "205",
    "301",
    "302",
    "303",
    "304",
    "305",
  ];

  final List<String> slots = [
    "09:00-09:55",
    "10:00-10:55",
    "11:00-11:55",
    "12:00-12:55",
    "02:00-2:55",
    "03:00-3:55",
    "04:00-4:55",
    "05:00-5:55",
  ];

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> allocateClass() async {
    if (facultyController.text.trim().isEmpty ||
        subjectController.text.trim().isEmpty ||
        sectionController.text.trim().isEmpty) {
      showMsg("Fill all fields");
      return;
    }

    String formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);

    final existing = await FirebaseFirestore.instance
        .collection("allocations")
        .where("date", isEqualTo: formattedDate)
        .where("slot", isEqualTo: selectedSlot)
        .where("room", isEqualTo: selectedRoom)
        .where("block", isEqualTo: selectedBlock)
        .where("status", isEqualTo: "active")

        .get();

    if (existing.docs.isNotEmpty) {
      showMsg("Room already allocated");
      return;
    }

    await FirebaseFirestore.instance.collection("allocations").add({
      "facultyEmail": facultyController.text.trim(),

      "subject": subjectController.text.trim(),

      "section": sectionController.text.trim(),

      "date": formattedDate,

      "slot": selectedSlot,

      "room": selectedRoom,

      "block": selectedBlock,

      "status": "active",

      "extraClass": isExtraClass,

      "createdAt": Timestamp.now(),
    });

    showMsg("Class Allocated");

    facultyController.clear();

    subjectController.clear();

    sectionController.clear();

    setState(() {
      isExtraClass = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff3f4f6),

      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text("Timetable Allocation"),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            TextField(
              controller: facultyController,

              decoration: const InputDecoration(
                labelText: "Faculty Email",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: subjectController,

              decoration: const InputDecoration(
                labelText: "Subject",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            TextField(
              controller: sectionController,

              decoration: const InputDecoration(
                labelText: "Section",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            InkWell(
              onTap: pickDate,

              child: Container(
                width: double.infinity,

                padding: const EdgeInsets.all(15),

                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),

                  borderRadius: BorderRadius.circular(5),
                ),

                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,

                  children: [
                    Text(
                      DateFormat('dd MMM yyyy').format(selectedDate),

                      style: const TextStyle(fontSize: 16),
                    ),

                    const Icon(Icons.calendar_month),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              initialValue: selectedBlock,

              items: blocks.map((block) {
                return DropdownMenuItem(value: block, child: Text(block));
              }).toList(),

              onChanged: (value) {
                setState(() {
                  selectedBlock = value!;
                });
              },

              decoration: const InputDecoration(
                labelText: "Select Block",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              initialValue: selectedRoom,

              items: rooms.map((room) {
                return DropdownMenuItem(value: room, child: Text(room));
              }).toList(),

              onChanged: (value) {
                setState(() {
                  selectedRoom = value!;
                });
              },

              decoration: const InputDecoration(
                labelText: "Select Room",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 15),

            DropdownButtonFormField<String>(
              initialValue: selectedSlot,

              items: slots.map((slot) {
                return DropdownMenuItem(value: slot, child: Text(slot));
              }).toList(),

              onChanged: (value) {
                setState(() {
                  selectedSlot = value!;
                });
              },

              decoration: const InputDecoration(
                labelText: "Select Time Slot",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 10),

            CheckboxListTile(
              value: isExtraClass,

              onChanged: (value) {
                setState(() {
                  isExtraClass = value!;
                });
              },

              title: const Text("Extra Class"),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton(
                onPressed: allocateClass,

                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),

                child: const Text(
                  "Allocate Class",

                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ),
            ),

            const SizedBox(height: 30),

            const Align(
              alignment: Alignment.centerLeft,

              child: Text(
                "Allocated Classes",

                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ),

            const SizedBox(height: 15),

            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("allocations")
                  .orderBy("createdAt", descending: true)
                  .snapshots(),

              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                if (docs.isEmpty) {
                  return const Text("No Allocations");
                }

                return ListView.builder(
                  shrinkWrap: true,

                  physics: const NeverScrollableScrollPhysics(),

                  itemCount: docs.length,

                  itemBuilder: (context, index) {
                    final data = docs[index];

                    return Card(
                      child: ListTile(
                        isThreeLine: true,
                        minVerticalPadding: 12,
                        contentPadding: const EdgeInsets.all(16),
                        title: Text(
                          "${data["subject"]} (${data["section"]})",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),

                        subtitle: Text(
                          "${data["facultyEmail"]}\n${data["date"] ?? "No Date"} • ${data["slot"]}",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        trailing: SizedBox(
                          width: 80,

                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,

                            children: [
                              Text("Room ${data["room"]}"),

                              if ((data.data() as Map<String, dynamic>)
                                      .containsKey("extra class") &&
                                  data["extraClass"] == true)
                                const Text(
                                  "Extra",

                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                              SizedBox(
                                height: 30,
                                width: 30,
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  iconSize: 20,
                                  onPressed: () async {
                                    await FirebaseFirestore.instance
                                        .collection("allocations")
                                        .doc(docs[index].id)
                                        .delete();
                                  },
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
