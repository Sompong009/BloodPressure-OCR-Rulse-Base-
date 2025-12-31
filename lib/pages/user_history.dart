// path: lib/pages/user_history.dart

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/profile_model.dart';
import '../database/db_helper.dart';
import '../models/measurement_model.dart';
import '../utils/bp_threshold.dart';
import 'user_edit.dart';
import '../utils/ui_scale.dart'; // ปรับ path ให้ถูกต้อง

class UserHistoryPage extends StatefulWidget {
  final ProfileModel profile;

  const UserHistoryPage({super.key, required this.profile});

  @override
  State<UserHistoryPage> createState() => _UserHistoryPageState();
}

class _UserHistoryPageState extends State<UserHistoryPage> {
  late Future<List<MeasurementModel>> _measurementsFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _measurementsFuture = DBHelper().getMeasurements(widget.profile.profileId);
    setState(() {});
  }

  Future<void> _deleteMeasurement(int id) async {
    final confirm = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("ลบข้อมูล?"),
        content: const Text("คุณต้องการลบข้อมูลนี้หรือไม่?"),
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
      ),
    );

    if (confirm == true) {
      await DBHelper().deleteMeasurement(id);
      _reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: FutureBuilder<List<MeasurementModel>>(
        future: _measurementsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                'ไม่มีข้อมูลการวัดย้อนหลัง',
                style: TextStyle(
                  fontSize: UIScale.font(context, 22),
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF484848),
                ),
              ),
            );
          }

          final measurements = snapshot.data!
            ..sort((a, b) => b.recordDate.compareTo(a.recordDate));

          final latest = measurements.first;
          final older = measurements.length > 1 ? measurements.sublist(1) : [];

          Map<String, List<MeasurementModel>> groupedByDate = {};
          for (var m in older) {
            final key = DateFormat('dd/MM/yyyy').format(m.recordDate);
            groupedByDate.putIfAbsent(key, () => []).add(m);
          }

          return Padding(
            padding: EdgeInsets.all(UIScale.space(context, 16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'ประวัติ',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: UIScale.font(context, 22),
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2B6853),
                  ),
                ),
                SizedBox(height: UIScale.space(context, 16)),
                Expanded(
                  child: ListView(
                    children: [
                      _buildLatestMeasurement(latest, context),
                      SizedBox(height: UIScale.space(context, 12)),
                      ...groupedByDate.entries.map((entry) {
                        final day = entry.key;
                        final dayMeasurements = entry.value;
                        return ExpansionTile(
                          title: Text(
                            day,
                            style: TextStyle(
                              fontSize: UIScale.font(context, 15),
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF484848),
                            ),
                          ),
                          collapsedIconColor: Colors.grey,
                          iconColor: const Color(0xFF2B6853),
                          children: dayMeasurements
                              .map((m) => _buildHistoryRow(m, widget.profile.age, context))
                              .toList(),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ================================
  // Latest Measurement
  // ================================
  Widget _buildLatestMeasurement(MeasurementModel m, BuildContext context) {
    final age = widget.profile.age;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          DateFormat('dd/MM/yyyy HH:mm').format(m.recordDate),
          style: TextStyle(
            fontSize: UIScale.font(context, 16),
            fontWeight: FontWeight.bold,
            color: const Color(0xFF484848),
          ),
        ),
        SizedBox(height: UIScale.space(context, 6)),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: EdgeInsets.all(UIScale.space(context, 12)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(UIScale.space(context, 20)),
                border: Border.all(color: const Color(0xFF59A78C), width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: UIScale.space(context, 6),
                    offset: Offset(UIScale.space(context, 3), UIScale.space(context, 5)),
                  ),
                ],
              ),
              child: Row(
                children: [
                  _latestValueBox(context, "SYS", m.sys, width: UIScale.space(context, 50)),
                  SizedBox(width: UIScale.space(context, 6)),
                  _latestValueBox(context, "DIA", m.dia, width: UIScale.space(context, 50)),
                  SizedBox(width: UIScale.space(context, 6)),
                  _latestValueBox(context, "PULSE", m.pulse, width: UIScale.space(context, 60)),
                  SizedBox(width: UIScale.space(context, 15)),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: UIScale.space(context, 20)), // ขยับขวา 3px
                      child: Text(
                        BpThreshold.getBpStatus(age, m.sys, m.dia),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: UIScale.font(context, 16),
                          fontWeight: FontWeight.bold,
                          color: _getBpColor(BpThreshold.getBpStatus(age, m.sys, m.dia)),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UserEditPage(
                                profile: widget.profile,
                                measurement: m,
                              ),
                            ),
                          );
                          _reload();
                        },
                        child: Icon(Icons.edit, color: Colors.blue, size: UIScale.space(context, 20)),
                      ),
                      SizedBox(width: UIScale.space(context, 4)),
                      GestureDetector(
                        onTap: () => _deleteMeasurement(m.measurementId!),
                        child: Icon(Icons.delete, color: Colors.red, size: UIScale.space(context, 20)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (m.edited)
              Positioned(
                top: -UIScale.space(context, 5),
                right: 0,
                child: Container(
                  padding: EdgeInsets.all(UIScale.space(context, 2)),
                  decoration: BoxDecoration(
                    color: const Color(0xFF59A78C),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.edit_note,
                    size: UIScale.space(context, 16),
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  // ================================
  // Old Measurement Row
  // ================================
  Widget _buildHistoryRow(MeasurementModel m, int age, BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: UIScale.space(context, 4)),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: UIScale.space(context, 8),
              vertical: UIScale.space(context, 6),
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(UIScale.space(context, 12)),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: UIScale.space(context, 40),
                  child: Text(
                    DateFormat('HH:mm').format(m.recordDate),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF484848),
                      fontSize: UIScale.font(context, 10),
                    ),
                  ),
                ),
                SizedBox(width: UIScale.space(context, 8)),
                Expanded(
                  child: Row(
                    children: [
                      _oldValueBox(context, "SYS", m.sys, width: UIScale.space(context, 45)),
                      SizedBox(width: UIScale.space(context, 4)),
                      _oldValueBox(context, "DIA", m.dia, width: UIScale.space(context, 45)),
                      SizedBox(width: UIScale.space(context, 4)),
                      _oldValueBox(context, "PULSE", m.pulse, width: UIScale.space(context, 45)),
                      SizedBox(width: UIScale.space(context, 8)),
                      Flexible(
                        child: Padding(
                          padding: EdgeInsets.only(left: UIScale.space(context, 20)), // ขยับขวา 3px
                          child: Text(
                            BpThreshold.getBpStatus(age, m.sys, m.dia),
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: UIScale.font(context, 12),
                              color: _getBpColor(BpThreshold.getBpStatus(age, m.sys, m.dia)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GestureDetector(
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => UserEditPage(
                              profile: widget.profile,
                              measurement: m,
                            ),
                          ),
                        );
                        _reload();
                      },
                      child: Icon(Icons.edit, color: Colors.blue, size: UIScale.space(context, 20)),
                    ),
                    SizedBox(width: UIScale.space(context, 4)),
                    GestureDetector(
                      onTap: () => _deleteMeasurement(m.measurementId!),
                      child: Icon(Icons.delete, color: Colors.red, size: UIScale.space(context, 20)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (m.edited)
            Positioned(
              top: -UIScale.space(context, 5),
              right: 0,
              child: Container(
                padding: EdgeInsets.all(UIScale.space(context, 2)),
                decoration: const BoxDecoration(
                  color: Color.fromARGB(255, 255, 255, 255),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.edit_note,
                  size: UIScale.space(context, 16),
                  color: Color(0xFF4E9677),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ================================
  // Helper Widgets
  // ================================
  Widget _latestValueBox(BuildContext context, String label, dynamic value,
      {double fontSize = 15, double width = 65}) {
    return Container(
      width: width,
      padding: EdgeInsets.symmetric(
        vertical: UIScale.space(context, 4),
        horizontal: UIScale.space(context, 4),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: UIScale.font(context, fontSize - 4),
              fontWeight: FontWeight.bold,
              color: const Color(0xFF484848),
            ),
          ),
          Text(
            "$value",
            style: TextStyle(
              fontSize: UIScale.font(context, fontSize),
              fontWeight: FontWeight.bold,
              color: const Color(0xFF484848),
            ),
          ),
        ],
      ),
    );
  }

  Widget _oldValueBox(BuildContext context, String label, dynamic value,
      {double fontSize = 12, double width = 57}) {
    return Container(
      width: width,
      padding: EdgeInsets.symmetric(
        vertical: UIScale.space(context, 2),
        horizontal: UIScale.space(context, 4),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: UIScale.font(context, fontSize - 4),
              fontWeight: FontWeight.bold,
              color: const Color(0xFF484848),
            ),
          ),
          Text(
            "$value",
            style: TextStyle(
              fontSize: UIScale.font(context, fontSize),
              fontWeight: FontWeight.bold,
              color: const Color(0xFF484848),
            ),
          ),
        ],
      ),
    );
  }

  Color _getBpColor(String status) {
    switch (status) {
      case 'ต่ำ':
        return Colors.blueGrey.shade400;
      case 'ปกติ':
        return Colors.green;
      case 'เริ่มสูง':
        return Colors.orange;
      case 'สูง':
        return Colors.red;
    }
    return Colors.grey;
  }
}
