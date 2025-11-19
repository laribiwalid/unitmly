import 'package:app6/widget/palete.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationPage extends StatelessWidget {
  final String TeacherId;
  const NotificationPage({Key? key, required this.TeacherId}) : super(key: key);

  Stream<QuerySnapshot> getTeacherValidMessages(String teacherId) {
    return FirebaseFirestore.instance
        .collection('responses')
        .where('senderId', isEqualTo: teacherId)
        .snapshots();
  }

  Stream<QuerySnapshot> getTeacherObjection(String teacherId) {
    return FirebaseFirestore.instance
        .collection('responses')
        .where('senderId', isEqualTo: teacherId)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final String teacherId = TeacherId; // ضع معرف المدرس هنا

    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          color: const Color(0xFF50C2C9),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Row(
                children: [
                  const SizedBox(width: 50),
                  const Icon(
                    Icons.notifications,
                    size: 50,
                    color: Colors.black,
                  ),
                  const SizedBox(width: 20),
                  Text(
                    'Notification',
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
                cuTitel: "Notification",
                child: SingleChildScrollView(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: getTeacherValidMessages(teacherId),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Text("No notifications found.");
                      }

                      final messages = snapshot.data!.docs;

                      return Column(
                        children:
                            messages.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              final text = data['text'] ?? '';
                              final response = data['adminResponse'] ?? '';
                              final reason = data['reason'];
                              final isApproved = response == 'approved';

                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                child: ListTile(
                                  leading: Icon(
                                    isApproved
                                        ? Icons.check_circle
                                        : Icons.cancel,
                                    color:
                                        isApproved ? Colors.green : Colors.red,
                                  ),
                                  title: Text(
                                    text,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "Condition: ${isApproved ? 'Approved' : 'Rejected'}",
                                      ),
                                      if (!isApproved &&
                                          reason != null &&
                                          reason.toString().isNotEmpty)
                                        Text("The Reason: $reason"),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                      );
                    },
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
