class CheckForUpdateModel {
  String appVersion;
  String linkUrl;
  String releaseNote;

  CheckForUpdateModel({this.appVersion, this.linkUrl, this.releaseNote});

  factory CheckForUpdateModel.fromJson(Map<String, dynamic> json) {
    return CheckForUpdateModel(
        appVersion: json['app_version'],
        linkUrl: json['link_url'],
        releaseNote: json['release_note']);
  }
}
