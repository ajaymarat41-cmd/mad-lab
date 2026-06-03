import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddClassroomPage extends StatefulWidget {
  const AddClassroomPage({super.key});

  @override
  State<AddClassroomPage> createState() => _AddClassroomPageState();
}

class _AddClassroomPageState extends State<AddClassroomPage> {
  final roomController = TextEditingController();
  final sectionController = TextEditingController();

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  Future<void> addRoom() async {
    String room = roomController.text.trim();
    String section = sectionController.text.trim();

    if (room.isEmpty || section.isEmpty) {
      showMsg("Fill all fields");
      return;
    }

    try {
      final existing = await FirebaseFirestore.instance
          .collection("classrooms")
          .where("room", isEqualTo: room)
          .get();

      if (existing.docs.isNotEmpty) {
        showMsg("Classroom already exists");
        return;
      }

      await FirebaseFirestore.instance.collection("classrooms").add({
        "room": room,
        "section": section,
        "status": "empty",
        "createdAt": Timestamp.now(),
      });

      showMsg("Classroom Added Successfully");

      roomController.clear();
      sectionController.clear();
    } catch (e) {
      showMsg("Error: $e");
    }
  }

  @override
  void dispose() {
    roomController.dispose();
    sectionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff3f4f6),

      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text(
          "Add Classroom",
          style: TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Container(
            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                ),
              ],
            ),

            child: Column(
              children: [
                const Text(
                  "Add New Classroom",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 25),

                TextField(
                  controller: roomController,
                  keyboardType: TextInputType.number,

                  decoration: const InputDecoration(
                    labelText: "Room Number",
                    prefixIcon: Icon(Icons.meeting_room),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 15),

                TextField(
                  controller: sectionController,

                  decoration: const InputDecoration(
                    labelText: "Section",
                    prefixIcon: Icon(Icons.class_),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 25),

                SizedBox(
                  width: double.infinity,
                  height: 55,

                  child: ElevatedButton(
                    onPressed: addRoom,

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),

                    child: const Text(
                      "Add Classroom",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}