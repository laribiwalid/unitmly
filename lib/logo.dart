import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Logo extends StatelessWidget {
  const Logo({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(50.r),
          color: const Color(0xFF50C2C9),
        ),
        child: ClipOval(
          child: Image.asset(
            'images/Logo.png',
            width: 100.w,
            height: 100.h,
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
