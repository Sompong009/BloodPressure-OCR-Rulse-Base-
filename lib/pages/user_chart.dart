// path: lib/pages/user_chart.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/profile_model.dart';
import '../database/db_helper.dart';
import '../models/measurement_model.dart';
import 'package:intl/intl.dart';
import '../utils/ui_scale.dart';

class UserChartPage extends StatefulWidget {
  final ProfileModel profile;

  const UserChartPage({super.key, required this.profile});

  @override
  State<UserChartPage> createState() => _UserChartPageState();
}

class _UserChartPageState extends State<UserChartPage> {
  String selectedRange = '';
  List<MeasurementModel> measurements = [];
  double? averageMAP;

  final ranges = {
    '24h': '24 ชั่วโมง',
    '1w': '1 สัปดาห์',
    '2w': '2 สัปดาห์',
    '1m': '1 เดือน',
    '1y': '1 ปี',
  };

  String mapLevel(double? map) {
    if (map == null) return '-';
    if (map < 65) return 'ต่ำ';
    if (map <= 110) return 'ปกติ';
    return 'สูง';
  }

  double? calculateAverage(String field) {
    if (measurements.isEmpty) return null;
    List<double> values;
    switch (field) {
      case 'sys':
        values = measurements.map((e) => e.sys.toDouble()).toList();
        break;
      case 'dia':
        values = measurements.map((e) => e.dia.toDouble()).toList();
        break;
      case 'pulse':
        values = measurements.map((e) => e.pulse.toDouble()).toList();
        break;
      default:
        return null;
    }
    return values.fold(0.0, (prev, e) => prev + e) / values.length;
  }

  List<String> xLabels = [];

  @override
  void initState() {
    super.initState();
    selectedRange = '';
  }

  Future<void> _loadData() async {
    if (selectedRange.isEmpty) return;

    final allMeasurements =
        await DBHelper().getMeasurements(widget.profile.profileId);

    final now = DateTime.now();
    DateTime from;

    switch (selectedRange) {
      case '24h':
        from = now.subtract(const Duration(hours: 24));
        break;
      case '1w':
        from = now.subtract(const Duration(days: 7));
        break;
      case '2w':
        from = now.subtract(const Duration(days: 14));
        break;
      case '1m':
        from = now.subtract(const Duration(days: 30));
        break;
      case '1y':
        from = DateTime(now.year - 1, now.month, now.day);
        break;
      default:
        from = now;
    }

    setState(() {
      measurements =
          allMeasurements.where((m) => m.recordDate.isAfter(from)).toList();
      if (measurements.isNotEmpty) {
        averageMAP = measurements
            .map((e) => (e.sys + 2 * e.dia) / 3)
            .fold(0.0, (prev, elem) => prev + elem) / measurements.length;
      } else {
        averageMAP = null;
      }
    });
  }

  String _monthShortThai(int month) {
    const months = [
      '',
      'ม.ค.',
      'ก.พ.',
      'มี.ค.',
      'เม.ย.',
      'พ.ค.',
      'มิ.ย.',
      'ก.ค.',
      'ส.ค.',
      'ก.ย.',
      'ต.ค.',
      'พ.ย.',
      'ธ.ค.'
    ];
    return months[month];
  }

  List<FlSpot> _buildSpots(String field) {
    List<FlSpot> localSpots = [];
    List<String> localXLabels = [];

    if (measurements.isEmpty) {
      xLabels = [];
      return localSpots;
    }

    // sort measurements by date
    measurements.sort((a, b) => a.recordDate.compareTo(b.recordDate));

    List<List<MeasurementModel>> groups = [];

    switch (selectedRange) {
      case '24h':
        for (var i = 0; i < 24; i += 4) {
          var group = measurements
              .where((m) => m.recordDate.hour >= i && m.recordDate.hour < i + 4)
              .toList();
          if (group.isNotEmpty) groups.add(group);
        }
        break;

      case '1w':
        var startDate = measurements.first.recordDate;
        for (var i = 0; i <= measurements.last.recordDate.difference(startDate).inDays; i++) {
          var day = startDate.add(Duration(days: i));
          var group = measurements
              .where((m) =>
                  m.recordDate.year == day.year &&
                  m.recordDate.month == day.month &&
                  m.recordDate.day == day.day)
              .toList();
          if (group.isNotEmpty) groups.add(group);
        }
        break;

      case '2w':
        var startDate = measurements.first.recordDate;
        for (var i = 0; i <= measurements.last.recordDate.difference(startDate).inDays; i += 2) {
          var group = measurements
              .where((m) =>
                  !m.recordDate.isBefore(startDate.add(Duration(days: i))) &&
                  m.recordDate
                      .isBefore(startDate.add(Duration(days: i + 2))))
              .toList();
          if (group.isNotEmpty) groups.add(group);
        }
        break;

      case '1m':
        // dynamic chunk size based on number of unique days
        var uniqueDays = measurements.map((e) => DateTime(e.recordDate.year, e.recordDate.month, e.recordDate.day)).toSet().toList();
        uniqueDays.sort();

        int chunkDays;
        int len = uniqueDays.length;
        if (len <= 5) {
          chunkDays = 1;
        } else if (len <= 10) {
          chunkDays = 2;
        } else if (len <= 15) {
          chunkDays = 3;
        } else if (len <= 20) {
          chunkDays = 4;
        } else {
          chunkDays = 5;
        }

        for (int i = 0; i < uniqueDays.length; i += chunkDays) {
          var start = uniqueDays[i];
          var endIndex = (i + chunkDays - 1 >= uniqueDays.length) ? uniqueDays.length - 1 : i + chunkDays - 1;
          var end = uniqueDays[endIndex].add(const Duration(days: 1)).subtract(const Duration(seconds: 1));
          var group = measurements
              .where((m) => !m.recordDate.isBefore(start) && !m.recordDate.isAfter(end))
              .toList();
          if (group.isNotEmpty) groups.add(group);
        }
        break;

      case '1y':
        var startDate = measurements.first.recordDate;
        for (var i = 0;
            i <= (measurements.last.recordDate.year - startDate.year) * 12 +
                (measurements.last.recordDate.month - startDate.month);
            i++) {
          var monthDate = DateTime(startDate.year, startDate.month + i);
          var group = measurements
              .where((m) =>
                  m.recordDate.year == monthDate.year &&
                  m.recordDate.month == monthDate.month)
              .toList();
          if (group.isNotEmpty) groups.add(group);
        }
        break;
    }

    for (int i = 0; i < groups.length; i++) {
      var g = groups[i];
      double value = 0;
      switch (field) {
        case 'sys':
          value = g.map((e) => e.sys.toDouble())
                  .fold(0.0, (prev, elem) => prev + elem) /
              g.length;
          break;
        case 'dia':
          value = g.map((e) => e.dia.toDouble())
                  .fold(0.0, (prev, elem) => prev + elem) /
              g.length;
          break;
        case 'pulse':
          value = g.map((e) => e.pulse.toDouble())
                  .fold(0.0, (prev, elem) => prev + elem) /
              g.length;
          break;
      }

      localSpots.add(FlSpot(i.toDouble(), value));

      DateTime lastDate = g.last.recordDate;
      switch (selectedRange) {
        case '24h':
          localXLabels.add(DateFormat('HH:00').format(lastDate));
          break;
        case '1w':
        case '2w':
        case '1m':
          localXLabels.add('${lastDate.day} ${_monthShortThai(lastDate.month)}');
          break;
        case '1y':
          localXLabels.add(_monthShortThai(lastDate.month));
          break;
      }
    }

    xLabels = localXLabels;
    return localSpots;
  }

  LineTouchData _touchStyle({required bool showYValue, double fontSize = 12}) {
    return LineTouchData(
      enabled: showYValue,
      handleBuiltInTouches: true,
      touchTooltipData: LineTouchTooltipData(
        tooltipPadding: const EdgeInsets.all(6),
        tooltipMargin: 8,
        getTooltipItems: (touchedSpots) {
          return touchedSpots.map((spot) {
            return LineTooltipItem(
              spot.y.toStringAsFixed(0),
              TextStyle(
                color: Colors.white,
                fontSize: fontSize,
              ),
            );
          }).toList();
        },
      ),
    );
  }

  FlTitlesData _titles(double fontSize) {
    return FlTitlesData(
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: 50,
          getTitlesWidget: (value, meta) => Text(
            value.toInt().toString(),
            style: TextStyle(
              color: const Color(0xFF484848),
              fontSize: fontSize,
            ),
          ),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: 1,
          reservedSize: fontSize * 2,
          getTitlesWidget: (value, meta) {
            int idx = value.toInt();
            if (idx < 0 || idx >= xLabels.length) return const SizedBox();
            return Text(
              xLabels[idx],
              style: TextStyle(
                color: const Color(0xFF484848),
                fontSize: fontSize,
              ),
            );
          },
        ),
      ),
      topTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: fontSize,
          getTitlesWidget: (value, meta) => const SizedBox(),
        ),
      ),
      rightTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: fontSize * 2,
          getTitlesWidget: (value, meta) => const SizedBox(),
        ),
      ),
    );
  }

  Widget _chartContainer(Widget chart) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(UIScale.space(context, 12)),
        border: Border.all(color: Colors.grey.shade300, width: 1),
      ),
      padding: EdgeInsets.all(UIScale.space(context, 10)),
      margin: EdgeInsets.only(bottom: UIScale.space(context, 25)),
      child: chart,
    );
  }

  Widget _lineChart(String field, Color color, String label) {
    final localSpots = _buildSpots(field);

    if (localSpots.isEmpty) {
      return SizedBox(
        height: UIScale.space(context, 200),
        child: Center(
          child: Text(
            "ไม่พบข้อมูล",
            style: TextStyle(color: Colors.grey.shade400, fontSize: UIScale.font(context, 16)),
          ),
        ),
      );
    }

    return SizedBox(
      height: UIScale.space(context, 200),
      width: double.infinity,
      child: LineChart(
        LineChartData(
          clipData: FlClipData.none(),
          minY: 0,
          maxY: 250,
          lineTouchData: _touchStyle(showYValue: true, fontSize: UIScale.font(context, 12)),
          titlesData: _titles(UIScale.font(context, 10)),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) =>
                FlLine(color: const Color.fromARGB(255, 230, 230, 230), strokeWidth: 0.5),
          ),
          borderData: FlBorderData(show: true),
          lineBarsData: [
            LineChartBarData(
              spots: localSpots,
              isCurved: true,
              color: color,
              barWidth: UIScale.space(context, 3),
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, bar, index) => FlDotCirclePainter(
                  radius: UIScale.space(context, 4),
                  color: color,
                  strokeWidth: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double padding = UIScale.space(context, 20);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      body: Padding(
        padding: EdgeInsets.all(padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'ภาพรวมความดัน',
                style: TextStyle(
                  fontSize: UIScale.font(context, 22),
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF2B6853),
                ),
              ),
            ),
            SizedBox(height: UIScale.space(context, 20)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (averageMAP != null)
                  Text(
                    'ค่าความดันเฉลี่ย (MAP): ${averageMAP?.toStringAsFixed(1) ?? '-'} (${mapLevel(averageMAP)})',
                    style: TextStyle(
                      fontSize: UIScale.font(context, 11),
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF484848),
                    ),
                  )
                else
                  Text(
                    'ค่าความดันเฉลี่ย (MAP): - ',
                    style: TextStyle(
                      fontSize: UIScale.font(context, 11),
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF484848),
                    ),
                  ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: UIScale.space(context, 5)),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(UIScale.space(context, 8)),
                  ),
                  child: DropdownButton<String>(
                    value: selectedRange.isEmpty ? null : selectedRange,
                    hint: Text(
                      'เลือก . . .',
                      style: TextStyle(color: Colors.grey, fontSize: UIScale.font(context, 10)),
                    ),
                    underline: const SizedBox(),
                    dropdownColor: Colors.white,
                    icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
                    items: ranges.entries.map((e) {
                      return DropdownMenuItem(
                        value: e.key,
                        child: Text(
                          e.value,
                          style: TextStyle(
                            color: const Color(0xFF484848),
                            fontSize: UIScale.font(context, 12),
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) async {
                      setState(() {
                        selectedRange = val ?? '';
                      });
                      await _loadData();
                    },
                  ),
                )
              ],
            ),
            SizedBox(height: UIScale.space(context, 20)),
            Expanded(
              child: measurements.isEmpty && selectedRange.isEmpty
                  ? Center(
                      child: Text(
                        "ไม่พบข้อมูล",
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: UIScale.font(context, 20),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : SingleChildScrollView(
                      scrollDirection: Axis.vertical,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SYS (Avg): ${calculateAverage('sys')?.toStringAsFixed(1) ?? "-"}',
                            style: TextStyle(
                              fontSize: UIScale.font(context, 14),
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF484848),
                            ),
                          ),
                          _chartContainer(_lineChart('sys', Colors.orange, 'SYS')),
                          Text(
                            'DIA (Avg): ${calculateAverage('dia')?.toStringAsFixed(1) ?? "-"}',
                            style: TextStyle(
                              fontSize: UIScale.font(context, 14),
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF484848),
                            ),
                          ),
                          _chartContainer(_lineChart('dia', Colors.blue, 'DIA')),
                          Text(
                            'Pulse (Avg): ${calculateAverage('pulse')?.toStringAsFixed(1) ?? "-"}',
                            style: TextStyle(
                              fontSize: UIScale.font(context, 14),
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF484848),
                            ),
                          ),
                          _chartContainer(_lineChart('pulse', Colors.red, 'PULSE')),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
