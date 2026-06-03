import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({super.key});

  Future<void> generatePdf() async {
    final pdf = pw.Document();

    final snapshot = await FirebaseFirestore.instance
        .collection("allocations")
        .get();

    pdf.addPage(
      pw.MultiPage(
        build: (context) => [
          pw.Text(
            "Classroom Allocation Report",
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),

          pw.SizedBox(height: 20),

          pw.Table.fromTextArray(
            headers: [
              'Faculty',
              'Subject',
              'Section',
              'Block',
              'Room',
              'Date',
              'Slot',
              'Status',
            ],
            data: snapshot.docs.map((doc) {
              final data = doc.data();

              return [
                data["facultyEmail"] ?? "",
                data["subject"] ?? "",
                data["section"] ?? "",
                data["block"] ?? "",
                data["room"] ?? "",
                data["date"] ?? "",
                data["slot"] ?? "",
                data["status"] ?? "",
              ];
            }).toList(),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(onLayout: (format) async => pdf.save());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff3f4f6),

      appBar: AppBar(
        backgroundColor: Colors.blue,
        title: const Text("Allocation Report"),

        actions: [
          IconButton(icon: const Icon(Icons.download), onPressed: generatePdf),
        ],
      ),

      body: StreamBuilder<QuerySnapshot>(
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
            return const Center(child: Text("No Reports Available"));
          }

          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SingleChildScrollView(
              child: DataTable(
                headingRowColor: MaterialStateProperty.all(
                  Colors.blue.shade100,
                ),

                border: TableBorder.all(color: Colors.black26),

                columns: const [
                  DataColumn(label: Text("Faculty")),
                  DataColumn(label: Text("Subject")),
                  DataColumn(label: Text("Section")),
                  DataColumn(label: Text("Block")),
                  DataColumn(label: Text("Room")),
                  DataColumn(label: Text("Date")),
                  DataColumn(label: Text("Start")),
                  DataColumn(label: Text("End")),
                  DataColumn(label: Text("Status")),
                ],

                rows: docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  String slot = data["slot"]?.toString() ?? "";

                  List<String> parts = slot.split("-");

                  String startTime = parts.isNotEmpty ? parts[0].trim() : "";

                  String endTime = parts.length > 1 ? parts[1].trim() : "";

                  return DataRow(
                    cells: [
                      DataCell(Text(data["facultyEmail"] ?? "")),
                      DataCell(Text(data["subject"] ?? "")),
                      DataCell(Text(data["section"] ?? "")),
                      DataCell(Text(data["block"] ?? "")),
                      DataCell(Text(data["room"] ?? "")),
                      DataCell(Text(data["date"] ?? "")),
                      DataCell(Text(startTime)),
                      DataCell(Text(endTime)),
                      DataCell(Text(data["status"] ?? "")),
                    ],
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}
