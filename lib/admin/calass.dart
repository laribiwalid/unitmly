import 'package:app6/services/custombutton.dart';
import 'package:app6/services/customtextfiled.dart';
import 'package:app6/widget/palete.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ClassManager extends StatefulWidget {
  const ClassManager({super.key});

  @override
  State<ClassManager> createState() => _ClassManagerState();
}

class _ClassManagerState extends State<ClassManager> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController seatsController = TextEditingController();
  String type = "class";

  Future<void> addClass() async {
    if (nameController.text.isEmpty || seatsController.text.isEmpty) return;

    await FirebaseFirestore.instance.collection('classes').add({
      'name': nameController.text.trim(),
      'type': type,
      'seats': int.tryParse(seatsController.text.trim()) ?? 0,
    });

    nameController.clear();
    seatsController.clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        height: MediaQuery.of(context).size.height,
        width: MediaQuery.of(context).size.width,
        decoration: const BoxDecoration(
          color: Color(0xFF50C2C9),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(40),
            topRight: Radius.circular(40),
          ),
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFF50C2C9),
          body: Palete(
            cuTitel: '',
            child: Column(
              children: [
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.class_, size: 40, color: Colors.black),
                    const SizedBox(width: 20),
                    Text(
                      'Class Manager',
                      style: Theme.of(context).textTheme.titleMedium!.copyWith(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 30,
                      ),
                    ),
                  ],
                ),
                // نموذج الإدخال
                CustomTextFiled(
                  cudf: "name of the class",
                  mycontroller: nameController,
                  validator: (val) {
                    if (val!.isEmpty) {
                      return 'Please Enter Class Name';
                    }
                    return null;
                  },
                  isPassword: false,
                ),
                CustomTextFiled(
                  cudf: "number of seats",
                  mycontroller: seatsController,
                  validator: (val) {
                    if (val!.isEmpty) {
                      return 'Please Enter Number of Seats';
                    }
                    return null;
                  },
                  isPassword: false,
                ),
                Row(
                  children: [
                    const Text("Type: "),
                    const SizedBox(width: 30),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: const Color(0xFF50C2C9),
                            width: 3,
                          ),
                        ),
                      ),
                      child: DropdownButton<String>(
                        style: const TextStyle(
                          color: Color.fromARGB(255, 0, 0, 0),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        value: type,
                        items: const [
                          DropdownMenuItem(
                            value: "class",
                            child: Text("Class"),
                          ),
                          DropdownMenuItem(
                            value: "lab",
                            child: Text("Laboratory"),
                          ),
                          DropdownMenuItem(
                            value: "amphi",
                            child: Text("Amphi"),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) setState(() => type = val);
                        },
                      ),
                    ),
                  ],
                ),
                Custombutton(answerButton: "Add Class", onPressed: addClass),
                const SizedBox(height: 20),
                // عرض القائمة من Firebase
                Expanded(
                  child: StreamBuilder<QuerySnapshot>(
                    stream:
                        FirebaseFirestore.instance
                            .collection('classes')
                            .snapshots(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                        return const Text("no classes found");
                      }

                      return ListView(
                        children:
                            snapshot.data!.docs.map((doc) {
                              final data = doc.data() as Map<String, dynamic>;
                              return ListTile(
                                title: Text(
                                  "${data['name']} (${data['type']})",
                                ),
                                subtitle: Text(
                                  "number of stats: ${data['seats']}",
                                ),
                              );
                            }).toList(),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
