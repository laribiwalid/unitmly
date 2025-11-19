import 'package:app6/widget/palete.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Send_Notification_Page extends StatelessWidget {
  final String? hall, group, day, time;
  const Send_Notification_Page({
    super.key,
    this.hall,
    this.group,
    this.day,
    this.time,
  });
  Future<void> sendMessageFromTeacher({
    required String teacherId,
    required String teacherName,

    required String text,
  }) async {
    final now = DateTime.now();
    final expiry = now.add(Duration(days: 8));

    await FirebaseFirestore.instance.collection('messages').add({
      'senderId': teacherId,
      'senderName': teacherName,
      'senderRole': 'teacher',
      'receiverRole': 'admin',
      'Group': group,
      'text': text,
      'timestamp': Timestamp.fromDate(now),
      'expiryDate': Timestamp.fromDate(expiry),
    });
    AlertDialog.adaptive(
      title: const Text("Message Sent"),
      content: const Text("Your message has been sent successfully."),
    );
  }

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
    TextEditingController textEditingController = TextEditingController();
    String? selectedValue;
    return Scaffold(
      backgroundColor: const Color(0xFF50C2C9),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Row(
              children: [
                SizedBox(width: 10),
                Icon(Icons.message, size: 50, color: Colors.black),
                const SizedBox(width: 20),
                Text(
                  'Send Notification',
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
                  const Text("Please enter the reason for the message"),
                  const SizedBox(height: 20),
                  DropdownButtonFormField(
                    items: const [
                      DropdownMenuItem(
                        value: "Change Time Cour",
                        child: Text("Change Time Cour"),
                      ),
                      DropdownMenuItem(
                        value: "I want to increase the share",
                        child: Text("I want to increase the share"),
                      ),
                      DropdownMenuItem(
                        value: "Change Time TD",
                        child: Text("Change Time TD"),
                      ),
                      DropdownMenuItem(
                        value: "Change Time TP",
                        child: Text("Change Time TP"),
                      ),
                    ],
                    onChanged: (value) {
                      selectedValue = value;
                      debugPrint("Selected value: $selectedValue");
                    },
                    decoration: InputDecoration(
                      icon: Icon(Icons.abc_outlined, color: Color(0xFF50C2C9)),
                      hintText: 'Choose the reason for the message',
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
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: textEditingController,
                    decoration: InputDecoration(
                      icon: Icon(Icons.abc_outlined, color: Color(0xFF50C2C9)),
                      hintText: 'Enter the Subject',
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
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF50C2C9),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () {
                      // Handle send button press
                      sendMessageFromTeacher(
                        teacherId: 'AOO2PIeVrGfP61jbCdOe',
                        teacherName: 'ilyas',
                        text:
                            '$selectedValue  Hall: $hall  Group: $group Day: $day  Time: $time Module: ${textEditingController.text}',
                      );
                    },
                    child: const Text(
                      "Send",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: getTeacherValidMessages('AOO2PIeVrGfP61jbCdOe'),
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
