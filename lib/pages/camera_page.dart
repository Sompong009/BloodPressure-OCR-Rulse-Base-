// // // path: lib/pages/camera_page.dart
// // import 'dart:io';
// // import 'package:flutter/material.dart';
// // import 'package:camera/camera.dart';
// // import '../models/profile_model.dart';
// // import '../services/api_service.dart';
// // import 'result_page.dart';



// // class CameraPage extends StatefulWidget {
// //   final ProfileModel profile;
// //   const CameraPage({super.key, required this.profile});

// //   @override
// //   State<CameraPage> createState() => _CameraPageState();
// // }

// // class _CameraPageState extends State<CameraPage> {
// //   CameraController? _controller;
// //   XFile? _imageFile;
// //   bool _isCameraReady = false;

// //   @override
// //   void initState() {
// //     super.initState();
// //     _initCamera();
// //   }

// //   Future<void> _initCamera() async {
// //     try {
// //       // ดึง list ของกล้องทั้งหมด
// //       final cameras = await availableCameras();
// //       final camera = cameras.firstWhere(
// //           (cam) => cam.lensDirection == CameraLensDirection.back,
// //           orElse: () => cameras.first);

// //       _controller = CameraController(
// //         camera,
// //         ResolutionPreset.high,
// //         enableAudio: false,
// //       );

// //       await _controller!.initialize();
// //       if (!mounted) return;

// //       setState(() {
// //         _isCameraReady = true;
// //       });
// //     } catch (e) {
// //       debugPrint('Error initializing camera: $e');
// //     }
// //   }

// //   Future<void> _takePicture() async {
// //     if (!_isCameraReady || _controller == null) return;

// //     try {
// //       final file = await _controller!.takePicture();

// //       setState(() {
// //         _imageFile = file;
// //       });

// //       // 🔹 ส่งรูปไป API
// //       final result = await sendImageToApi(File(file.path));

// //       // 🔹 ไปหน้า result_page
// //       if (!mounted) return;
// //       Navigator.push(
// //         context,
// //         // MaterialPageRoute(
// //         //   builder: (_) => ResultPage(
// //         //     sys: result['SYS'],
// //         //     dia: result['DIA'],
// //         //     pulse: result['PULSE'],
// //         //   ),
// //         // ),
// //             // MaterialPageRoute(
// //             //   builder: (_) => ResultPage(
// //             //     sysImage: result['SYS'],
// //             //     diaImage: result['DIA'],
// //             //     pulseImage: result['PULSE'],
// //             //   ),
// //             // )

// //             MaterialPageRoute(
// //               builder: (_) => ResultPage(
// //                 result: result, // ส่ง Map ทั้งหมดจาก API
// //               ),
// //             ),
// //           );    
// //     } catch (e) {
// //       debugPrint('Error: $e');
// //     }
// //   }


// //   @override
// //   void dispose() {
// //     _controller?.dispose();
// //     super.dispose();
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: Colors.black,
// //       appBar: AppBar(
// //         automaticallyImplyLeading: false,
// //         title: const Text(
// //           'Blood Pressure',
// //           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
// //         ),
// //         backgroundColor: const Color(0xFF59A78C),
// //         toolbarHeight: 70,
// //       ),
// //       body: Stack(
        
// //         children: [
// //           // แสดงกล้องถ่ายภาพ
// //           if (_isCameraReady && _controller != null)
// //             CameraPreview(_controller!)
// //           else
// //             const Center(
// //               child: CircularProgressIndicator(color: Colors.white),
// //             ),

// //           // ถ้ามีภาพแล้วแสดง preview
// //           if (_imageFile != null)
// //             Center(
// //               child: Image.file(
// //                 File(_imageFile!.path),
// //                 width: double.infinity,
// //                 height: double.infinity,
// //                 fit: BoxFit.cover,
// //               ),
// //             ),

// //           // overlay กรอบสี่เหลี่ยมตรงกลาง
// // // overlay กรอบสี่เหลี่ยมตรงกลาง พร้อม hint
// //             Align(
// //               alignment: const Alignment(0, -0.7),
// //               child: Column(
// //                 mainAxisSize: MainAxisSize.min,
// //                 children: [
// //                   // hint text ด้านบน
// //                   Container(
// //                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
// //                     margin: const EdgeInsets.only(bottom: 8), // เว้นระยะกับกรอบ
// //                     decoration: BoxDecoration(
// //                       color: const Color.fromARGB(136, 47, 47, 47), // สีเข้มโปร่งๆ
// //                       borderRadius: BorderRadius.circular(8),
// //                     ),
// //                     child: const Text(
                      
// //                       'ถ่ายภาพจอแสดงผลของเครื่องวัดความดัน\nและตรวจสอบว่าสามารถมองเห็นตัวเลขทุกตัวได้ชัดเจน',
                      
// //                       style: TextStyle(
// //                         color: Color.fromARGB(255, 255, 255, 255),
// //                         fontWeight: FontWeight.bold,
// //                         fontSize: 9,
// //                       ),
// //                       //softWrap: true,      
// //                       textAlign: TextAlign.center, // จัดกลาง
// //                     ),
// //                   ),
// //                   const SizedBox(height: 30),
// //                   // กรอบสี่เหลี่ยม
// //                   Container(
// //                     width: 260,
// //                     height: 350,
// //                     decoration: BoxDecoration(
// //                       border: Border.all(color: Colors.white, width: 3),
// //                       borderRadius: BorderRadius.circular(12),
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),

// //           // ปุ่มยกเลิก
// //           Positioned(
// //             bottom: 45,   // ระยะห่างจากด้านบน
// //             right: 16, // ระยะห่างจากด้านขวา
// //             child: GestureDetector(
// //               onTap: () => Navigator.pop(context), // ย้อนกลับไปหน้าเดิม
// //               child: Container(
// //                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
// //                 decoration: BoxDecoration(
// //                   color: Colors.redAccent,
// //                   borderRadius: BorderRadius.circular(8),
// //                 ),
// //                 child: const Text(
// //                   'ยกเลิก',
// //                   style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
// //                 ),
// //               ),
// //             ),
// //           ),

// //           // ปุ่มถ่ายภาพ
// //           Positioned(
// //             bottom: 60,
// //             left: 0,
// //             right: 0,
// //             child: Center(
// //               child: GestureDetector(
// //                 onTap: _takePicture,
// //                 child: Container(
// //                   width: 80,
// //                   height: 80,
// //                   decoration: BoxDecoration(
// //                     color: Colors.white.withOpacity(0.8),
// //                     shape: BoxShape.circle,
// //                   ),
// //                   child: const Icon(Icons.camera_alt, size: 40),
// //                 ),
// //               ),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// // }


// //new 1
// // path: lib/pages/camera_page.dart
// import 'dart:io';
// import 'package:flutter/material.dart';
// import 'package:camera/camera.dart';
// import '../models/profile_model.dart';
// import '../services/api_service.dart';
// import 'result_page.dart';

// class CameraPage extends StatefulWidget {
//   final ProfileModel profile;
//   const CameraPage({super.key, required this.profile});

//   @override
//   State<CameraPage> createState() => _CameraPageState();
// }

// class _CameraPageState extends State<CameraPage> {
//   CameraController? _controller;
//   XFile? _imageFile;
//   bool _isCameraReady = false;
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     _initCamera();
//   }

//   Future<void> _initCamera() async {
//     try {
//       final cameras = await availableCameras();
//       final camera = cameras.firstWhere(
//         (cam) => cam.lensDirection == CameraLensDirection.back,
//         orElse: () => cameras.first,
//       );

//       _controller = CameraController(
//         camera,
//         ResolutionPreset.high,
//         enableAudio: false,
//       );

//       await _controller!.initialize();
//       if (!mounted) return;

//       setState(() {
//         _isCameraReady = true;
//       });
//     } catch (e) {
//       debugPrint('Error initializing camera: $e');
//       _showErrorDialog('Cannot initialize camera: $e');
//     }
//   }

//   Future<void> _takePicture() async {
//     if (!_isCameraReady || _controller == null) return;

//     setState(() => _isLoading = true);

//     try {
//       final file = await _controller!.takePicture();

//       setState(() {
//         _imageFile = file;
//       });

//       // ส่งรูปไป API
//       final result = await sendImageToApi(File(file.path));

//       if (!mounted) return;
//       Navigator.push(
//         context,
//         MaterialPageRoute(
//           builder: (_) => ResultPage(result: result),
//         ),
//       );
//     } catch (e) {
//       debugPrint('Error: $e');
//       _showErrorDialog('เกิดข้อผิดพลาด: $e');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   void _showErrorDialog(String message) {
//     showDialog(
//       context: context,
//       builder: (_) => AlertDialog(
//         title: const Text("Error"),
//         content: Text(message),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text("OK"),
//           )
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _controller?.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenW = MediaQuery.of(context).size.width;
//     final screenH = MediaQuery.of(context).size.height;

//     return Scaffold(
//       backgroundColor: Colors.black,
//       appBar: AppBar(
//         automaticallyImplyLeading: false,
//         title: const Text(
//           'Blood Pressure',
//           style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: const Color(0xFF59A78C),
//         toolbarHeight: 70,
//       ),
//       body: Stack(
//         children: [
//           // แสดงกล้อง
//           if (_isCameraReady && _controller != null)
//             CameraPreview(_controller!)
//           else
//             const Center(child: CircularProgressIndicator(color: Colors.white)),

//           // แสดง preview ภาพถ่าย
//           if (_imageFile != null)
//             Center(
//               child: Image.file(
//                 File(_imageFile!.path),
//                 width: double.infinity,
//                 height: double.infinity,
//                 fit: BoxFit.cover,
//               ),
//             ),

//           // overlay กรอบสี่เหลี่ยม Responsive + hint
//           Align(
//             alignment: const Alignment(0, -0.7),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                   margin: const EdgeInsets.only(bottom: 8),
//                   decoration: BoxDecoration(
//                     color: const Color.fromARGB(136, 47, 47, 47),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: const Text(
//                     'ถ่ายภาพจอแสดงผลของเครื่องวัดความดัน\nและตรวจสอบว่าสามารถมองเห็นตัวเลขทุกตัวได้ชัดเจน',
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 12,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//                 SizedBox(height: screenH * 0.03),
//                 Container(
//                   width: screenW * 0.7,
//                   height: screenH * 0.5,
//                   decoration: BoxDecoration(
//                     border: Border.all(color: Colors.white, width: 3),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//               ],
//             ),
//           ),

//           // ปุ่มยกเลิก
//           Positioned(
//             bottom: 45,
//             right: 16,
//             child: GestureDetector(
//               onTap: () => Navigator.pop(context),
//               child: Container(
//                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                 decoration: BoxDecoration(
//                   color: Colors.redAccent,
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: const Text(
//                   'ยกเลิก',
//                   style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
//                 ),
//               ),
//             ),
//           ),

//           // ปุ่มถ่ายภาพ
//           Positioned(
//             bottom: 60,
//             left: 0,
//             right: 0,
//             child: Center(
//               child: GestureDetector(
//                 onTap: _takePicture,
//                 child: Container(
//                   width: 80,
//                   height: 80,
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.8),
//                     shape: BoxShape.circle,
//                   ),
//                   child: const Icon(Icons.camera_alt, size: 40),
//                 ),
//               ),
//             ),
//           ),

//           // Loading overlay
//           if (_isLoading)
//             Container(
//               color: Colors.black.withOpacity(0.5),
//               child: const Center(
//                 child: CircularProgressIndicator(color: Colors.white, strokeWidth: 4),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }


//new2 กับ result_page.dart ใหม่
// lib/pages/camera_page.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'dart:async';
import '../models/profile_model.dart';
import '../services/api_service.dart';
import 'result_page.dart';

class CameraPage extends StatefulWidget {
  final ProfileModel profile;

  const CameraPage({super.key, required this.profile});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  CameraController? _controller;
  XFile? _imageFile;

  bool _isCameraReady = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();

      final camera = cameras.firstWhere(
        (cam) => cam.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      _controller = CameraController(
        camera,
        ResolutionPreset.high,
        enableAudio: false,
      );

      await _controller!.initialize();

      if (!mounted) return;

      setState(() {
        _isCameraReady = true;
      });
    } catch (e) {
      debugPrint('Error initializing camera: $e');
      _showErrorDialogNormal('Cannot initialize camera: $e');
    }
  }

  Future<void> _takePicture() async {
    if (!_isCameraReady || _controller == null) return;

    setState(() => _isLoading = true);

    try {
      final file = await _controller!.takePicture();

      setState(() {
        _imageFile = file;
      });

      // ---- เรียก API ----
      final result = await sendImageToApi(
        File(file.path),
      ).timeout(
        const Duration(seconds: 5),
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultPage(
            profile: widget.profile,
            result: result,
          ),
        ),
      );
    }

    // ---------- ดักกรณีเน็ต / เซิร์ฟเวอร์ ----------
    on SocketException catch (_) {
      _showNetworkDialog();
    } on TimeoutException catch (_) {
      _showNetworkDialog();
    } catch (e) {
      // ถ้าเป็น error เชื่อมต่อประเภทอื่น
      if (e.toString().contains('Connection') ||
          e.toString().contains('connect') ||
          e.toString().contains('Network')) {
        _showNetworkDialog();
      } else {
        debugPrint('Error: $e');
        _showErrorDialogNormal('เกิดข้อผิดพลาด: $e');
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ---------- ป๊อปอัปเน็ต/เซิร์ฟเวอร์ ----------
  void _showNetworkDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text(
          "การเชื่อมต่อล้มเหลว",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "ไม่สามารถเชื่อมต่อ Server ได้\nหรือสัญญาณอินเตอร์เน็ตขาดหาย\nกรุณาลองอีกครั้งภายหลัง",
        ),
        actions: [
          TextButton(
            onPressed: () {
              // ปิด dialog
              Navigator.pop(context);
              // กลับหน้า user_home
              Navigator.pop(context);
            },
            child: const Text(
              "ตกลง",
              style: TextStyle(
                color: Colors.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
          )
        ],
      ),
    );
  }

  // ---------- ป๊อปอัปทั่วไป ----------
  void _showErrorDialogNormal(String message) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final screenH = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        automaticallyImplyLeading: false,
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
      body: Stack(
        children: [
          // กล้อง
          if (_isCameraReady && _controller != null)
            CameraPreview(_controller!)
          else
            const Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),

          // กรอบ + hint
          Align(
            alignment: const Alignment(0, -0.7),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    color: const Color.fromARGB(136, 47, 47, 47),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'ถ่ายภาพจอแสดงผลของเครื่องวัดความดัน\nและตรวจสอบว่าสามารถมองเห็นตัวเลขทุกตัวได้ชัดเจน',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                SizedBox(height: screenH * 0.03),
                Container(
                  width: screenW * 0.7,
                  height: screenH * 0.5,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ],
            ),
          ),

          // ปุ่มยกเลิก
          Positioned(
            bottom: 45,
            right: 16,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'ยกเลิก',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
          
          // ปุ่มถ่าย
          Positioned(
            bottom: 40,
            left: 0,
            right: 0,
            child: Center(
              child: GestureDetector(
                onTap: _takePicture,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt, size: 40),
                ),
              ),
            ),
          ),

          // Loading
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 4,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
