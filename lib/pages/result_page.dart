// // // //path: lib\pages\result_page.dart
// // // import 'package:flutter/material.dart';

// // // class ResultPage extends StatelessWidget {
// // //   final int? sys;
// // //   final int? dia;
// // //   final int? pulse;

// // //   const ResultPage({
// // //     super.key,
// // //     this.sys,
// // //     this.dia,
// // //     this.pulse,
// // //   });

// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       appBar: AppBar(title: const Text('Result')),
// // //       body: Center(
// // //         child: Column(
// // //           mainAxisAlignment: MainAxisAlignment.center,
// // //           children: [
// // //             Text('SYS: ${sys ?? "-"}', style: const TextStyle(fontSize: 24)),
// // //             Text('DIA: ${dia ?? "-"}', style: const TextStyle(fontSize: 24)),
// // //             Text('PULSE: ${pulse ?? "-"}', style: const TextStyle(fontSize: 24)),
// // //           ],
// // //         ),
// // //       ),
// // //     );
// // //   }
// // // }




// // // lib/pages/result_page.dart
// // import 'dart:convert';
// // import 'package:flutter/material.dart';

// // class ResultPage extends StatelessWidget {
// //   final String? sysImage;
// //   final String? diaImage;
// //   final String? pulseImage;

// //   const ResultPage({
// //     super.key,
// //     this.sysImage,
// //     this.diaImage,
// //     this.pulseImage,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       appBar: AppBar(title: const Text('Result')),
// //       body: SingleChildScrollView(
// //         child: Column(
// //           mainAxisAlignment: MainAxisAlignment.center,
// //           children: [
// //             const SizedBox(height: 20),
// //             sysImage != null
// //                 ? Image.memory(base64Decode(sysImage!))
// //                 : const Text("SYS: -"),
// //             const SizedBox(height: 20),
// //             diaImage != null
// //                 ? Image.memory(base64Decode(diaImage!))
// //                 : const Text("DIA: -"),
// //             const SizedBox(height: 20),
// //             pulseImage != null
// //                 ? Image.memory(base64Decode(pulseImage!))
// //                 : const Text("PULSE: -"),
// //           ],
// //         ),
// //       ),
// //     );
// //   }
// // }





// // import 'package:flutter/material.dart';
// // import 'dart:convert';

// // class ResultPage extends StatelessWidget {
// //   final Map<String, dynamic>? result;

// //   const ResultPage({super.key, this.result});

// //   @override
// //   Widget build(BuildContext context) {
// //     if (result == null) return const SizedBox();

// //     return Scaffold(
// //       appBar: AppBar(title: const Text('Result')),
// //       body: SingleChildScrollView(
// //         child: Column(
// //           children: result!.entries.map((entry) {
// //             String label = entry.key;
// //             Map data = entry.value;
// //             List images = data['digits_images'] ?? [];

// //             return Column(
// //               crossAxisAlignment: CrossAxisAlignment.start,
// //               children: [
// //                 Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
// //                 Wrap(
// //                   children: images.map<Widget>((imgBase64) {
// //                     return Padding(
// //                       padding: const EdgeInsets.all(4.0),
// //                       child: Image.memory(
// //                         base64Decode(imgBase64),
// //                         width: 50,
// //                         height: 50,
// //                       ),
// //                     );
// //                   }).toList(),
// //                 ),
// //               ],
// //             );
// //           }).toList(),
// //         ),
// //       ),
// //     );
// //   }
// // }


// //new 1
// import 'package:flutter/material.dart';
// import 'dart:convert';

// class ResultPage extends StatelessWidget {
//   final Map<String, dynamic>? result;

//   const ResultPage({super.key, this.result});

//   @override
//   Widget build(BuildContext context) {
//     if (result == null) return const SizedBox();

//     return Scaffold(
//       appBar: AppBar(title: const Text('Result')),
//       body: SingleChildScrollView(
//         padding: const EdgeInsets.all(8),
//         child: Column(
//           children: result!.entries.map((entry) {
//             String label = entry.key;
//             Map data = entry.value;
//             List images = data['digits_images'] ?? [];
//             List values = data['digits_values'] ?? [];
//             List seg_images = data['segmented_images'] ?? []; // รูปที่ใช้หา segment

//             return Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const SizedBox(height: 12),
//                 Text(label, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

//                 // --- รูป digit + OCR value ---
//                 Wrap(
//                   spacing: 6,
//                   runSpacing: 6,
//                   children: List.generate(images.length, (i) {
//                     return Column(
//                       children: [
//                         Image.memory(
//                           base64Decode(images[i]),
//                           width: 50,
//                           height: 50,
//                         ),
//                         const SizedBox(height: 2),
//                         Text(values[i]?.toString() ?? "-", style: const TextStyle(fontSize: 14)),
//                       ],
//                     );
//                   }),
//                 ),

//                 const SizedBox(height: 8),
//                 if (seg_images.isNotEmpty) ...[
//                   const Text("Segmented View:", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
//                   Wrap(
//                     spacing: 6,
//                     runSpacing: 6,
//                     children: seg_images.map<Widget>((imgBase64) {
//                       return Image.memory(
//                         base64Decode(imgBase64),
//                         width: 50,
//                         height: 50,
//                       );
//                     }).toList(),
//                   ),
//                 ],

//                 const Divider(height: 20, thickness: 1),
//               ],
//             );
//           }).toList(),
//         ),
//       ),
//     );
//   }
// }

//หน้าตรวจสอบจริง result_page.dart
// lib/pages/result_page.dart
// lib/pages/result_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/profile_model.dart';
import '../database/db_helper.dart';
import '../models/measurement_model.dart';
import '../utils/bp_threshold.dart';
import '../utils/ui_scale.dart';
import '../asset/birth_date_picker.dart';
import '../asset/time_picker.dart';

class ResultPage extends StatefulWidget {
  final ProfileModel profile;
  final Map<String, dynamic> result; // ค่าจาก Python API

  const ResultPage({super.key, required this.profile, required this.result});

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  final TextEditingController sysController = TextEditingController();
  final TextEditingController diaController = TextEditingController();
  final TextEditingController pulseController = TextEditingController();

  String status = '';

  int selectedDay = 1;
  int selectedMonth = 0;
  int selectedYear = 2566;

  int selectedHour = 0;
  int selectedMinute = 0;

  Timer? _timer;

  String currentDate = '';
  String currentTime = '';

  @override
  void initState() {
    super.initState();

    // เติมค่า SYS/DIA/PULSE จาก Python API
    sysController.text = widget.result['_7seg_values']['SYS']?.toString() ?? '';
    diaController.text = widget.result['_7seg_values']['DIA']?.toString() ?? '';
    pulseController.text = widget.result['_7seg_values']['PULSE']?.toString() ?? '';

    // คำนวณ status ทันที
    _updateStatus();

    // ตั้งค่าเวลาเป็นเวลาปัจจุบัน หรือเวลาที่ถ่ายภาพ
    DateTime now = DateTime.now();
    selectedDay = now.day;
    selectedMonth = now.month - 1;
    selectedYear = now.year + 543;
    selectedHour = now.hour;
    selectedMinute = now.minute;

    _updateDateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateDateTime());

    sysController.addListener(_updateStatus);
    diaController.addListener(_updateStatus);
  }

  @override
  void dispose() {
    _timer?.cancel();
    sysController.dispose();
    diaController.dispose();
    pulseController.dispose();
    super.dispose();
  }

  void _updateDateTime() {
    final now = DateTime.now();
    final formatter = DateFormat('dd/MM');
    setState(() {
      currentDate = '${formatter.format(now)}/${now.year + 543}';
      currentTime = DateFormat.Hm().format(now);
    });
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

  Future<void> _saveMeasurement() async {
    if (sysController.text.isEmpty ||
        diaController.text.isEmpty ||
        pulseController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('กรุณากรอกค่าทั้งหมด')),
      );
      return;
    }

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

    final int age = widget.profile.age;
    final String finalStatus = BpThreshold.getBpStatus(age, sys, dia);

    final measurement = MeasurementModel(
      profileId: widget.profile.profileId,
      sys: sys,
      dia: dia,
      pulse: pulse,
      recordDate: recordDate,
      status: finalStatus,
    );

    await DBHelper().insertMeasurement(measurement);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('บันทึกข้อมูลสำเร็จ!')),
    );

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final double padding = UIScale.space(context, 25);
    final double containerPadding = UIScale.space(context, 30);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          'Blood Pressure',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: UIScale.font(context, 20),
          ),
        ),
        backgroundColor: const Color(0xFF59A78C),
        toolbarHeight: UIScale.space(context, 70),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'ตรวจสอบค่าความดันโลหิต',
              style: TextStyle(
                fontSize: UIScale.font(context, 22),
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2B6853),
              ),
            ),
            SizedBox(height: UIScale.space(context, 20)),

            // SYS - DIA - PULSE Container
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

            // Picker วันเวลา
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
                        setState(() {
                          selectedDay = d;
                          selectedMonth = m;
                          selectedYear = y;
                        });
                      },
                    )
                  ),
                ),
                Expanded(
                  child: Padding(padding: EdgeInsets.only(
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

            // Status Box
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

            // Buttons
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
                ElevatedButton(
                  onPressed: _saveMeasurement,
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
