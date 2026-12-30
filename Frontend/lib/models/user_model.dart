class UserModel {

  final int id;
  final String fullName;
  final String email;
  final bool faceRegistered;

  UserModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.faceRegistered,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {

    return UserModel(
      id: json["id"],
      fullName: json["full_name"],
      email: json["email"],
      faceRegistered: json["face_registered"],
    );
  }

  Map<String, dynamic> toJson() {

    return {
      "id": id,
      "full_name": fullName,
      "email": email,
      "face_registered": faceRegistered,
    };
  }
}