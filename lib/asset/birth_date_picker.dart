// path:lib/asset/birth_date_picker.dart
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

typedef BirthDateChanged = void Function(int day, int month, int year);

class BirthDatePicker extends StatefulWidget {
  final int initialDay;
  final int initialMonth; // 0-11
  final int initialYear; // พ.ศ.
  final BirthDateChanged onChanged;

  const BirthDatePicker({
    super.key,
    required this.initialDay,
    required this.initialMonth,
    required this.initialYear,
    required this.onChanged,
  });

  @override
  State<BirthDatePicker> createState() => _BirthDatePickerState();
}

class _BirthDatePickerState extends State<BirthDatePicker> {
  late int _day;
  late int _month;
  late int _year;

  final List<int> _years =
      List.generate(150, (index) => DateTime.now().year + 543 - index);
  final List<String> _months = const [
    'มกราคม','กุมภาพันธ์','มีนาคม','เมษายน','พฤษภาคม','มิถุนายน',
    'กรกฎาคม','สิงหาคม','กันยายน','ตุลาคม','พฤศจิกายน','ธันวาคม'
  ];
  final List<String> _monthsShort = [
    "ม.ค.","ก.พ.","มี.ค.","เม.ย.","พ.ค.","มิ.ย.",
    "ก.ค.","ส.ค.","ก.ย.","ต.ค.","พ.ย.","ธ.ค.",
  ];

  List<int> _daysOfMonth = [];
  List<int> _monthsOfYear = [];

  @override
  void initState() {
    super.initState();
    _day = widget.initialDay;
    _month = widget.initialMonth;
    _year = widget.initialYear;
    _updateMonths();
    _updateDays();
  }

  int daysInMonth(int month, int year) {
    if (month == 2) {
      int gregorianYear = year - 543;
      if ((gregorianYear % 4 == 0 && gregorianYear % 100 != 0) ||
          (gregorianYear % 400 == 0)) return 29;
      return 28;
    }
    if ([4, 6, 9, 11].contains(month)) return 30;
    return 31;
  }

  void _updateMonths() {
    DateTime now = DateTime.now();
    int currentYear = now.year + 543;
    int currentMonth = now.month - 1;

    if (_year == currentYear) {
      _monthsOfYear = List.generate(currentMonth + 1, (index) => index);
    } else {
      _monthsOfYear = List.generate(12, (index) => index);
    }

    if (!_monthsOfYear.contains(_month)) _month = _monthsOfYear.last;
  }

  void _updateDays() {
    int totalDays = daysInMonth(_month + 1, _year);

    DateTime now = DateTime.now();
    int currentYear = now.year + 543;
    int currentMonth = now.month - 1;
    int currentDay = now.day;

    if (_year == currentYear && _month == currentMonth) {
      totalDays = currentDay;
    }

    _daysOfMonth = List.generate(totalDays, (index) => index + 1);
    if (!_daysOfMonth.contains(_day)) _day = _daysOfMonth.last;
  }

  @override
  Widget build(BuildContext context) {
    int tempDay = _day;
    int tempMonth = _month;
    int tempYear = _year;

    _updateMonths();
    _updateDays();

    return ElevatedButton(
      onPressed: () {
        showModalBottomSheet(
          context: context,
          builder: (ctx) {
            return StatefulBuilder(
              builder: (context, setPickerState) {
                return Container(
                  height: 300,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text(
                              'ยกเลิก',
                              style: TextStyle(
                                  color: Color.fromARGB(255, 103, 232, 189),
                                  fontSize: 18),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
                                _day = tempDay;
                                _month = tempMonth;
                                _year = tempYear;
                              });
                              widget.onChanged(_day, _month, _year);
                              Navigator.pop(ctx);
                            },
                            child: const Text(
                              'ตกลง',
                              style: TextStyle(
                                  color: Color.fromARGB(255, 103, 232, 189),
                                  fontSize: 18),
                            ),
                          ),
                        ],
                      ),
                      Expanded(
                        child: Row(
                          children: [
                            // วัน
                            Expanded(
                              child: CupertinoPicker(
                                scrollController: FixedExtentScrollController(
                                    initialItem: tempDay - 1),
                                itemExtent: 32,
                                onSelectedItemChanged: (i) {
                                  tempDay = _daysOfMonth[i];
                                  setPickerState(() {});
                                },
                                children: _daysOfMonth
                                    .map((d) => Center(child: Text('$d')))
                                    .toList(),
                              ),
                            ),
                            // เดือน
                            Expanded(
                              child: CupertinoPicker(
                                scrollController: FixedExtentScrollController(
                                    initialItem: _monthsOfYear.indexOf(tempMonth)),
                                itemExtent: 32,
                                onSelectedItemChanged: (i) {
                                  tempMonth = _monthsOfYear[i];
                                  _month = tempMonth;
                                  _updateDays();
                                  if (!(_daysOfMonth.contains(tempDay))) {
                                    tempDay = _daysOfMonth.last;
                                  }
                                  setPickerState(() {});
                                },
                                children: _monthsOfYear
                                    .map((m) => Center(child: Text(_months[m])))
                                    .toList(),
                              ),
                            ),
                            // ปี
                            Expanded(
                              child: CupertinoPicker(
                                scrollController: FixedExtentScrollController(
                                    initialItem: _years.indexOf(tempYear)),
                                itemExtent: 32,
                                onSelectedItemChanged: (i) {
                                  tempYear = _years[i];
                                  _year = tempYear;
                                  _updateMonths();
                                  _updateDays();
                                  if (!_monthsOfYear.contains(tempMonth))
                                    tempMonth = _monthsOfYear.last;
                                  if (!_daysOfMonth.contains(tempDay))
                                    tempDay = _daysOfMonth.last;
                                  setPickerState(() {});
                                },
                                children: _years
                                    .map((y) => Center(child: Text('$y')))
                                    .toList(),
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            );
          },
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 76, 164, 133),
      ),
      child: Text(
        '$_day ${_monthsShort[_month]} $_year',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
        ),
      ),
    );
  }
}
