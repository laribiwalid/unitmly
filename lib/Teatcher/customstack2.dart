import 'package:app6/Teatcher/custombutton2.dart';
import 'package:app6/Teatcher/notification/notification.dart';
import 'package:app6/Teatcher/notifications_sent/notifications_sent.dart';
import 'package:app6/Teatcher/proferssor_shoedule/proferssor_shoedule.dart';
import 'package:app6/Teatcher/request_a_lesson/request_a_lesson.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Customstack2 extends StatelessWidget {
  final String TeacherName;
  final String TeacherId;
  const Customstack2({super.key, required this.TeacherName, required this.TeacherId});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 673.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40.r),
          topRight: Radius.circular(40.r),
        ),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(125, 0, 0, 0),
            spreadRadius: 2.r,
            blurRadius: 10.r,
            offset: Offset(4.r, 4.r),
          ),
        ],
      ),
      child: Column(
        children: [
          SizedBox(height: 20.h),
          Center(
            child: Text(
              'Welcome Teacher',
              style: Theme.of(context).textTheme.titleMedium!.copyWith(
                color: const Color(0xFF50C2C9),
                fontWeight: FontWeight.bold,
                fontSize: 18.r,
              ),
            ),
          ),
          SizedBox(height: 20.h),
          Custombutton2(
            answerButton: 'Professor Schedule',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (context) => ProfessorSchedule(professorName: "$TeacherName", professorId: TeacherId),
                ),
              );
            },
          ),
          Custombutton2(
            answerButton: 'Request a lesson',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => RequestALesson(TeacherId: TeacherId, TeacherName: TeacherName)),
              );
            },
          ),
          Custombutton2(
            answerButton: 'Notification',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => NotificationPage(TeacherId: TeacherId)),
              );
            },
          ),
          Custombutton2(
            answerButton: 'Notification Sent',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => NotificationsSent()),
              );
            },
          ),
        ],
      ),
    );
  }
}
