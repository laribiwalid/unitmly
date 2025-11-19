import 'package:app6/Teatcher/customstack2.dart';
import 'package:app6/profile/profile.dart';
import 'package:app6/widget/custommenu.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Teatcherhome extends StatefulWidget {
  final String TeacherName;
  final String TeacherId;
  const Teatcherhome({
    super.key,
    required this.TeacherName,
    required this.TeacherId,
  });

  @override
  State<Teatcherhome> createState() => _TeatcherhomeState();
}

class _TeatcherhomeState extends State<Teatcherhome> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFF50C2C9),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const SizedBox(height: 80),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40.r),
                    color: Colors.black12,
                  ),
                  child: ClipOval(
                    child: Image.asset(
                      'images/teacher.png',
                      width: 80.w,
                      height: 80.h,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                Text(
                  widget.TeacherName,
                  style: TextStyle(
                    fontSize: 26.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(width: 65.w),
                Builder(
                  builder:
                      (context) => IconButton(
                        onPressed: () {
                          Scaffold.of(context).openEndDrawer();
                        },
                        icon: Icon(Icons.menu, size: 35),
                      ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Customstack2(
              TeacherName: widget.TeacherName,
              TeacherId: widget.TeacherId,
            ),
          ],
        ),
      ),
      endDrawer: Drawer(
        backgroundColor: const Color.fromARGB(115, 80, 195, 201),
        child: CustomMenu(
          onTapH: () {},
          onTapN: () {},
          onTapP: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder:
                    (context) => Profile(
                      Role: "Teacher",
                      Full_Name: widget.TeacherName,
                      namebutton: "Teatcher",
                    ),
              ),
            );
          },
        ),
      ),
    );
  }
}
