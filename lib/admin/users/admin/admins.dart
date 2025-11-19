import 'package:app6/admin/object/buttomprofileuser.dart';
import 'package:app6/profile/profile.dart';
import 'package:app6/services/databaseconection.dart';

import 'package:app6/widget/palete.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class PaleteAdmin extends StatefulWidget {
  final String cuTitel;
  const PaleteAdmin({super.key, required this.cuTitel});

  @override
  State<PaleteAdmin> createState() => _PaleteUsersState();
}

class _PaleteUsersState extends State<PaleteAdmin> {
  late Future<List<QueryDocumentSnapshot>> _futureData;
  List<QueryDocumentSnapshot> data = [];

  @override
  void initState() {
    super.initState();
    _futureData = getUsers(role: "Admin", data: data);
  }

  @override
  Widget build(BuildContext context) {
    return Palete(
      cuTitel: "Admin",
      child: FutureBuilder<List<QueryDocumentSnapshot>>(
        future: _futureData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("لا يوجد مشرفون"));
          }
          data = snapshot.data!;

          return GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: data.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 1,
              mainAxisExtent: 65.h,
            ),
            itemBuilder: (context, i) {
              final user = data[i];
              return Buttomprofileuser(
                okPress: () async {
                  await FirebaseFirestore.instance
                      .collection('users')
                      .doc(user.id)
                      .delete();
                  setState(() {
                    data.removeAt(i);
                  });
                },
                nameUser: user['full_name'],
                Email: user['email'],
                Phone: user['phone'],
                Role: user['role'],
                asset: 'images/admin.png',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => Profile(
                            Full_Name: user['full_name'],

                            Role: user['role'],
                            namebutton: "Update",
                          ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
