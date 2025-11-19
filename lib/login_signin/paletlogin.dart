import 'package:app6/Teatcher/teatcherhome.dart';
import 'package:app6/admin/adminhome.dart';
import 'package:app6/services/custombutton.dart';
import 'package:app6/services/customtextfiled.dart';
import 'package:app6/student/studenthome.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_clip_shadow/flutter_clip_shadow.dart';
import 'package:app6/widget/customClipPath.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Paletlogin extends StatefulWidget {
  const Paletlogin({super.key});

  @override
  State<Paletlogin> createState() => _PaletloginState();
}

class _PaletloginState extends State<Paletlogin> {
  final TextEditingController name = TextEditingController();
  final TextEditingController nr = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GlobalKey<FormState> formstate = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formstate,
      child: Padding(
        padding: const EdgeInsets.only(top: 0),
        child: Stack(
          children: [
            ClipShadow(
              clipper: Customclippath(),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 60,
                  spreadRadius: 1,
                  offset: Offset(4, 4),
                ),
              ],
              child: Container(
                height: 600,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(60.r),
                    topRight: Radius.circular(60.r),
                  ),
                ),
              ),
            ),
            Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(
                    top: 30.r,
                    bottom: 0.r,
                    left: 0.r,
                    right: 0.r,
                  ),
                  child: Text(
                    ' Gets things done with ToDo',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: const Color(0xFF50C2C9),
                      fontWeight: FontWeight.bold,
                      fontSize: 20.sp,
                    ),
                  ),
                ),
                SizedBox(height: 30.h),
                CustomTextFiled(
                  cudf: 'Enter Full Name', //email
                  mycontroller: name, //email
                  validator: (val) {
                    if (val!.isEmpty) {
                      return "Enter Full "; //email
                    }
                    return null;
                  },
                  isPassword: false, //email
                ),
                CustomTextFiled(
                  cudf: 'Enter Password',
                  mycontroller: nr,
                  validator: (val) {
                    if (val!.isEmpty) {
                      return 'Please Enter Registration Number';
                    }
                    return null;
                  },
                  isPassword: true, //password
                ),
                Custombutton(
                  answerButton: "Login",
                  onPressed: () async {
                    try {
                      QuerySnapshot result =
                          await _firestore
                              .collection('users')
                              .where('password', isEqualTo: nr.text)
                              .where('full_name', isEqualTo: name.text)
                              .get();

                      if (result.docs.isEmpty) {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.error,
                          animType: AnimType.rightSlide,
                          title: 'Error',
                          desc: 'User not found!',
                          btnCancelOnPress: () {},
                          btnOkOnPress: () {},
                        ).show();
                        return;
                      }

                      Map<String, dynamic> userData =
                          result.docs.first.data() as Map<String, dynamic>;
                      DocumentSnapshot doc = result.docs.first;

                      // حفظ البيانات في SharedPreferences
                      SharedPreferences prefs =
                          await SharedPreferences.getInstance();
                      await prefs.setString('role', userData['role']);
                      await prefs.setString('full_name', userData['full_name']);
                      await prefs.setString('email', userData['email']);
                      await prefs.setString('phone', userData['phone']);
                      await prefs.setString('userId', doc.id);
                      await prefs.setString(
                        'group',
                        userData['group'] ?? '',
                      ); // إضافة هذا السطر

                      // التوجيه بناءً على الدور
                      if (userData['role'] == 'Admin') {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => Adminhome(
                                  Full_Name: userData['full_name'],
                                  role: userData['role'],
                                  Email: userData['email'],
                                  Phone: userData['phone'],
                                  AdminId: doc.id,
                                ),
                          ),
                        );
                      } else if (userData['role'] == 'Student' ||
                          userData['role'] == 'Student_Admin') {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => Studenthome(
                                  StdentName: userData['full_name'],
                                  studentId: doc.id,
                                  Group: userData['group'] ?? '',
                                  role: userData['role'],
                                ),
                          ),
                        );
                      } else if (userData['role'] == 'Teacher') {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => Teatcherhome(
                                  TeacherName: userData['full_name'],
                                  TeacherId: doc.id,
                                ),
                          ),
                        );
                      }
                    } catch (e) {
                      print("An error occurred while logging in.: $e");
                      AwesomeDialog(
                        context: context,
                        dialogType: DialogType.error,
                        animType: AnimType.rightSlide,
                        title: 'Error',
                        desc: 'An error occurred while logging in.',
                        btnCancelOnPress: () {},
                        btnOkOnPress: () {},
                      ).show();
                    }
                  },
                ),
                SizedBox(height: 200.h),
                const Text(
                  'welcom to your university ',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: Colors.black38,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
