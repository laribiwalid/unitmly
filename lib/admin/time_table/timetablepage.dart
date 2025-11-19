import 'package:app6/admin/time_table/edit_table_page.dart';
import 'package:app6/widget/palete.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart';
import 'dart:io';

class ClassModel {
  final String day;
  final String startTime;
  final String endTime;
  final String subject;
  final String teacher;
  final String hall;
  final String type;

  ClassModel(
    this.day,
    this.startTime,
    this.endTime,
    this.subject,
    this.teacher,
    this.hall,
    this.type,
  );

  Map<String, dynamic> toMap() {
    return {
      'day': day,
      'startTime': startTime,
      'endTime': endTime,
      'subject': subject,
      'teacher': teacher,
      'hall': hall,
      'type': type,
    };
  }
}

class TableModel {
  final String title;
  final String group;
  final String section;
  final String year;
  final List<ClassModel> classes;

  TableModel(this.title, this.group, this.section, this.year, this.classes);

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'group': group,
      'section': section,
      'year': year,
      'classes': classes.map((c) => c.toMap()).toList(),
    };
  }
}

class TablesPage extends StatefulWidget {
  const TablesPage({Key? key}) : super(key: key);

  @override
  State<TablesPage> createState() => _TablesPageState();
}

class _TablesPageState extends State<TablesPage> {
  String? group;
  String? section;
  String? year;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F6F4),

      body: Container(
        color: const Color(0xFF50C2C9),
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 40),
              Row(
                children: [
                  SizedBox(width: 50),
                  Icon(
                    Icons.table_chart_outlined,
                    size: 50,
                    color: Colors.black,
                  ),
                  SizedBox(width: 20),
                  Text(
                    'Schedule',
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 30,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),
              Palete(
                cuTitel: 'Schedules',
                child: StreamBuilder<QuerySnapshot>(
                  stream:
                      FirebaseFirestore.instance
                          .collection('tables')
                          .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting)
                      return const Center(child: CircularProgressIndicator());
                    if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
                      return const Center(
                        child: Text("لا توجد جداول مضافة بعد"),
                      );

                    var tables = snapshot.data!.docs;

                    return GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, // Two tables in one line
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            childAspectRatio:
                                1, // Adjust aspect ratio as needed
                          ),
                      itemCount: tables.length,
                      itemBuilder: (context, index) {
                        var table =
                            tables[index].data() as Map<String, dynamic>;
                        return Card(
                          margin: const EdgeInsets.all(0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.shade300,
                                  blurRadius: 4,
                                  offset: const Offset(2, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                ListTile(
                                  title: Text(table['title'] ?? 'بدون عنوان'),
                                  subtitle: Text(
                                    "المجموعة: ${table['group']} - السنة: ${table['year']}",
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () async {
                                      await FirebaseFirestore.instance
                                          .collection('tables')
                                          .doc(tables[index].id)
                                          .delete();
                                    },
                                  ),
                                  onTap: () {},
                                ),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder:
                                            (context) => EditTablePage(
                                              tableId: tables[index].id,
                                              tableData: table,
                                            ),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.edit, size: 16),
                                  label: const Text("Edit Table"),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF50C2C9),
                                  ),
                                ),
                              ],
                            ),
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
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ElevatedButton.icon(
            onPressed: pickExcelFile,
            icon: const Icon(Icons.upload_file),
            label: const Text("إضافة من Excel"),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF50C2C9),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              textStyle: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> pickExcelFile() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.any,
        // تأكد أنها بصيغة صحيحة
        withData: false, // لتقليل التحميل على الذاكرة
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;

        if (file.extension != 'xlsx') {
          print('الملف المختار ليس من نوع Excel');
          return;
        }

        String? filePath = file.path;

        if (filePath != null && File(filePath).existsSync()) {
          print('تم اختيار الملف: $filePath');
          readExcelFile(filePath);
        } else {
          print('المسار غير صالح أو الملف غير موجود');
        }
      } else {
        print('لم يتم اختيار أي ملف');
      }
    } catch (e) {
      print('حدث خطأ أثناء اختيار الملف: $e');
    }
  }

  void readExcelFile(String path) async {
    try {
      var file = File(path);
      var bytes = await file.readAsBytes();
      var excel = Excel.decodeBytes(bytes);

      for (var table in excel.tables.keys) {
        var sheet = excel.tables[table];
        if (sheet == null) continue;

        List<ClassModel> classes = [];

        for (int i = 1; i < sheet.rows.length; i++) {
          var row = sheet.rows[i];

          // استخدم "vide" لو القيمة null أو فارغة
          String Daye =
              (row.length > 0 &&
                      row[0]?.value != null &&
                      row[0]!.value.toString().trim().isNotEmpty)
                  ? row[0]!.value.toString()
                  : 'vide';

          String startTime =
              (row.length > 1 &&
                      row[1]?.value != null &&
                      row[1]!.value.toString().trim().isNotEmpty)
                  ? row[1]!.value.toString()
                  : 'vide';

          String endTime =
              (row.length > 2 &&
                      row[2]?.value != null &&
                      row[2]!.value.toString().trim().isNotEmpty)
                  ? row[2]!.value.toString()
                  : 'vide';

          String modele =
              (row.length > 3 &&
                      row[3]?.value != null &&
                      row[3]!.value.toString().trim().isNotEmpty)
                  ? row[3]!.value.toString()
                  : 'vide';

          String teacher =
              (row.length > 4 &&
                      row[4]?.value != null &&
                      row[4]!.value.toString().trim().isNotEmpty)
                  ? row[4]!.value.toString()
                  : 'vide';

          String hall =
              (row.length > 4 &&
                      row[5]?.value != null &&
                      row[5]!.value.toString().trim().isNotEmpty)
                  ? row[5]!.value.toString()
                  : 'vide';
          String type =
              (row.length > 4 &&
                      row[6]?.value != null &&
                      row[6]!.value.toString().trim().isNotEmpty)
                  ? row[6]!.value.toString()
                  : 'vide';
          group =
              (row.length > 4 &&
                      row[7]?.value != null &&
                      row[7]!.value.toString().trim().isNotEmpty)
                  ? row[7]!.value.toString()
                  : 'vide';
          section =
              (row.length > 4 &&
                      row[8]?.value != null &&
                      row[8]!.value.toString().trim().isNotEmpty)
                  ? row[8]!.value.toString()
                  : 'vide';
          year =
              (row.length > 4 &&
                      row[10]?.value != null &&
                      row[10]!.value.toString().trim().isNotEmpty)
                  ? row[10]!.value.toString()
                  : 'vide';
          classes.add(
            ClassModel(Daye, startTime, endTime, modele, teacher, hall, type),
          );
        }

        TableModel tableModel = TableModel(
          table,
          group!,
          section!,
          year!,
          classes,
        );

        await FirebaseFirestore.instance
            .collection('tables')
            .add(tableModel.toMap());
      }

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("تم رفع الجدول بنجاح")));
    } catch (e) {
      print('Error reading excel file: $e');
    }
  }
}
