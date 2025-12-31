import 'package:flutter/material.dart';
import '/asset/birth_date_picker.dart';
import '../models/profile_model.dart';
import '../database/db_helper.dart';

class NewProfilePage extends StatefulWidget {
  final ProfileModel? existingProfile;
  const NewProfilePage({super.key, this.existingProfile});

  @override
  State<NewProfilePage> createState() => _NewProfilePageState();
}

class _NewProfilePageState extends State<NewProfilePage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();

  int _day = 1;
  int _month = 0;
  int _year = DateTime.now().year + 543;
  String? _gender;

  DateTime get birth_date => DateTime(_year - 543, _month + 1, _day);

  int calculateAge(DateTime birth_date) {
    DateTime today = DateTime.now();
    int age = today.year - birth_date.year;
    if (today.month < birth_date.month ||
        (today.month == birth_date.month && today.day < birth_date.day)) {
      age--;
    }
    return age;
  }

  @override
  void initState() {
    super.initState();

    if (widget.existingProfile != null) {
      _nameController.text = widget.existingProfile!.name;
      _day = widget.existingProfile!.birth_date.day;
      _month = widget.existingProfile!.birth_date.month - 1;
      _year = widget.existingProfile!.birth_date.year + 543;
      _gender = widget.existingProfile!.gender;
    }
  }

  Future<void> _confirmDelete() async {
    bool? confirm = await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('ยืนยันการลบ'),
          content: const Text('คุณต้องการลบโปรไฟล์นี้จริงหรือไม่?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('ลบ',style: TextStyle(color: Color.fromARGB(255, 0, 110, 254))),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('ยกเลิก',style: TextStyle(color: Colors.red),),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      Navigator.pop(context, 'delete');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingProfile != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        title: Text(
          isEditing ? 'แก้ไขโปรไฟล์' : 'สร้างโปรไฟล์ใหม่',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        backgroundColor: const Color(0xFF59A78C),
        toolbarHeight: 70,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'ชื่อ',
                  labelStyle: TextStyle(color: Colors.black87),
                  border: OutlineInputBorder(),
                ),
                style: const TextStyle(color: Colors.black87),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'กรุณากรอกชื่อ';
                  return null;
                },
              ),

              const SizedBox(height: 20),

              const Center(
                child: Text(
                  'ระบุ วัน/เดือน/ปีเกิด',
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 16,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 70),
                child: BirthDatePicker(
                  initialDay: _day,
                  initialMonth: _month,
                  initialYear: _year,
                  onChanged: (day, month, year) {
                    setState(() {
                      _day = day;
                      _month = month;
                      _year = year;
                    });
                  },
                ),
              ),

              const SizedBox(height: 8),

              Center(
                child: Text(
                  'อายุ: ${calculateAge(birth_date)} ปี',
                  style: const TextStyle(color: Colors.black87),
                ),
              ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                value: _gender,
                hint: const Text('เลือกเพศสภาพ', style: TextStyle(color: Colors.black87)),
                dropdownColor: Colors.white,
                items: const [
                  DropdownMenuItem(
                    value: 'ชาย',
                    child: Text('ชาย', style: TextStyle(color: Colors.black87)),
                  ),
                  DropdownMenuItem(
                    value: 'หญิง',
                    child: Text('หญิง', style: TextStyle(color: Colors.black87)),
                  ),
                ],
                onChanged: (value) => setState(() => _gender = value),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'กรุณาเลือกเพศสภาพ';
                  return null;
                },
              ),

              const SizedBox(height: 30),

              // ========= ปุ่ม =========
              if (isEditing)
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _confirmDelete,
                        label: const Text(
                          'ลบโปรไฟล์',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red.shade400,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 30),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate() && _gender != null) {
                            final db = DBHelper();
                            await db.updateProfile(
                              ProfileModel(
                                profileId: widget.existingProfile!.profileId,
                                name: _nameController.text,
                                birth_date: birth_date,
                                gender: _gender!,
                              ),
                            );

                            // 👉 ส่งสัญญาณว่าอัปเดตแล้ว
                            Navigator.pop(context, true);
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color.fromARGB(255, 0, 110, 254),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                        child: const Text(
                          'บันทึกโปรไฟล์',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              else
                Center(
                  child: SizedBox(
                    width: 220,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate() && _gender != null) {
                          final db = DBHelper();
                          await db.insertProfile(
                            ProfileModel(
                              name: _nameController.text,
                              birth_date: birth_date,
                              gender: _gender!,
                            ),
                          );

                          // 👉 บอกหน้าเดิมว่าเพิ่มใหม่แล้ว
                          Navigator.pop(context, true);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 0, 110, 254),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                      ),
                      child: const Text(
                        'บันทึกโปรไฟล์',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }
}
