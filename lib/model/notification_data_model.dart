class NotificationDataModel {
  String nikRequester;
  String mobileRoute;

  NotificationDataModel({this.nikRequester, this.mobileRoute});

  factory NotificationDataModel.fromJson(Map<String, dynamic> json) {
    return NotificationDataModel(
        nikRequester: json['nik_requester'], mobileRoute: json['mobile_route']);
  }
}
