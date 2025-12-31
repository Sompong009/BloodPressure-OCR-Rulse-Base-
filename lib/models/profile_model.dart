// path: lib/models/profile_model.dart

class ProfileModel {
  int? profileId; // SQLite จะสร้างให้
  String name;
  DateTime birth_date;
  String gender;

  ProfileModel({
    this.profileId,
    required this.name,
    required this.birth_date,
    required this.gender,
  });

  // ================================
  // ฟังก์ชันคำนวณอายุแบบอัตโนมัติ
  // ================================
  int get age {
    final today = DateTime.now();
    int calculatedAge = today.year - birth_date.year;
    if (today.month < birth_date.month ||
        (today.month == birth_date.month && today.day < birth_date.day)) {
      calculatedAge--;
    }
    return calculatedAge;
  }

  // map เพื่อ save to db
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'name': name,
      'birth_date': birth_date.toIso8601String(),
      'gender': gender,
    };
    if (profileId != null) map['profileId'] = profileId;
    return map;
  }

  // map กลับเป็น profile model
  factory ProfileModel.fromMap(Map<String, dynamic> map) {
    return ProfileModel(
      profileId: map['profileId'],
      name: map['name'],
      birth_date: DateTime.parse(map['birth_date']),
      gender: map['gender'],
    );
  }
}
