// lib/pages/user_edit.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../models/profile_model.dart';
import '../models/measurement_model.dart';
import '../database/db_helper.dart';
import '../asset/birth_date_picker.dart';
import '../asset/time_picker.dart';
import '../utils/bp_threshold.dart';
import '../utils/ui_scale.dart';

class UserEditPage extends StatefulWidget {
  final ProfileModel profile;
  final MeasurementModel measurement;

  const UserEditPage({super.key, required this.profile, required this.measurement});

  @override
  State<UserEditPage> createState() => _UserEditPageState();
}

class _UserEditPageState extends State<UserEditPage> {
  late TextEditingController sysController;
  late TextEditingController diaController;
  late TextEditingController pulseController;

  int selectedDay = 1;
  int selectedMonth = 0;
  int selectedYear = 2566;

  int selectedHour = 0;
  int selectedMinute = 0;

  String status = '';

  @override
  void initState() {
    super.initState();

    sysController = TextEditingController(text: widget.measurement.sys.toString());
    diaController = TextEditingController(text: widget.measurement.dia.toString());
    pulseController = TextEditingController(text: widget.measurement.pulse.toString());

    final dt = widget.measurement.recordDate;
    selectedDay = dt.day;
    selectedMonth = dt.month - 1;
    selectedYear = dt.year + 543;
    selectedHour = dt.hour;
    selectedMinute = dt.minute;

    _updateStatus();

    sysController.addListener(_updateStatus);
    diaController.addListener(_updateStatus);
  }

  @override
  void dispose() {
    sysController.dispose();
    diaController.dispose();
    pulseController.dispose();
    super.dispose();
  }

  void _updateStatus() {
    final int sys = int.tryParse(sysController.text) ?? 0;
    final int dia = int.tryParse(diaController.text) ?? 0;
    final int age = widget.profile.age;

    if (sys > 0 && dia > 0) {
      setState(() {
        status = BpThreshold.getBpStatus(age, sys, dia);
      });
    } else {
      setState(() {
        status = '';
      });
    }
  }

  /// ⭐ ตรวจว่ามีการแก้ไขจริงไหม
  bool _isChanged() {
    final m = widget.measurement;

    final int sys = int.tryParse(sysController.text) ?? 0;
    final int dia = int.tryParse(diaController.text) ?? 0;
    final int pulse = int.tryParse(pulseController.text) ?? 0;

    final recordDate = DateTime(
      selectedYear - 543,
      selectedMonth + 1,
      selectedDay,
      selectedHour,
      selectedMinute,
    );

    return sys != m.sys ||
        dia != m.dia ||
        pulse != m.pulse ||
        recordDate.compareTo(m.recordDate) != 0;
  }

  Future<void> _saveMeasurement() async {
    final int sys = int.parse(sysController.text);
    final int dia = int.parse(diaController.text);
    final int pulse = int.parse(pulseController.text);

    final recordDate = DateTime(
      selectedYear - 543,
      selectedMonth + 1,
      selectedDay,
      selectedHour,
      selectedMinute,
    );

    final age = widget.profile.age;
    final String finalStatus = BpThreshold.getBpStatus(age, sys, dia);

    final updatedMeasurement = MeasurementModel(
      measurementId: widget.measurement.measurementId,
      profileId: widget.profile.profileId,
      sys: sys,
      dia: dia,
      pulse: pulse,
      recordDate: recordDate,
      status: finalStatus,
      edited: true,
    );

    await DBHelper().updateMeasurement(updatedMeasurement);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('แก้ไขข้อมูลสำเร็จ!')),
    );

    Navigator.pop(context, true);
  }

  Color statusColor(String status) {
    switch (status) {
      case 'ต่ำ':
        return Colors.blueGrey.shade400;
      case 'ปกติ':
        return Colors.green;
      case 'เริ่มสูง':
        return Colors.orange;
      case 'สูง':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showConfirmDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF2F2F2),
        title: Text(
          'ยืนยันการแก้ไข',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: const Color(0xFF59A78C),
            fontSize: UIScale.font(context, 18),
          ),
        ),
        content: Text(
          'คุณต้องการบันทึกการแก้ไขค่าความดันหรือไม่?',
          style: TextStyle(
            color: const Color(0xFF484848),
            fontSize: UIScale.font(context, 14),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _saveMeasurement();
            },
            child: Text(
              'ยืนยัน',
              style: TextStyle(
                color: const Color.fromARGB(255, 0, 110, 254),
                fontWeight: FontWeight.bold,
                fontSize: UIScale.font(context, 14),
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'ยกเลิก',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
                fontSize: UIScale.font(context, 14),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double padding = UIScale.space(context, 25);
    final double containerPadding = UIScale.space(context, 30);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: false, // ให้จัดชิดซ้าย
        title: Padding(
          padding: const EdgeInsets.only(left: 40), // ⬅️ เขยิบซ้าย 5 px
          child: Text(
            'Blood Pressure',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: UIScale.font(context, 25),
            ),
          ),
        ),
        backgroundColor: const Color(0xFF59A78C),
        toolbarHeight: UIScale.space(context, 75),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'แก้ไขข้อมูล',
              style: TextStyle(
                fontSize: UIScale.font(context, 22),
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2B6853),
              ),
            ),
            SizedBox(height: UIScale.space(context, 20)),
            Container(
              padding: EdgeInsets.all(containerPadding),
              margin: EdgeInsets.symmetric(horizontal: UIScale.space(context, 18)),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(UIScale.space(context, 25)),
                border: Border.all(color: const Color(0xFF59A78C), width: UIScale.space(context, 5)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: UIScale.space(context, 10),
                    offset: Offset(UIScale.space(context, 3), UIScale.space(context, 8)),
                  )
                ],
              ),
              child: Column(
                children: [
                  _inputRow('SYS', sysController),
                  SizedBox(height: UIScale.space(context, 15)),
                  _inputRow('DIA', diaController),
                  SizedBox(height: UIScale.space(context, 15)),
                  _inputRow('PULSE', pulseController),
                ],
              ),
            ),
            SizedBox(height: UIScale.space(context, 25)),
            Row(
              children: [
                Expanded(
                  child: Container(
                    margin: EdgeInsets.only(left: UIScale.space(context, 2)),
                    child: BirthDatePicker(
                      initialDay: selectedDay,
                      initialMonth: selectedMonth,
                      initialYear: selectedYear,
                      onChanged: (d, m, y) {
                        final now = DateTime.now();
                        bool isToday = (d == now.day && m + 1 == now.month && y - 543 == now.year);

                        setState(() {
                          selectedDay = d;
                          selectedMonth = m;
                          selectedYear = y;

                          if (isToday) {
                            if (selectedHour > now.hour) selectedHour = now.hour;
                            if (selectedHour == now.hour && selectedMinute > now.minute) {
                              selectedMinute = now.minute;
                            }
                          }
                        });
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: UIScale.space(context, 50),
                      right: UIScale.space(context, 15),
                    ),
                    child: TimePicker(
                      initialHour: selectedHour,
                      initialMinute: selectedMinute,
                      selectedDay: selectedDay,
                      selectedMonth: selectedMonth,
                      selectedYear: selectedYear,
                      onChanged: (h, m) {
                        setState(() {
                          selectedHour = h;
                          selectedMinute = m;
                        });
                      },
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: UIScale.space(context, 25)),
            Container(
              width: UIScale.space(context, 150),
              padding: EdgeInsets.symmetric(
                vertical: UIScale.space(context, 14),
                horizontal: UIScale.space(context, 18),
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(UIScale.space(context, 50)),
                border: Border.all(color: statusColor(status), width: UIScale.space(context, 4)),
              ),
              child: Text(
                status.isNotEmpty ? status : 'แสดงผล',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: UIScale.font(context, 18),
                  fontWeight: FontWeight.bold,
                  color: statusColor(status),
                ),
              ),
            ),
            SizedBox(height: UIScale.space(context, 30)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade400,
                    padding: EdgeInsets.symmetric(
                      horizontal: UIScale.space(context, 20),
                      vertical: UIScale.space(context, 14),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(UIScale.space(context, 25)),
                    ),
                  ),
                  child: Text(
                    'ยกเลิก',
                    style: TextStyle(
                      fontSize: UIScale.font(context, 16),
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),

                /// ⭐ บันทึก — ถ้าไม่ได้แก้ → ปิดหน้าเหมือนยกเลิก
                ElevatedButton(
                  onPressed: () {
                    if (!_isChanged()) {
                      Navigator.pop(context);
                    } else {
                      _showConfirmDialog();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 0, 110, 254),
                    padding: EdgeInsets.symmetric(
                      horizontal: UIScale.space(context, 20),
                      vertical: UIScale.space(context, 14),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(UIScale.space(context, 25)),
                    ),
                  ),
                  child: Text(
                    'บันทึก',
                    style: TextStyle(
                      fontSize: UIScale.font(context, 16),
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Row _inputRow(String label, TextEditingController controller) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: UIScale.font(context, 28),
            fontWeight: FontWeight.bold,
            color: const Color(0xFF484848),
          ),
        ),
        SizedBox(
          width: UIScale.space(context, 90),
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            onChanged: (_) => _updateStatus(),
            style: TextStyle(
              fontSize: UIScale.font(context, 20),
              fontWeight: FontWeight.bold,
              color: const Color.fromARGB(255, 169, 96, 96),
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFFF2F2F2),
              contentPadding: EdgeInsets.symmetric(vertical: UIScale.space(context, 8)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(UIScale.space(context, 12)),
                borderSide: BorderSide(color: const Color(0xFF59A78C), width: UIScale.space(context, 2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(UIScale.space(context, 12)),
                borderSide: BorderSide(color: const Color(0xFF59A78C), width: UIScale.space(context, 3)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
