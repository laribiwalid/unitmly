import 'package:app6/widget/palete.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationsSent extends StatelessWidget {
  final String? hall, group, day, time;
  const NotificationsSent({
    super.key,
    this.hall,
    this.group,
    this.day,
    this.time,
  });

  Stream<QuerySnapshot> getTeacherValidMessages(String teacherId) {
    final now = Timestamp.fromDate(DateTime.now());

    return FirebaseFirestore.instance
        .collection('messages')
        .where('senderId', isEqualTo: teacherId)
        .where('expiryDate', isGreaterThan: now)
        .orderBy('expiryDate')
        .snapshots();
  }

  Future<void> deleteMessage(String messageId) async {
    await FirebaseFirestore.instance
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF50C2C9),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Row(
              children: [
                SizedBox(width: 10),
                Icon(Icons.notifications_none, size: 50, color: Colors.black),
                const SizedBox(width: 20),
                Text(
                  'Notifications Sent',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 30,
                  ),
                ),
              ],
            ),
            Palete(
              cuTitel: "Reason for the message",
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: getTeacherValidMessages(widget.teacherId),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData)
                          return Center(child: CircularProgressIndicator());

                        final messages = snapshot.data!.docs;

                        if (messages.isEmpty) {
                          return Center(child: Text('لا توجد رسائل.'));
                        }

                        return ListView.builder(
                          itemCount: messages.length,
                          itemBuilder: (context, index) {
                            final msg = messages[index];
                            final data = msg.data() as Map<String, dynamic>;

                            return ListTile(
                              title: Text(data['text'] ?? ''),
                              subtitle: Text(
                                data['timestamp'] != null
                                    ? (data['timestamp'] as Timestamp)
                                        .toDate()
                                        .toString()
                                    : '',
                              ),
                              trailing: IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  await deleteMessage(msg.id);
                                },
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
