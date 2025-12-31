// path: lib/pages/user_home.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_application_test1/pages/user_chart.dart';
import '../models/profile_model.dart';
import 'package:intl/intl.dart';
import 'add_measurement.dart';
import '../database/db_helper.dart';
import '../utils/bp_threshold.dart';
import 'user_history.dart';
import 'camera_page.dart';

class UserHomePage extends StatefulWidget {
  final ProfileModel profile;
  const UserHomePage({super.key, required this.profile});

  @override
  State<UserHomePage> createState() => _UserHomePageState();
}

class _UserHomePageState extends State<UserHomePage> {
  int _selectedIndex = 1;
  String currentDate = '';
  Timer? _timer;

  int sys = 0;
  int dia = 0;
  int pulse = 0;

  @override
  void initState() {
    super.initState();
    _updateDate();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _updateDate());
    _loadLatestMeasurement();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateDate() {
    final now = DateTime.now();
    final buddhistYear = now.year + 543;
    final formatter = DateFormat('dd/MM');
    setState(() {
      currentDate =
          '${formatter.format(now)}/$buddhistYear ${DateFormat.Hms().format(now)}';
    });
  }

  Widget _getPage(double scale) {
    switch (_selectedIndex) {
      case 0:
        return UserChartPage(profile: widget.profile);
      case 1:
        return _bloodPressurePage(scale);
      case 2:
        return UserHistoryPage(profile: widget.profile);
      default:
        return const Center(child: Text('หน้าไม่พบ'));
    }
  }

  Future<void> _loadLatestMeasurement() async {
    final measurements =
        await DBHelper().getMeasurements(widget.profile.profileId);
    if (measurements.isNotEmpty) {
      final latest = measurements.first;
      setState(() {
        sys = latest.sys;
        dia = latest.dia;
        pulse = latest.pulse;
      });
    } else {
      setState(() {
        sys = 0;
        dia = 0;
        pulse = 0;
      });
    }
  }

  // 🔧 แก้ตรงนี้: ครอบด้วย SingleChildScrollView
  Widget _bloodPressurePage(double scale) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.all(25 * scale),
        child: Column(
          children: [
            Column(
              children: [
                Text(
                  'ความดันโลหิต',
                  style: TextStyle(
                    fontSize: 22 * scale,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2B6853),
                  ),
                ),
                SizedBox(height: 10 * scale),
                Text(
                  currentDate,
                  style: TextStyle(
                    fontSize: 14 * scale,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF484848),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20 * scale),

            Container(
              padding: EdgeInsets.all(30 * scale),
              margin: EdgeInsets.symmetric(horizontal: 24 * scale),
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFFFFFFFF),
                borderRadius: BorderRadius.circular(25 * scale),
                border: Border.all(
                    color: const Color(0xFF59A78C), width: 5 * scale),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF000000)
                        .withAlpha((0.5 * 255).toInt()),
                    blurRadius: 10 * scale,
                    offset: Offset(3 * scale, 8 * scale),
                  )
                ],
              ),
              child: Column(
                children: [
                  _valueRow('SYS', sys, scale),
                  SizedBox(height: 15 * scale),
                  _valueRow('DIA', dia, scale),
                  SizedBox(height: 15 * scale),
                  _valueRow('PULSE', pulse, scale),
                ],
              ),
            ),

            SizedBox(height: 40 * scale),

            _addButton(scale),
            SizedBox(height: 20 * scale),
            _cameraButton(scale),
          ],
        ),
      ),
    );
  }

  Widget _addButton(double scale) {
    return ElevatedButton(
      onPressed: () async {
        final returned = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                AddMeasurementPage(profile: widget.profile),
          ),
        );
        if (returned == true) await _loadLatestMeasurement();
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF59A78C),
        padding: EdgeInsets.symmetric(
            horizontal: 30 * scale, vertical: 16 * scale),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28 * scale,
            height: 28 * scale,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.add,
                color: const Color(0xFF59A78C), size: 22 * scale),
          ),
          SizedBox(width: 12 * scale),
          Text(
            'เพิ่มค่าบันทึกใหม่',
            style: TextStyle(
                fontSize: 16 * scale,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _cameraButton(double scale) {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CameraPage(profile: widget.profile),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF59A78C),
        padding: EdgeInsets.symmetric(
            horizontal: 30 * scale, vertical: 16 * scale),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.camera_enhance,
              color: Colors.white, size: 30 * scale),
          SizedBox(width: 12 * scale),
          Text(
            'ถ่ายภาพค่าความดัน',
            style: TextStyle(
                fontSize: 16 * scale,
                fontWeight: FontWeight.bold,
                color: Colors.white),
          ),
        ],
      ),
    );
  }

  Row _valueRow(String label, int value, double scale) {
    Color valueColor;
    final age = widget.profile.age;

    if (label == 'SYS') {
      valueColor =
          _statusColor(BpThreshold.getSyslen(age, value));
    } else if (label == 'DIA') {
      valueColor =
          _statusColor(BpThreshold.getDialen(age, value));
    } else {
      valueColor = const Color(0xFF484848);
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: 25 * scale,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF484848))),
        Text('$value',
            style: TextStyle(
                fontSize: 22 * scale,
                fontWeight: FontWeight.bold,
                color: valueColor)),
      ],
    );
  }

  Color _statusColor(String status) {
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

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final scale = (width / 375).clamp(0.85, 1.25);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: AppBar(
        titleSpacing: 0,
        title: const Text(
          'Blood Pressure',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF59A78C),
        toolbarHeight: 70 * scale,
      ),
      body: _getPage(scale),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF59A78C),
        currentIndex: _selectedIndex,
        onTap: (index) async {
          setState(() => _selectedIndex = index);
          if (index == 1) await _loadLatestMeasurement();
        },
        selectedItemColor: const Color.fromARGB(255, 54, 101, 85),
        unselectedItemColor: const Color.fromARGB(255, 239, 239, 239),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_sharp),
            label: 'แผนภูมิ',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.monitor_heart_sharp),
            label: 'ความดันโลหิต',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'ประวัติ',
          ),
        ],
      ),
    );
  }
}
