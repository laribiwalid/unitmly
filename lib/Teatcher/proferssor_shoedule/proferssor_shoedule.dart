import 'package:app6/widget/palete.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ProfessorSchedule extends StatelessWidget {
  final String professorName;
  ProfessorSchedule({Key? key, required this.professorName, required String professorId}) : super(key: key);

  Future<List<ClassModel>> fetchProfessorSchedule(String professorName) async {
    List<ClassModel> professorClasses = [];

    QuerySnapshot snapshot =
        await FirebaseFirestore.instance.collection('tables').get();

    for (var doc in snapshot.docs) {
      var data = doc.data() as Map<String, dynamic>;
      List classes = data['classes'] ?? [];

      for (var item in classes) {
        ClassModel classModel = ClassModel.fromMap(
          Map<String, dynamic>.from(item),
        );
        if (classModel.teacher.trim().toLowerCase() ==
            professorName.trim().toLowerCase()) {
          professorClasses.add(classModel);
        }
      }
    }

    return professorClasses;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Container(
          color: const Color(0xFF50C2C9), // Set background color
          child: Column(
            children: [
              SizedBox(height: 40),
              Row(
                children: [
                  SizedBox(width: 50),
                  Icon(
                    Icons.table_chart_outlined,
                    size: 50,
                    color: Colors.black,
                  ),
                  SizedBox(width: 20),
                  Text(
                    'Schedule',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 30,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Palete(
                cuTitel: 'Professor Schedule',
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      SizedBox(height: 20),
                      FutureBuilder<List<ClassModel>>(
                        future: fetchProfessorSchedule(professorName),
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.waiting) {
                            return Center(child: CircularProgressIndicator());
                          }

                          if (!snapshot.hasData || snapshot.data!.isEmpty) {
                            return Center(
                              child: Text('لا توجد حصص لهذا الأستاذ.'),
                            );
                          }

                          var schedule = snapshot.data!;

                          return ListView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemCount: schedule.length,
                            itemBuilder: (context, index) {
                              final item = schedule[index];
                              return Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 8.0,
                                  horizontal: 16.0,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.grey.withOpacity(0.5),
                                        spreadRadius: 2,
                                        blurRadius: 5,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: ListTile(
                                    title: Text(
                                      '${item.day} - ${item.startTime} to ${item.endTime}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${item.subject} - ${item.hall} (${item.type})',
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
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ClassModel {
  final String day;
  final String startTime;
  final String endTime;
  final String subject;
  final String teacher;
  final String hall;
  final String type;

  ClassModel(
    this.day,
    this.startTime,
    this.endTime,
    this.subject,
    this.teacher,
    this.hall,
    this.type,
  );

  factory ClassModel.fromMap(Map<String, dynamic> map) {
    return ClassModel(
      map['day'] ?? 'vide',
      map['startTime'] ?? 'vide',
      map['endTime'] ?? 'vide',
      map['subject'] ?? 'vide',
      map['teacher'] ?? 'vide',
      map['hall'] ?? 'vide',
      map['type'] ?? 'vide',
    );
  }
}
