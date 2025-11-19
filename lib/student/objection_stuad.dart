import 'package:app6/widget/palete.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class StudentObjectionPage extends StatefulWidget {
  final String studentName;
  final String group;
  final String messageId;
  final String senderId;

  const StudentObjectionPage({
    Key? key,

    required this.group,
    required this.messageId,
    required this.senderId,
    required this.studentName,
  }) : super(key: key);

  @override
  State<StudentObjectionPage> createState() => _StudentObjectionPageState();
}

class _StudentObjectionPageState extends State<StudentObjectionPage> {
  final TextEditingController _objectionController = TextEditingController();
  bool _loading = false;

  void sendObjection() async {
    final text = _objectionController.text.trim();
    if (text.isEmpty) return;

    setState(() => _loading = true);

    await FirebaseFirestore.instance.collection('objections').add({
      'senderId': widget.senderId,
      'studentName': widget.studentName,
      'group': widget.group,
      'objectionText': text,
      'timestamp': FieldValue.serverTimestamp(),
    });

    setState(() => _loading = false);
    Navigator.pop(context); // العودة للخلف
  }

  Future<void> deleteMessage(String messageId) async {
    await FirebaseFirestore.instance
        .collection('responses')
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ClipOval(
                  child: Image.asset(
                    'images/student.jpg',
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 20),
                Text(
                  widget.studentName,
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Palete(
              cuTitel: 'Objection',
              child: Column(
                children: [
                  Text(
                    'Name: ${widget.studentName}',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Gruop: ${widget.group}',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _objectionController,
                    decoration: const InputDecoration(
                      labelText: 'Objection Text ',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 5,
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF50C2C9),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                    ),
                    onPressed:
                        _loading
                            ? null
                            : () {
                              sendObjection();
                              print(widget.messageId);
                              deleteMessage(widget.messageId); //
                            },
                    child:
                        _loading
                            ? const CircularProgressIndicator()
                            : const Text(
                              'Send Objection',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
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
