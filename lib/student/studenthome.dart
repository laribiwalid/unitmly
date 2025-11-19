import 'package:app6/profile/profile.dart';
import 'package:app6/student/objection_stuad.dart';
import 'package:app6/widget/custommenu.dart';
import 'package:app6/widget/palete.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Studenthome extends StatefulWidget {
  // ignore: non_constant_identifier_names
  final String studentId, Group, StdentName, role;
  const Studenthome({
    super.key,
    required this.studentId,
    // ignore: non_constant_identifier_names
    required this.Group,
    required this.StdentName,
    required this.role,
  });

  @override
  State<Studenthome> createState() => _StudenthomeState();
}

class _StudenthomeState extends State<Studenthome> {
  Stream<QuerySnapshot> getValidNotifications(String role, String group) {
    return FirebaseFirestore.instance
        .collection('responses')
        .where('adminResponse', isEqualTo: 'approved')
        .where('Group', isEqualTo: group)
        // للتأكد أن الرسالة غير فارغة
        .snapshots();
  }

  @override
  void initState() {
    super.initState();
    getValidNotifications(widget.role, widget.Group);
  }

  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: const Color(0xFF50C2C9),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ClipOval(
                  child: Image.asset(
                    'images/student.jpg',
                    width: 80.w,
                    height: 80.h,
                    fit: BoxFit.cover,
                  ),
                ),

                Text(
                  widget.StdentName,
                  style: TextStyle(
                    fontSize: 26.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),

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
            Palete(
              cuTitel: "Notification",
              child: Column(
                children: [
                  StreamBuilder<QuerySnapshot>(
                    stream: getValidNotifications('admin', widget.Group),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Center(
                          child: Text("No notifications found."),
                        );
                      }

                      // تصفية الرسائل حسب Group في نص الرسالة
                      final filteredNotifications =
                          snapshot.data!.docs.where((doc) {
                            final data = doc.data() as Map<String, dynamic>;
                            final text = data['text']?.toLowerCase() ?? '';
                            return text.contains(widget.Group.toLowerCase());
                          }).toList();

                      if (filteredNotifications.isEmpty) {
                        return const Center(
                          child: Text("No notifications for your group."),
                        );
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: filteredNotifications.length,
                        itemBuilder: (context, index) {
                          final doc = filteredNotifications[index];
                          final data = doc.data() as Map<String, dynamic>;
                          return Card(
                            child: ListTile(
                              leading: const Icon(Icons.notifications),
                              title: Text(data['senderName'] ?? 'غير معروف'),
                              subtitle: Text(data['text'] ?? 'لا توجد تفاصيل'),
                              onTap: () {
                                if (widget.role == 'Student_Admin') {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder:
                                          (context) => StudentObjectionPage(
                                            senderId:
                                                data['senderId'] ?? 'Unknown',
                                            messageId: doc.id,
                                            studentName: widget.StdentName,
                                            group: widget.Group,
                                          ),
                                    ),
                                  );
                                }
                              },
                            ),
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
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
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (context) => Profile(
                      Full_Name: widget.StdentName,
                      namebutton: "UpDate",
                      Role: widget.role,
                    ),
              ),
            );
          },
        ),
      ),
    );
  }
}
