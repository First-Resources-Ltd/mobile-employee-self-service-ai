import 'package:mobile_employee_self_service/helper/global.dart';

class NewsModel {
  int id;
  String posterNik;
  String posterName;
  String posterJobTitle;
  String newsTitle;
  String newsDetail;
  DateTime postedAt;
  String createdByPhoto;
  List<String> photo;
  String groupPerusahaan;

  NewsModel(
      {this.id,
      this.posterNik,
      this.posterName,
      this.posterJobTitle,
      this.newsTitle,
      this.newsDetail,
      this.postedAt,
      this.createdByPhoto,
      this.photo,
      this.groupPerusahaan});

  factory NewsModel.fromJson(Map<String, dynamic> json) {
    List listPhoto = json['photo'] ?? [];
    return NewsModel(
        id: json['id'],
        posterNik: json['poster_nik'],
        posterName: json['poster_name'],
        posterJobTitle: json['poster_job_title'],
        newsTitle: json['news_title'],
        newsDetail: json['news_detail'],
        postedAt: DateTime.parse(json['posted_at']),
        createdByPhoto: json['created_by_photo'],
        photo: listPhoto.map((e) => e.toString()).toList(),
        groupPerusahaan: json['group_perusahaan']);
  }

  Map<String, dynamic> toJson() => {
        'poster_nik': posterNik,
        'poster_name': posterName,
        'poster_job_title': posterJobTitle,
        'news_title': newsTitle,
        'news_detail': newsDetail,
        'posted_at': postedAt.toString(),
        'created_by_photo': createdByPhoto,
        'photo': photo,
        'group_perusahaan': appData.appGroupCompany
      };

  Map<String, dynamic> toDb() => {
        'ID': id.toString(),
      };

  factory NewsModel.fromDb(Map<String, dynamic> json) {
    return NewsModel(id: int.parse(json['ID']));
  }
}
