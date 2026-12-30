class EndPoints {
  static const String baseUrl = "http://192.168.1.8:8000";

  // Authentication
  static const String register = "/auth/register";
  static const String login = "/auth/login";
  static const String forgotPassword = "/auth/forgot-password";
  static const String resetPassword = "/auth/reset-password";
  // User
  static const String me = "/users/me";

  // Face
  static const String uploadFace = "/face/register";
  static const String trainFace = "/face/train";
  static const String recognize = "/face/recognize";

  // Intruder
  static const String intruders = "/intruders";

  // Owners
  static const String owners = "/owners";
}