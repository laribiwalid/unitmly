import 'package:app6/services/custombutton.dart';
import 'package:app6/services/databaseconection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app6/services/customtextfiled.dart';

class Paletrgistrion extends StatefulWidget {
  const Paletrgistrion({super.key});

  @override
  State<Paletrgistrion> createState() => _PaletrgistrionState();
}

class _PaletrgistrionState extends State<Paletrgistrion> {
  final TextEditingController name = TextEditingController();
  final TextEditingController passsword = TextEditingController();
  final TextEditingController email = TextEditingController();
  final TextEditingController phone = TextEditingController();
  final TextEditingController group = TextEditingController();
  final TextEditingController section = TextEditingController();
  final TextEditingController academicYear = TextEditingController();
  String? role;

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
                    'User Registration',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: const Color(0xFF50C2C9),
                      fontWeight: FontWeight.bold,
                      fontSize: 18.r,
                    ),
                  ),
                ),
                CustomTextFiled(
                  cudf: 'Enter Full Name',
                  mycontroller: name,
                  validator: (val) {
                    if (val!.isEmpty) {
                      return 'Please Enter Full Name';
                    }
                    return null;
                  },
                  isPassword: false,
                ),
                CustomTextFiled(
                  cudf: 'Enter Email',
                  mycontroller: email,
                  validator: (val) {
                    if (val!.isEmpty) {
                      return 'Please Enter Email';
                    }
                    return null;
                  },
                  isPassword: false,
                ),
                CustomTextFiled(
                  cudf: 'Enter Registration Number',
                  mycontroller: passsword,
                  validator: (val) {
                    if (val!.isEmpty) {
                      return 'Please Enter Registration Number';
                    }
                    return null;
                  },
                  isPassword: true,
                ),
                CustomTextFiled(
                  cudf: 'Enter Phone Number',
                  mycontroller: phone,
                  validator: (val) {
                    if (val!.isEmpty) {
                      return 'Please Enter Phone Number';
                    }
                    return null;
                  },
                  isPassword: false,
                ),
                Padding(
                  padding: const EdgeInsets.all(30.0),
                  child: SizedBox(
                    height: 50.h,
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(
                        hintText: 'Select Role',
                        hintStyle: TextStyle(
                          color: Color.fromARGB(255, 185, 187, 187),
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                        ),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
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
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Please Select Role';
                        }
                        return null;
                      },
                      value: role,
                      onChanged: (String? newValue) {
                        setState(() {
                          role = newValue!;
                        });
                      },
                      items:
                          <String>[
                            'Student_Admin',
                            'Student',
                            'Admin',
                            'Teacher',
                          ].map<DropdownMenuItem<String>>((String value) {
                            return DropdownMenuItem<String>(
                              value: value,
                              child: Text(value),
                            );
                          }).toList(),
                    ),
                  ),
                ),
                if (role == 'Student' || role == 'Student_Admin')
                  CustomTextFiled(
                    cudf: 'Enter Group',
                    mycontroller: group,
                    validator: (val) {
                      if (val!.isEmpty) {
                        return 'Please Enter Group';
                      }
                      return null;
                    },
                    isPassword: false,
                  ),
                if (role == 'Student' || role == 'Student_Admin')
                  CustomTextFiled(
                    cudf: 'Enter Section',
                    mycontroller: section,
                    validator: (val) {
                      if (val!.isEmpty) {
                        return 'Please Enter Section';
                      }
                      return null;
                    },
                    isPassword: false,
                  ),
                if (role == 'Student' || role == 'Student_Admin')
                  CustomTextFiled(
                    cudf: 'Enter Academic Year',
                    mycontroller: academicYear,
                    validator: (val) {
                      if (val!.isEmpty) {
                        return 'Please Enter Academic Year';
                      }
                      return null;
                    },
                    isPassword: false,
                  ),
                Custombutton(
                  answerButton: "Regist",
                  onPressed: () {
                    
                    addUser(
                      context,
                      name: name.text,
                      email: email.text,
                      passsword: passsword.text,
                      phone: phone.text,
                      role: role!,
                      group:
                          (role == 'Student' || role == 'Student_Admin')
                              ? group.text
                              : null,
                      section:
                          (role == 'Student' || role == 'Student_Admin')
                              ? section.text
                              : null,
                      academicYear:

                          (role == 'Student' || role == 'Student_Admin')
                              ? academicYear.text
                              : null,
                    );
                    showAboutDialog(
                      context: context,
                      applicationName: 'Registration',
                      applicationVersion: '1.0.0',
                      children: [
                        Text(
                          'User ${name.text} has been registered successfully!',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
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
