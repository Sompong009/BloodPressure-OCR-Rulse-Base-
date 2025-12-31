import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

typedef TimeChangedCallback = void Function(int hour, int minute);

class TimePicker extends StatefulWidget {
  final int initialHour;
  final int initialMinute;
  final int selectedDay;
  final int selectedMonth;
  final int selectedYear;
  final TimeChangedCallback onChanged;

  const TimePicker({
    Key? key,
    required this.initialHour,
    required this.initialMinute,
    required this.selectedDay,
    required this.selectedMonth,
    required this.selectedYear,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<TimePicker> createState() => _TimePickerState();
}

class _TimePickerState extends State<TimePicker> {
  late int selectedHour;
  late int selectedMinute;

  List<int> hours = [];
  List<int> minutes = [];

  FixedExtentScrollController? hourController;
  FixedExtentScrollController? minuteController;

  @override
  void initState() {
    super.initState();
    selectedHour = widget.initialHour;
    selectedMinute = widget.initialMinute;
    updateHoursMinutes();
  }

  void updateHoursMinutes() {
    final now = DateTime.now();
    final isToday = widget.selectedDay == now.day &&
        widget.selectedMonth + 1 == now.month &&
        widget.selectedYear - 543 == now.year;

    // ชั่วโมง
    hours = isToday ? List.generate(now.hour + 1, (i) => i) : List.generate(24, (i) => i);

    // รีเซ็ต selectedHour ถ้าเกิน
    if (!hours.contains(selectedHour)) selectedHour = hours.last;

    // นาที
    if (isToday && selectedHour == now.hour) {
      minutes = List.generate(now.minute + 1, (i) => i);
    } else {
      minutes = List.generate(60, (i) => i);
    }

    // รีเซ็ต selectedMinute ถ้าเกิน
    if (!minutes.contains(selectedMinute)) selectedMinute = minutes.last;

    // สร้าง controller ใหม่
    hourController = FixedExtentScrollController(initialItem: hours.indexOf(selectedHour));
    minuteController = FixedExtentScrollController(initialItem: minutes.indexOf(selectedMinute));
  }

  void _showPicker(BuildContext context) {
    updateHoursMinutes();

    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStatePicker) {
            return Container(
              height: 250,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text("ยกเลิก", style: TextStyle(color: Colors.blue))),
                      TextButton(
                          onPressed: () {
                            widget.onChanged(selectedHour, selectedMinute);
                            Navigator.pop(ctx);
                          },
                          child: const Text("ตกลง", style: TextStyle(color: Colors.blue))),
                    ],
                  ),
                  Expanded(
                    child: Row(
                      children: [
                        // ชั่วโมง
                        Expanded(
                          child: CupertinoPicker(
                            scrollController: hourController,
                            itemExtent: 32,
                            onSelectedItemChanged: (i) {
                              setStatePicker(() {
                                selectedHour = hours[i];
                                updateHoursMinutes();
                              });
                            },
                            children: hours
                                .map((h) => Center(child: Text(h.toString().padLeft(2, '0'))))
                                .toList(),
                          ),
                        ),
                        const Text(
                          ":",
                          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                        // นาที
                        Expanded(
                          child: CupertinoPicker(
                            scrollController: minuteController,
                            itemExtent: 32,
                            onSelectedItemChanged: (i) {
                              setStatePicker(() {
                                selectedMinute = minutes[i];
                              });
                            },
                            children: minutes
                                .map((m) => Center(child: Text(m.toString().padLeft(2, '0'))))
                                .toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: () => _showPicker(context),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 76, 164, 133),
      ),
      child: Text(
        "${selectedHour.toString().padLeft(2, '0')}:${selectedMinute.toString().padLeft(2, '0')}",
        style: const TextStyle(color: Colors.white, fontSize: 15),
      ),
    );
  }
}
