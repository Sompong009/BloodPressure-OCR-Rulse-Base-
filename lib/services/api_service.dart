import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

Future<Map<String, dynamic>> sendImageToApi(File imageFile) async {
  final uri = Uri.parse('http://192.168.1.137:8000/predict');
  // ⚠️ เปลี่ยน IP ให้ตรงกับเครื่องที่รัน FastAPI

  final request = http.MultipartRequest('POST', uri);

  request.files.add(
    await http.MultipartFile.fromPath(
      'file', // ต้องชื่อ file (ตรงกับ FastAPI)
      imageFile.path,
    ),
  );

  final response = await request.send();
  final respStr = await response.stream.bytesToString();

  if (response.statusCode != 200) {
    throw Exception('API Error');
  }

  return jsonDecode(respStr);
}
