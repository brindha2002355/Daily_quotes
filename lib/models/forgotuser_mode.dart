class ForgotPasswordModel {

  final String fullname;
  final String email;
  final String newPassword;
  final String confirmPassword;

  ForgotPasswordModel({
    required this.fullname,
    required this.email,
    required this.newPassword,
    required this.confirmPassword,
  });

  // FROM JSON
  factory ForgotPasswordModel.fromJson(
      Map<String, dynamic> json,
      ) {

    return ForgotPasswordModel(
      fullname: json['fullname'] ?? '',
      email: json['email'] ?? '',
      newPassword: json['newPassword'] ?? '',
      confirmPassword: json['confirmPassword'] ?? '',
    );
  }

  // TO JSON
  Map<String, dynamic> toJson() {

    return {
      "fullname": fullname,
      "email": email,
      "newPassword": newPassword,
      "confirmPassword": confirmPassword,
    };
  }
}