// path: lib/utils/bp_threshold.dart

class BpThreshold {
  /// เกณฑ์ความดันตาม status และช่วงอายุ
  /// อายุเป็นปี
  static const List<Map<String, dynamic>> thresholds = [
    {
      'status': 'ต่ำ',
      'ageRanges': [
        {'minAge': 1, 'maxAge': 5, 'sysMin': 0, 'sysMax': 79, 'diaMin': 0, 'diaMax': 49},
        {'minAge': 6, 'maxAge': 13, 'sysMin': 0, 'sysMax': 89, 'diaMin': 0, 'diaMax': 59},
        {'minAge': 14, 'maxAge': 17, 'sysMin': 0, 'sysMax': 89, 'diaMin': 0, 'diaMax': 59},
        {'minAge': 18, 'maxAge': 59, 'sysMin': 0, 'sysMax': 89, 'diaMin': 0, 'diaMax': 59},
        {'minAge': 60, 'maxAge': 180, 'sysMin': 0, 'sysMax': 89, 'diaMin': 0, 'diaMax': 59},
      ],
    },
    {
      'status': 'ปกติ',
      'ageRanges': [
        {'minAge': 1, 'maxAge': 5, 'sysMin': 80, 'sysMax': 90, 'diaMin': 50, 'diaMax': 80},
        {'minAge': 6, 'maxAge': 13, 'sysMin': 90, 'sysMax': 115, 'diaMin': 60, 'diaMax': 80},
        {'minAge': 14, 'maxAge': 17, 'sysMin': 90, 'sysMax': 120, 'diaMin': 60, 'diaMax': 80},
        {'minAge': 18, 'maxAge': 59, 'sysMin': 90, 'sysMax': 130, 'diaMin': 60, 'diaMax': 85},
        {'minAge': 60, 'maxAge': 180, 'sysMin': 90, 'sysMax': 140, 'diaMin': 60, 'diaMax': 90},
      ],
    },
    {
      'status': 'เริ่มสูง',
      'ageRanges': [
        {'minAge': 1, 'maxAge': 5, 'sysMin': 91, 'sysMax': 110, 'diaMin': 80, 'diaMax': 80},
        {'minAge': 6, 'maxAge': 13, 'sysMin': 116, 'sysMax': 120, 'diaMin': 80, 'diaMax': 80},
        {'minAge': 14, 'maxAge': 17, 'sysMin': 121, 'sysMax': 130, 'diaMin': 80, 'diaMax': 80},
        {'minAge': 18, 'maxAge': 59, 'sysMin': 131, 'sysMax': 140, 'diaMin': 85, 'diaMax': 90},
        {'minAge': 60, 'maxAge': 180, 'sysMin': 141, 'sysMax': 160, 'diaMin': 90, 'diaMax': 95},
      ],
    },
    {
      'status': 'สูง',
      'ageRanges': [
        {'minAge': 1, 'maxAge': 5, 'sysMin': 111, 'sysMax': 250, 'diaMin': 81, 'diaMax': 250},
        {'minAge': 6, 'maxAge': 13, 'sysMin': 121, 'sysMax': 250, 'diaMin': 81, 'diaMax': 250},
        {'minAge': 14, 'maxAge': 17, 'sysMin': 131, 'sysMax': 250, 'diaMin': 81, 'diaMax': 250},
        {'minAge': 18, 'maxAge': 59, 'sysMin': 141, 'sysMax': 250, 'diaMin': 91, 'diaMax': 250},
        {'minAge': 60, 'maxAge': 180, 'sysMin': 161, 'sysMax': 250, 'diaMin': 96, 'diaMax': 250},
      ],
    },
  ];

  /// ตรวจว่า sys/dia ตามอายุอยู่ในสถานะอะไร
  /// ฟังก์ชันตรวจความดัน
  static String getBpStatus(int age, int sys, int dia) {
    //SYS + DIA
    for (var statusMap in thresholds) {
      final List ageRanges = statusMap['ageRanges'];
      for (var range in ageRanges) {
        if (age >= range['minAge'] && age <= range['maxAge']) {
          if ((sys >= range['sysMin'] && sys <= range['sysMax']) &&
              (dia >= range['diaMin'] && dia <= range['diaMax'])) {
            return statusMap['status']; // ตรงกับทั้งสองค่า
          }
        }
      }
    }

    //เช็ค SYS ตัวเดียว
  for (var statusMap in thresholds) {
      final List ageRanges = statusMap['ageRanges'];
      for (var range in ageRanges) {
        if (age >= range['minAge'] && age <= range['maxAge']) {
          if (sys >= range['sysMin'] && sys <= range['sysMax']) {
            return statusMap['status']; // ใช้ SYS เป็นหลัก
          }
        }
      }
    }
            // DIA
  for (var statusMap in thresholds) {
      if (statusMap['status'] == 'ต่ำ') {
        for (var range in statusMap['ageRanges']) {
          if (age >= range['minAge'] && age <= range['maxAge']) {
            // ต่ำ = dia อยู่ระหว่าง diaMin ถึง diaMax ที่กำหนด
            if (dia >= range['diaMin'] && dia <= range['diaMax']) {
              return statusMap['status']; // ✔️ คืน "ต่ำ"
            }
          }
        }
      }
    }
    return 'ไม่ทราบ'; // ถ้าไม่ตรงเกณฑ์ใดๆ
    
  }

  static String getSyslen(int age, int sys) {
    for (var statusMap in thresholds) {
      final List ageRanges = statusMap['ageRanges'];
      for (var range in ageRanges) {
        if (age >= range['minAge'] && age <= range['maxAge']) {
          if (sys >= range['sysMin'] && sys <= range['sysMax']) {
            return statusMap['status'];
          }
        }
      }
    }
    return 'ไม่ทราบ';
  }

  static String getDialen(int age, int dia) {
    for (var statusMap in thresholds) {
      final List ageRanges = statusMap['ageRanges'];
      for (var range in ageRanges) {
        if (age >= range['minAge'] && age <= range['maxAge']) {
          if (dia >= range['diaMin'] && dia <= range['diaMax']) {
            return statusMap['status'];
          }
        }
      }
    }
    return 'ไม่ทราบ';
  }

}
