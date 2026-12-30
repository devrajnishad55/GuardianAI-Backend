import 'dart:io';

import 'package:dio/dio.dart';

import '../api/api_client.dart';
import '../api/endpoints.dart';
import 'storage_service.dart';

class FaceService {
  // =========================================================
  // UPLOAD FACE
  // =========================================================

  Future<int> uploadFace(File file) async {
    final token = await StorageService.getToken();
    final userId = await StorageService.getUserId();

    if (token == null || token.isEmpty) {
      throw Exception(
        "Authentication token not found",
      );
    }

    if (userId == null) {
      throw Exception(
        "Logged-in user ID not found",
      );
    }

    print(
      "========== FACE UPLOAD ==========",
    );
    print(
      "USER ID : $userId",
    );
    print(
      "FILE    : ${file.path}",
    );

    final FormData formData =
        FormData.fromMap({
      "image": await MultipartFile.fromFile(
        file.path,
        filename: "face.jpg",
      ),
    });

    try {
      final response = await ApiClient.dio.post(
        "${EndPoints.uploadFace}/$userId",
        data: formData,
        options: Options(
          headers: {
            "Authorization":
                "Bearer $token",
            "Content-Type":
                "multipart/form-data",
          },
        ),
      );

      print(
        "FACE UPLOAD RESPONSE : ${response.data}",
      );

      final count =
          response.data["image_count"];

      if (count == null) {
        throw Exception(
          "image_count not received from server",
        );
      }

      return int.parse(
        count.toString(),
      );
    } on DioException catch (e) {
      print(
        "========== FACE UPLOAD ERROR ==========",
      );
      print(
        "STATUS : ${e.response?.statusCode}",
      );
      print(
        "DATA   : ${e.response?.data}",
      );
      print(
        "ERROR  : ${e.message}",
      );
      print(
        "======================================",
      );

      throw Exception(
        e.response?.data?["detail"] ??
            "Face upload failed",
      );
    }
  }

  // =========================================================
  // TRAIN FACE
  // =========================================================

  Future<dynamic> trainModel() async {
    final token =
        await StorageService.getToken();

    final userId =
        await StorageService.getUserId();

    if (token == null || token.isEmpty) {
      throw Exception(
        "Authentication token not found",
      );
    }

    if (userId == null) {
      throw Exception(
        "Logged-in user ID not found",
      );
    }

    print(
      "========================================",
    );
    print(
      "FACE TRAINING REQUEST",
    );
    print(
      "USER ID : $userId",
    );
    print(
      "========================================",
    );

    try {
      final response =
          await ApiClient.dio.post(
        "${EndPoints.trainFace}/$userId",
        options: Options(
          headers: {
            "Authorization":
                "Bearer $token",
          },
        ),
      );

      print(
        "========================================",
      );
      print(
        "FACE TRAINING RESPONSE",
      );
      print(
        "STATUS : ${response.statusCode}",
      );
      print(
        "DATA   : ${response.data}",
      );
      print(
        "========================================",
      );

      return response.data;
    } on DioException catch (e) {
      print(
        "========================================",
      );
      print(
        "FACE TRAINING ERROR",
      );
      print(
        "STATUS : ${e.response?.statusCode}",
      );
      print(
        "DATA   : ${e.response?.data}",
      );
      print(
        "MESSAGE: ${e.message}",
      );
      print(
        "========================================",
      );

      throw Exception(
        e.response?.data?["detail"] ??
            "Face training failed",
      );
    } catch (e) {
      print(
        "FACE TRAINING UNKNOWN ERROR: $e",
      );

      throw Exception(
        "Face training failed: $e",
      );
    }
  }


    // =========================================================
  // RECOGNIZE FACE
  // =========================================================

  Future<Map<String, dynamic>> recognizeFace(
    File file,
  ) async {
    final token =
        await StorageService.getToken();

    final userId =
        await StorageService.getUserId();

    if (token == null || token.isEmpty) {
      throw Exception(
        "Authentication token not found",
      );
    }

    if (userId == null) {
      throw Exception(
        "Logged-in user ID not found",
      );
    }

    print(
      "========================================",
    );
    print(
      "FACE RECOGNITION REQUEST",
    );
    print(
      "USER ID : $userId",
    );
    print(
      "FILE    : ${file.path}",
    );
    print(
      "========================================",
    );

    final FormData formData =
        FormData.fromMap({
      "image": await MultipartFile.fromFile(
        file.path,
        filename: "recognition.jpg",
      ),
    });

    try {
      final response =
          await ApiClient.dio.post(
        "${EndPoints.recognize}/$userId",
        data: formData,
        options: Options(
          headers: {
            "Authorization":
                "Bearer $token",
            "Content-Type":
                "multipart/form-data",
          },
        ),
      );

      print(
        "========================================",
      );
      print(
        "FACE RECOGNITION RESPONSE",
      );
      print(
        "STATUS : ${response.statusCode}",
      );
      print(
        "DATA   : ${response.data}",
      );
      print(
        "========================================",
      );

      return Map<String, dynamic>.from(
        response.data,
      );
    } on DioException catch (e) {
      print(
        "========================================",
      );
      print(
        "FACE RECOGNITION ERROR",
      );
      print(
        "STATUS : ${e.response?.statusCode}",
      );
      print(
        "DATA   : ${e.response?.data}",
      );
      print(
        "MESSAGE: ${e.message}",
      );
      print(
        "========================================",
      );

      throw Exception(
        e.response?.data?["detail"] ??
            "Face recognition failed",
      );
    } catch (e) {
      print(
        "FACE RECOGNITION UNKNOWN ERROR: $e",
      );

      throw Exception(
        "Face recognition failed: $e",
      );
    }
  }
}