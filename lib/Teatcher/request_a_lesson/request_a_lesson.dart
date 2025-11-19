import 'package:app6/Teatcher/request_a_lesson/send_notification_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:app6/widget/palete.dart';

class RequestALesson extends StatefulWidget {
  const RequestALesson({Key? key, required String TeacherId, required String TeacherName}) : super(key: key);

  @override
  _RequestALessonState createState() => _RequestALessonState();
}

class _RequestALessonState extends State<RequestALesson> {
  TextEditingController groupController = TextEditingController();
  List<String> availableHalls = [];

  String? selectedDay;
  String? selectedTime;
  final List<String> days = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
  ];

  final List<String> timeSlots = [
    '8:00-9:30',
    '9:40-11:10',
    '11:20-12:50',
    '13:10-14:40',
    '14:50-16:20',
    '16:30-18:00',
    '18:10-19:40',
  ];

  Future<void> fetchAvailableHalls() async {
    if (selectedDay == null ||
        selectedTime == null ||
        groupController.text.isEmpty)
      return;

    String group = groupController.text;
    String day = selectedDay!;
    String time = selectedTime!;

    final tablesSnapshot =
        await FirebaseFirestore.instance.collection('tables').get();
    Set<String> busyHalls = {};
    bool groupIsBusy = false;

    for (var doc in tablesSnapshot.docs) {
      List<dynamic> classes = doc['classes'] ?? [];
      for (var classItem in classes) {
        if (classItem['day'] == day && classItem['startTime'] == time) {
          busyHalls.add(classItem['hall']);
          if (classItem['group'] == group) {
            groupIsBusy = true;
          }
        }
      }
    }

    if (groupIsBusy) {
      setState(() {
        availableHalls = [];
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("This group is already busy at that time.")),
      );
      return;
    }

    final classesSnapshot =
        await FirebaseFirestore.instance.collection('classes').get();
    List<String> allHalls =
        classesSnapshot.docs.map((doc) => doc['name'].toString()).toList();

    setState(() {
      availableHalls =
          allHalls.where((hall) => !busyHalls.contains(hall)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          color: const Color(0xFF50C2C9),
          child: Column(
            children: [
              SizedBox(height: 40),
              Row(
                children: [
                  SizedBox(width: 50),
                  Icon(
                    Icons.switch_access_shortcut_add,
                    size: 50,
                    color: Colors.black,
                  ),
                  SizedBox(width: 20),
                  Text(
                    'Request',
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
                cuTitel: "Request a Lesson",
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select a Day:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        DropdownButtonFormField<String>(
                          value: selectedDay,
                          items:
                              [
                                    'Saturday',
                                    'Sunday',
                                    'Monday',
                                    'Tuesday',
                                    'Wednesday',
                                    'Thursday',
                                    'Friday',
                                  ]
                                  .map(
                                    (day) => DropdownMenuItem(
                                      value: day,
                                      child: Text(day),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedDay = value;
                            });
                          },
                          decoration: InputDecoration(
                            icon: Icon(
                              Icons.calendar_today,
                              color: Color(0xFF50C2C9),
                            ),
                            hintText: 'Choose Day',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF50C2C9),
                                width: 3,
                              ),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF50C2C9),
                                width: 5,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        Text(
                          'Select a Time:',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        DropdownButtonFormField<String>(
                          value: selectedTime,
                          items:
                              [
                                    '8:00',
                                    '9:40',
                                    '11:20',
                                    '13:10',
                                    '14:50',
                                    '16:30',
                                    '18:10',
                                  ]
                                  .map(
                                    (time) => DropdownMenuItem(
                                      value: time,
                                      child: Text(time),
                                    ),
                                  )
                                  .toList(),
                          onChanged: (value) {
                            setState(() {
                              selectedTime = value;
                            });
                          },
                          decoration: InputDecoration(
                            icon: Icon(
                              Icons.access_time,
                              color: Color(0xFF50C2C9),
                            ),
                            hintText: 'Choose Time',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF50C2C9),
                                width: 3,
                              ),
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF50C2C9),
                                width: 5,
                              ),
                            ),
                          ),
                        ),
                        TextField(
                          controller: groupController,
                          decoration: InputDecoration(
                            icon: Icon(
                              Icons.description,
                              color: Color(0xFF50C2C9),
                            ),

                            hintText: 'Group name',
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                            ),
                            enabledBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF50C2C9),
                                width: 3,
                              ),
                            ),

                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: Color(0xFF50C2C9),
                                width: 5,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 20),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Color(0xFF50C2C9),
                            padding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: fetchAvailableHalls,
                          child: Text(
                            'Check Available Halls',
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        ),
                        SizedBox(height: 20),
                        Row(
                          children: [
                            Icon(Icons.meeting_room, color: Color(0xFF50C2C9)),
                            SizedBox(width: 8),
                            Text(
                              'Available Halls:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF50C2C9),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                        ...availableHalls
                            .map(
                              (hall) => ListTile(
                                title: Text(hall),
                                trailing: Icon(Icons.arrow_forward_ios),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (_) => Send_Notification_Page(
                                            hall: hall,
                                            group: groupController.text,
                                            day: selectedDay!,
                                            time: selectedTime!,
                                          ),
                                    ),
                                  );
                                },
                              ),
                            )
                            .toList(),
                      ],
                    ),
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
