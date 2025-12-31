import 'package:flutter/material.dart';
import 'new_profile.dart';
import 'user_home.dart';
import '../models/profile_model.dart';
import '../database/db_helper.dart';
//import '../database/db_utils.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  List<ProfileModel> profiles = [];

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    final data = await DBHelper().getProfiles();
    setState(() => profiles = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Blood Pressure',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF59A78C),
        toolbarHeight: 70,
      ),
      body: Container(
        color: const Color(0xFFF6F6F6),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 30),
          child: Column(
            children: [
              const Text(
                'เลือกโปรไฟล์',
                style: TextStyle(
                  color: Color(0xFF59A78C),
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 20,
                  crossAxisSpacing: 20,
                  childAspectRatio: 1,
                ),
                itemCount: profiles.length,
                itemBuilder: (context, index) {
                  return _profileButton(context, profiles[index]);
                },
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const NewProfilePage()),
                  );
                  if (result != null) _loadProfiles();
                },
                style: ElevatedButton.styleFrom(
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(40),
                  backgroundColor:
                      const Color.fromARGB(255, 175, 201, 189),
                ),
                child:
                    const Icon(Icons.add, size: 20, color: Colors.white),
              ),

              const SizedBox(height: 10),

              const Text(
                'สร้างโปรไฟล์ใหม่',
                style: TextStyle(
                  color: Color.fromARGB(255, 67, 92, 81),
                  fontSize: 18,
                ),
              ),

              const SizedBox(height: 30),

              // ElevatedButton(
              //   onPressed: () async {
              //     final confirm = await showDialog<bool>(
              //       context: context,
              //       builder: (_) => AlertDialog(
              //         title: const Text('ยืนยันการลบทั้งหมด'),
              //         content: const Text(
              //             'คุณแน่ใจหรือไม่ว่าต้องการล้าง Database ทั้งหมด?'),
              //         actions: [
              //           TextButton(
              //             onPressed: () =>
              //                 Navigator.pop(context, false),
              //             child: const Text('ยกเลิก'),
              //           ),
              //           TextButton(
              //             onPressed: () =>
              //                 Navigator.pop(context, true),
              //             child: const Text('ลบ'),
              //           ),
              //         ],
              //       ),
              //     );

              //     if (confirm == true) {
              //       await deleteDB();
              //       _loadProfiles();
              //     }
              //   },
              //   style: ElevatedButton.styleFrom(
              //     backgroundColor: Colors.red,
              //     padding: const EdgeInsets.symmetric(
              //         horizontal: 20, vertical: 15),
              //   ),
              //   child: const Text(
              //     'ล้าง Database',
              //     style: TextStyle(
              //         fontSize: 18, fontWeight: FontWeight.bold),
              //   ),
              // ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ✅ แก้ตรงนี้เท่านั้น (สำคัญ)
  Widget _profileButton(BuildContext context, ProfileModel profile) {
    return Stack(
      alignment: Alignment.topRight,
      children: [
        SizedBox.expand(
          child: Center(
            child: FittedBox( // ✅ ป้องกัน overflow
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min, // ✅ สำคัญมาก
                children: [
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              UserHomePage(profile: profile),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      shape: const CircleBorder(),
                      padding: const EdgeInsets.all(28),
                      backgroundColor:
                          const Color.fromARGB(255, 66, 167, 123),
                    ),
                    child: const Icon(Icons.person,
                        size: 50, color: Colors.white),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    profile.name,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF59A78C),
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        Positioned(
          right: 10,
          top: 0,
          child: IconButton(
            icon: const Icon(
              Icons.edit,
              color: Color.fromARGB(255, 11, 116, 202),
              size: 30,
            ),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      NewProfilePage(existingProfile: profile),
                ),
              );

              if (result != null) {
                if (result == 'delete') {
                  await DBHelper()
                      .deleteProfile(profile.profileId);
                } else if (result is ProfileModel) {
                  await DBHelper().updateProfile(result);
                }
                _loadProfiles();
              }
            },
          ),
        ),
      ],
    );
  }
}
