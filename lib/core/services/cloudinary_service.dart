import 'dart:io';
import 'package:dio/dio.dart';
import '../config/app_config.dart';

class CloudinaryService {
  final Dio _dio = Dio();
  final AppConfig _config;

  CloudinaryService(this._config);

  Future<String?> uploadImage(File file) async {
    final FormData form = FormData.fromMap(<String, dynamic>{
      'upload_preset': _config.cloudinaryImagePreset,
      'file': await MultipartFile.fromFile(file.path, filename: 'profile.jpg'),
    });
    try {
      final Response<dynamic> resp = await _dio.post(
        'https://api.cloudinary.com/v1_1/${_config.cloudinaryCloudName}/image/upload',
        data: form,
      );
      return _extractUrl(resp.data);
    } catch (e) {
      return null;
    }
  }

  Future<String?> uploadVideo(File file) async {
    final FormData form = FormData.fromMap(<String, dynamic>{
      'upload_preset': _config.cloudinaryVideoPreset,
      'file': await MultipartFile.fromFile(file.path, filename: 'video.mp4'),
    });
    try {
      final Response<dynamic> resp = await _dio.post(
        'https://api.cloudinary.com/v1_1/${_config.cloudinaryCloudName}/video/upload',
        data: form,
      );
      return _extractUrl(resp.data);
    } catch (e) {
      return null;
    }
  }

  String? _extractUrl(dynamic data) {
    if (data is Map && data['secure_url'] != null) {
      return data['secure_url'] as String;
    }
    return null;
  }
}
