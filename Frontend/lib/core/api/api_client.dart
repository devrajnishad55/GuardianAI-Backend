import 'package:dio/dio.dart';

import 'endpoints.dart';

class ApiClient {
  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: EndPoints.baseUrl,

      // Connection timeout
      connectTimeout: const Duration(
        seconds: 30,
      ),

      // Upload/request timeout
      sendTimeout: const Duration(
        minutes: 5,
      ),

      // Face training can take more than 30 seconds
      receiveTimeout: const Duration(
        minutes: 5,
      ),

      headers: {
        "Content-Type": "application/json",
      },
    ),
  );
}