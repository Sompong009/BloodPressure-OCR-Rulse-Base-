// path: lib/models/measurement_model.dart

class MeasurementModel {
  final int? measurementId; // ใช้เป็น primary key auto-increment
  final int? profileId; 
  final int sys;
  final int dia;
  final int pulse;
  final DateTime recordDate;
  final String status;
  final bool edited; 

  MeasurementModel({
    this.measurementId,
    required this.profileId,
    required this.sys,
    required this.dia,
    required this.pulse,
    required this.recordDate,
    required this.status,
    this.edited = false, 
  });

  Map<String, dynamic> toMap() {
    return {
      'profileId': profileId,
      'sys': sys,
      'dia': dia,
      'pulse': pulse,
      'dateTime': recordDate.toIso8601String(),
      'status': status,
      'edited': edited ? 1 : 0,
    };
  }

  factory MeasurementModel.fromMap(Map<String, dynamic> map) {
    return MeasurementModel(
      measurementId: map['measurementId'],
      profileId: map['profileId'],
      sys: map['sys'],
      dia: map['dia'],
      pulse: map['pulse'],
      recordDate: DateTime.parse(map['dateTime']),
      status: map['status'],
      edited: (map['edited'] != null && map['edited'] == 1),
    );
  }
}
