import 'package:app6/widget/palete.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  Stream<QuerySnapshot> getValidNotifications(String receiverRole) {
    final now = Timestamp.fromDate(DateTime.now());
    return FirebaseFirestore.instance
        .collection('messages')
        .where('receiverRole', isEqualTo: receiverRole)
        .where('expiryDate', isGreaterThan: now)
        .orderBy('expiryDate')
        .snapshots();
  }

  Stream<QuerySnapshot> getObectionStudent() {
    return FirebaseFirestore.instance.collection('objections').snapshots();
  }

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
                const Icon(Icons.notifications, size: 40, color: Colors.black),
                const SizedBox(width: 20),
                Text(
                  'Notifications',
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
              cuTitel: "Notifications",
              child: StreamBuilder<QuerySnapshot>(
                stream:
                    {
                      getValidNotifications('admin'),
                      getObectionStudent(),
                    }.first,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(child: Text("No notifications found."));
                  }

                  final notifications = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: notifications.length,
                    itemBuilder: (context, index) {
                      final doc = notifications[index];
                      final data = doc.data() as Map<String, dynamic>;

                      return Card(
                        child: ListTile(
                          leading: const Icon(Icons.notifications),
                          title: Text(data['senderName'] ?? 'غير معروف'),
                          subtitle: Text(data['text'] ?? 'لا توجد تفاصيل'),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (_) => NotificationDetailsPage(
                                      notification: data,
                                      messageId: doc.id,
                                    ),
                              ),
                            );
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
    );
  }
}

class NotificationDetailsPage extends StatefulWidget {
  final Map<String, dynamic> notification;
  final String? messageId;

  const NotificationDetailsPage({
    super.key,
    required this.notification,
    this.messageId,
  });

  @override
  State<NotificationDetailsPage> createState() =>
      _NotificationDetailsPageState();
}

class _NotificationDetailsPageState extends State<NotificationDetailsPage> {
  final TextEditingController reasonController = TextEditingController();

  void sendResponse(String status, String Group) async {
    final notif = widget.notification;
    final reason = reasonController.text.trim();

    await FirebaseFirestore.instance.collection('responses').add({
      'senderId': notif['senderId'],
      'Group': Group,
      'senderName': notif['senderName'],
      'adminResponse': status,
      'text': notif['text'],
      'reason': status == 'rejected' ? reason : null,
      'timestamp': Timestamp.now(),
      'originalMessageId': widget.messageId,
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(" Response sent!")));

    Navigator.pop(context);
  }

  Future<void> deleteMessage(String messageId) async {
    await FirebaseFirestore.instance
        .collection('messages')
        .doc(messageId)
        .delete();
  }

  @override
  Widget build(BuildContext context) {
    final notif = widget.notification;

    return Scaffold(
      backgroundColor: const Color(0xFF50C2C9),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.edit_notifications_outlined,
                  size: 40,
                  color: Colors.black,
                ),
                const SizedBox(width: 20),
                Text(
                  'Notification Details',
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
              cuTitel: "Notification Details",
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("From: ${notif['senderName']}"),
                  const SizedBox(height: 10),
                  Text("  Message:\n  ${notif['text']}"),
                  const SizedBox(height: 30),

                  Center(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF50C2C9),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () {
                        sendResponse('approved', notif['Group']);
                        deleteMessage(notif['id']);
                      },
                      child: const Text(
                        "I agree",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: reasonController,
                    decoration: const InputDecoration(
                      labelText: "Reason for rejection",
                      hintText: "Please enter the reason",
                      icon: Icon(Icons.comment),
                      border: OutlineInputBorder(),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.red),
                      ),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 10),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        sendResponse('rejected', notif['Group']);
                        deleteMessage(notif['id']);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text(
                        "Reject",
                        style: TextStyle(color: Colors.white),
                      ),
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
