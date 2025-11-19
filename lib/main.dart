import 'package:app6/student/studenthome.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:app6/login_signin/login page.dart';
import 'package:app6/admin/adminhome.dart';
import 'package:app6/Teatcher/teatcherhome.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  Widget homePage = const Loginpage();

  @override
  void initState() {
    super.initState();
    checkLoginStatus();
  }

  Future<void> checkLoginStatus() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? role = prefs.getString('role');
    String? fullName = prefs.getString('full_name');
    String? userId = prefs.getString('userId');

    if (role != null && fullName != null && userId != null) {
      if (role == "Admin") {
        setState(() {
          homePage = Adminhome(
            Full_Name: fullName,
            role: role,
            Email: prefs.getString('email') ?? '',
            Phone: prefs.getString('phone') ?? '',
            AdminId: userId,
          );
        });
      } else if (role == "Teacher") {
        setState(() {
          homePage = Teatcherhome(TeacherName: fullName, TeacherId: userId);
        });
      } else if (role == 'Student_Admin' || role == 'Student') {
        setState(() {
          homePage = Studenthome(
            studentId: userId,
            Group: prefs.getString('group') ?? '',
            StdentName: fullName,
            role: role,
          );
        });
      } else {
        setState(() {
          homePage = const Loginpage();
        });
      }
    } else {
      setState(() {
        homePage = const Loginpage();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690),
      builder:
          (context, child) =>
              MaterialApp(debugShowCheckedModeBanner: false, home: homePage),
    );
  }
}
