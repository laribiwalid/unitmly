import 'package:app6/admin/calass.dart';
import 'package:app6/admin/object/custombuttm3.dart';
import 'package:app6/admin/notifications/notificationspage.dart';
import 'package:app6/admin/time_table/timetablepage.dart';
import 'package:app6/admin/users/user_maneger.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Customdicoriton1 extends StatefulWidget {
  const Customdicoriton1({super.key});

  @override
  State<Customdicoriton1> createState() => _Customdicoriton1State();
}

class _Customdicoriton1State extends State<Customdicoriton1> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Center(
          child: Container(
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
                    'ADMINISTRATOR',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: const Color(0xFF50C2C9),
                      fontWeight: FontWeight.bold,
                      fontSize: 18.r,
                    ),
                  ),
                ),
                Custombuttm3(
                  answerButtom: 'UserManeger',
                  myicon: Icons.manage_accounts,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UserManeger(),
                      ),
                    );
                  },
                ),
                Custombuttm3(
                  answerButtom: 'Class Maneger',
                  myicon: Icons.room_preferences,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ClassManager(),
                      ),
                    );
                  },
                ),
                Custombuttm3(
                  answerButtom: 'List Of Timetables',
                  myicon: Icons.table_chart_outlined,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => TablesPage()),
                    );
                  },
                ),
                Custombuttm3(
                  answerButtom: 'Notifications',
                  myicon: Icons.notifications,
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const NotificationsPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
