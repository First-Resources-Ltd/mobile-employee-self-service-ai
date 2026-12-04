class ForgetPasswordModel {
  bool success;
  String message;

  ForgetPasswordModel({this.success, this.message});

  factory ForgetPasswordModel.fromJson(Map<String, dynamic> json) {
    return ForgetPasswordModel(
        success: json['success'], message: json['message']);
  }
}
