import 'dart:io';
import 'package:dio/dio.dart';
import '../models/file_model.dart';

class ApiService {
  final Dio _dio = Dio();

  // CHANGE THIS to your laptop's IP if using physical device
  // Android Emulator uses 10.0.2.2 to access host localhost
  final String baseUrl = 'Your Laptop IP Address:3000';

  // GET: Fetch all files
  Future<List<FileModel>> getFiles() async {
    try {
      final response = await _dio.get('$baseUrl/files');
      final List<dynamic> data = response.data['files']; // Access 'files' key
      return data.map((json) => FileModel.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error fetching files: $e');
    }
  }

  // POST: Upload a single file
  Future<void> uploadFile(File file) async {
    String fileName = file.path.split('/').last;

    // Create FormData for file upload
    FormData formData = FormData.fromMap({
      "file": await MultipartFile.fromFile(file.path, filename: fileName),
    });

    try {
      await _dio.post('$baseUrl/upload', data: formData);
    } catch (e) {
      throw Exception('Error uploading file: $e');
    }
  }

  // DELETE: Remove a file
  Future<void> deleteFile(String filename) async {
    try {
      await _dio.delete('$baseUrl/files/$filename');
    } catch (e) {
      throw Exception('Error deleting file: $e');
    }
  }

  // Helper to get full image URL for display
  String getFileUrl(String filename) {
    return '$baseUrl/uploads/$filename';
  }
}
