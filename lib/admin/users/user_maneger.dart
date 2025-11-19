import 'package:app6/admin/object/custombuttm3.dart';
import 'package:app6/admin/users/users.dart';
import 'package:app6/login_signin/rgistrion.dart';
import 'package:app6/widget/palete.dart';
import 'package:flutter/material.dart';

class UserManeger extends StatelessWidget {
  const UserManeger({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF50C2C9),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 50),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.person, size: 40, color: Colors.black),
                const SizedBox(width: 20),
                Text(
                  'User Manager',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 30,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Palete(
              cuTitel: "UserManeger",
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  Custombuttm3(
                    answerButtom: 'Users',
                    myicon: Icons.person,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Userspage(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  Custombuttm3(
                    answerButtom: 'User Registration',
                    myicon: Icons.app_registration,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const Rgistrion(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 20),
                  // Add your user management options here
                ],
              ),
            ),
            // Add your user management UI here
          ],
        ),
      ),
    );
  }
}
