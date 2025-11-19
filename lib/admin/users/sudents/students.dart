import 'dart:io';

import 'package:app6/admin/object/buttomprofileuser.dart';
import 'package:app6/profile/profile.dart';
import 'package:app6/services/databaseconection.dart';
import 'package:app6/widget/palete.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' as excel;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

class PaleteStudent extends StatefulWidget {
  final String cuTitel;
  const PaleteStudent({super.key, required this.cuTitel});

  @override
  State<PaleteStudent> createState() => _PaleteUsersState();
}

class _PaleteUsersState extends State<PaleteStudent> {
  final List<QueryDocumentSnapshot> data = [];
  String? selectedSection;
  String? selectedGroup;

  Map<String, Map<String, Map<String, List<QueryDocumentSnapshot>>>>
  groupedData = {};
  List<QueryDocumentSnapshot> ungroupedUsers = [];

  @override
  Widget build(BuildContext context) {
    return Material(
      child: SingleChildScrollView(
        child: Palete(
          cuTitel: "Student",
          child: SingleChildScrollView(
            child: Column(
              children: [
                FutureBuilder<List<QueryDocumentSnapshot>>(
                  future: Future.wait([
                    getUsers(role: "Student", data: data),
                    getUsers(role: "Student_Admin", data: data),
                  ]).then((results) => results.expand((e) => e).toList()),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (!snapshot.hasData || snapshot.data!.isEmpty) {
                      return const Center(child: Text("No Student found"));
                    }

                    // Grouping the users
                    groupedData = {};
                    for (var doc in snapshot.data!) {
                      final user = doc.data() as Map<String, dynamic>;
                      final section = user['section'];
                      final group = user['group'];
                      final academicYear = user['academicYear'];
                      if (section != null &&
                          group != null &&
                          academicYear != null) {
                        groupedData.putIfAbsent(academicYear, () => {});
                        groupedData[academicYear]!.putIfAbsent(
                          section,
                          () => {},
                        );
                        groupedData[academicYear]![section]!.putIfAbsent(
                          group,
                          () => [],
                        );
                        groupedData[academicYear]![section]![group]!.add(doc);
                      }
                    }

                    // UI with nested ExpansionTiles
                    return Column(
                      children:
                          groupedData.entries.map((academicYearEntry) {
                            final academicYear = academicYearEntry.key;
                            final sections = academicYearEntry.value;

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: const Color(0xFF50C2C9),
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: ExpansionTile(
                                title: Text(
                                  "Academic Year: $academicYear",
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF50C2C9),
                                  ),
                                ),
                                children:
                                    sections.entries.map((sectionEntry) {
                                      final section = sectionEntry.key;
                                      final groups = sectionEntry.value;

                                      return Container(
                                        margin: const EdgeInsets.only(
                                          bottom: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: const Color(0xFF50C2C9),
                                            width: 2,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: ExpansionTile(
                                          title: Text(
                                            "Section: $section",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF50C2C9),
                                            ),
                                          ),
                                          children:
                                              groups.entries.map((groupEntry) {
                                                final group = groupEntry.key;
                                                final users = groupEntry.value;

                                                return Container(
                                                  margin: const EdgeInsets.only(
                                                    bottom: 10,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                      color: const Color(
                                                        0xFF50C2C9,
                                                      ),
                                                      width: 2,
                                                    ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          10,
                                                        ),
                                                  ),
                                                  child: ExpansionTile(
                                                    title: Text(
                                                      "Group: $group",
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: Color(
                                                          0xFF50C2C9,
                                                        ),
                                                      ),
                                                    ),
                                                    children:
                                                        users.map((doc) {
                                                          final user =
                                                              doc.data()
                                                                  as Map<
                                                                    String,
                                                                    dynamic
                                                                  >;
                                                          return Buttomprofileuser(
                                                            nameUser:
                                                                user['full_name'],
                                                            Email:
                                                                user['email'],
                                                            Phone:
                                                                user['phone'],
                                                            Role: user['role'],
                                                            asset:
                                                                'images/student.png',
                                                            okPress: () async {
                                                              await FirebaseFirestore
                                                                  .instance
                                                                  .collection(
                                                                    'users',
                                                                  )
                                                                  .doc(doc.id)
                                                                  .delete();
                                                              setState(() {});
                                                            },
                                                            onPressed: () {
                                                              Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder:
                                                                      (
                                                                        context,
                                                                      ) => Profile(
                                                                        Full_Name:
                                                                            user['full_name'],
                                                                        namebutton:
                                                                            '',
                                                                        Role:
                                                                            user['role'],
                                                                      ),
                                                                ),
                                                              );
                                                            },
                                                          );
                                                        }).toList(),
                                                  ),
                                                );
                                              }).toList(),
                                        ),
                                      );
                                    }).toList(),
                              ),
                            );
                          }).toList(),
                    );
                  },
                ),
                ElevatedButton.icon(
                  onPressed: () => importStudentsFromExcel(context),
                  icon: const Icon(Icons.upload_file),
                  label: const Text("  Add Student Excel"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF50C2C9),
                    foregroundColor: Colors.white,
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

Future<void> importStudentsFromExcel(BuildContext context) async {
  final result = await FilePicker.platform.pickFiles(type: FileType.any);

  if (result != null && result.files.isNotEmpty) {
    final fileBytes = File(result.files.first.path!).readAsBytesSync();
    final excelFile = excel.Excel.decodeBytes(fileBytes);

    final sheet = excelFile.tables[excelFile.tables.keys.first];
    if (sheet != null) {
      for (var row in sheet.rows.skip(1)) {
        final name = row[0]?.value?.toString() ?? '';
        final email = row[1]?.value?.toString() ?? '';
        final password = row[2]?.value?.toString() ?? '';
        final phone = row[3]?.value?.toString() ?? '';
        final role = row[4]?.value?.toString() ?? 'Student';
        final group = row[5]?.value?.toString();
        final section = row[6]?.value?.toString();
        final academicYear = row[7]?.value?.toString();

        if (name.isNotEmpty &&
            email.isNotEmpty &&
            password.isNotEmpty &&
            phone.isNotEmpty) {
          await addUser(
            context,
            name: name,
            email: email,
            passsword: password,
            phone: phone,
            role: role,
            group: group,
            section: section,
            academicYear: academicYear,
          );
        }
      }
    }
  }
}
