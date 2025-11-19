import 'package:app6/widget/palete.dart';
import 'package:flutter/material.dart';

class About extends StatelessWidget {
  const About({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF50C2C9),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.info, size: 50, color: Colors.black),
                  Text(
                    'About Us',
                    style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Palete(
                cuTitel: "About",
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: const Text(
                    'This app helps organize and manage extra pedagogical activities that take place outside the official class schedule. Teachers can request extra sessions, and admins can review and approve them based on availability. The goal is to make planning and communication easier for all users in the educational environment.',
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
