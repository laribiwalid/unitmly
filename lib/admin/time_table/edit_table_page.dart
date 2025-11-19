import 'package:app6/widget/palete.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class EditTablePage extends StatefulWidget {
  final String tableId;
  final Map<String, dynamic> tableData;

  const EditTablePage({
    required this.tableId,
    required this.tableData,
    Key? key,
  }) : super(key: key);

  @override
  _EditTablePageState createState() => _EditTablePageState();
}

class _EditTablePageState extends State<EditTablePage> {
  late List<Map<String, dynamic>> classList;
  List<List<Map<String, String>>> schedule = List.generate(
    7,
    (_) => List.generate(
      7,
      (_) => {
        'subject': 'vide',
        'teacher': 'vide',
        'hall': 'vide',
        'type': 'vide',
      },
    ),
  );

  List<String> days = [
    'Saturday',
    'Sunday',
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
  ];

  List<String> times = [
    '8:00-9:30',
    '9:40-11:10',
    '11:20-12:50',
    '13:10-14:40',
    '14:50-16:20',
    '16:30-18:00',
    '18:10-19:40',
  ];

  Widget buildTextField(
    String label,
    String value,
    Function(String) onChanged,
  ) {
    return TextFormField(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      onChanged: onChanged,
    );
  }

  @override
  void initState() {
    super.initState();
    initializeSchedule();
  }

  void initializeSchedule() {
    List<dynamic> classes = widget.tableData['classes'] ?? [];

    for (var cls in classes) {
      String day = (cls['day'] ?? '').toString().trim(); // إزالة الفراغات
      String startTime = (cls['startTime'] ?? '').toString().trim();
      String endTime = (cls['endTime'] ?? '').toString().trim();

      int dayIndex = days.indexWhere(
        (d) => d.toLowerCase() == day.toLowerCase(),
      );
      int timeIndex = times.indexWhere(
        (t) => t.trim() == "$startTime-$endTime",
      );

      if (dayIndex != -1 && timeIndex != -1) {
        schedule[dayIndex][timeIndex] = {
          'subject': (cls['subject'] ?? 'vide').toString(),
          'teacher': (cls['teacher'] ?? 'vide').toString(),
          'hall': (cls['hall'] ?? 'vide').toString(),
          'type': (cls['type'] ?? 'vide').toString(),
        };
      }
    }
  }

  void editCell(int day, int period) {
    var data = schedule[day][period];
    TextEditingController subjectCtrl = TextEditingController(
      text: data['subject'],
    );
    TextEditingController teacherCtrl = TextEditingController(
      text: data['teacher'],
    );
    TextEditingController hallCtrl = TextEditingController(text: data['hall']);
    TextEditingController typeCtrl = TextEditingController(text: data['type']);

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("تعديل الحصة"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: subjectCtrl,
                  decoration: InputDecoration(labelText: 'المادة'),
                ),
                TextField(
                  controller: teacherCtrl,
                  decoration: InputDecoration(labelText: 'الأستاذ'),
                ),
                TextField(
                  controller: hallCtrl,
                  decoration: InputDecoration(labelText: 'القاعة'),
                ),
                TextField(
                  controller: typeCtrl,
                  decoration: InputDecoration(
                    labelText: 'نوع الحصة (TD/TP/Cours)',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                child: const Text("حفظ"),
                onPressed: () {
                  setState(() {
                    schedule[day][period] = {
                      'subject':
                          subjectCtrl.text.isEmpty ? 'vide' : subjectCtrl.text,
                      'teacher':
                          teacherCtrl.text.isEmpty ? 'vide' : teacherCtrl.text,
                      'hall': hallCtrl.text.isEmpty ? 'vide' : hallCtrl.text,
                      'type': typeCtrl.text.isEmpty ? 'vide' : typeCtrl.text,
                    };
                  });
                  Navigator.pop(context);
                },
              ),
              TextButton(
                child: const Text("إلغاء"),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
    );
  }

  void saveChanges() async {
    List<Map<String, dynamic>> flatSchedule = [];

    for (int day = 0; day < 7; day++) {
      for (int period = 0; period < 7; period++) {
        var cell = schedule[day][period];
        flatSchedule.add({
          'day': days[day],
          'startTime': times[period].split('-')[0],
          'endTime': times[period].split('-')[1],
          'subject': cell['subject'] ?? 'vide',
          'teacher': cell['teacher'] ?? 'vide',
          'hall': cell['hall'] ?? 'vide',
          'type': cell['type'] ?? 'vide',
        });
      }
    }

    try {
      await FirebaseFirestore.instance
          .collection('tables')
          .doc(widget.tableId)
          .update({
            'classes': flatSchedule,
            // يمكنك هنا أيضًا تحديث القيم التالية إن كانت موجودة:
            'group': widget.tableData['group'] ?? '',
            'section': widget.tableData['section'] ?? '',
            'title': widget.tableData['title'] ?? '',
            'year': widget.tableData['year'] ?? '',
          });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("تم حفظ التعديلات بنجاح")));
      Navigator.pop(context);
    } catch (e) {
      print('Error updating table: $e');
    }
  }

  Widget buildGridTable() {
    List<Widget> cells = [];

    // الصف العلوي لعناوين الأعمدة (الفترات الزمنية)
    cells.add(
      Container(
        padding: const EdgeInsets.all(8),
        color: Colors.teal[100],
        child: const Text(
          'Day/Period',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );

    for (var time in times)
      cells.add(
        Container(
          padding: const EdgeInsets.all(8),
          color: Colors.teal[100],
          child: Text(
            time,
            style: const TextStyle(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
      );

    // إضافة الصفوف التالية (كل يوم وفتراته)
    for (int day = 0; day < 7; day++) {
      // عمود اسم اليوم
      cells.add(
        Container(
          padding: const EdgeInsets.all(8),
          color: Colors.teal[50],
          child: Text(days[day]),
        ),
      );

      // أعمدة الفترات (الحصص)
      for (int period = 0; period < 7; period++) {
        final cellData = schedule[day][period];
        cells.add(
          GestureDetector(
            onTap: () => editCell(day, period),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey),
                color: Colors.white,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    cellData['subject'] ?? 'vide',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    cellData['teacher'] ?? 'vide',
                    style: const TextStyle(fontSize: 12),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    cellData['hall'] ?? 'vide',
                    style: const TextStyle(fontSize: 12),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    cellData['type'] ?? 'vide',
                    style: const TextStyle(fontSize: 12),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        );
      }
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: 800,
        child: GridView.count(
          crossAxisCount: 8,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: cells,
        ),
      ),
    );
  }

  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF50C2C9),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const SizedBox(height: 40),
            Row(
              children: [
                const SizedBox(width: 30),
                const Icon(Icons.edit_calendar, size: 50, color: Colors.black),
                const SizedBox(width: 20),
                Text(
                  'Edit Schedule',
                  style: Theme.of(context).textTheme.titleMedium!.copyWith(
                    color: Colors.black,
                    fontWeight: FontWeight.bold,
                    fontSize: 30,
                  ),
                ),
                const SizedBox(width: 20),
                IconButton(
                  icon: const Icon(Icons.save, size: 30, color: Colors.black),
                  onPressed: saveChanges,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Palete(
              cuTitel: 'Edit Schedule',
              child: SingleChildScrollView(
                scrollDirection: Axis.vertical,
                child: buildGridTable(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
