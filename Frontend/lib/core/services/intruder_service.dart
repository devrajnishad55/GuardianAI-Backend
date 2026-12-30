import 'package:dio/dio.dart';

import '../api/api_client.dart';
import '../api/endpoints.dart';
import 'storage_service.dart';


class IntruderService {

  // =========================================================
  // GET INTRUDER IMAGES
  // =========================================================

  Future<List<dynamic>> getIntruders() async {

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
      "GET INTRUDER IMAGES",
    );

    print(
      "USER ID : $userId",
    );

    print(
      "========================================",
    );

    try {

      final response =
          await ApiClient.dio.get(
        "${EndPoints.intruders}/$userId",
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
        "INTRUDER RESPONSE",
      );

      print(
        response.data,
      );

      print(
        "========================================",
      );

      return response.data["images"] ?? [];

    } on DioException catch (e) {

      print(
        "========================================",
      );

      print(
        "INTRUDER FETCH ERROR",
      );

      print(
        "STATUS : ${e.response?.statusCode}",
      );

      print(
        "DATA : ${e.response?.data}",
      );

      print(
        "MESSAGE : ${e.message}",
      );

      print(
        "========================================",
      );

      throw Exception(
        e.response?.data?["detail"] ??
            "Failed to load intruder images",
      );
    }
  }
}