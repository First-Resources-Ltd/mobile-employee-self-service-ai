class CanvasModel {
  CanvasModel(
      {this.code,
      this.name,
      this.imgUrl,
      this.width,
      this.hasNotif,
      this.type,
      this.documentUrl,
      this.child});
  String code;
  String name;
  String imgUrl;
  double width;
  bool hasNotif;
  String type;
  String documentUrl;
  List<String> child;
}

class MedicalTypeModel {
  String code;
  String name;
  String iconUrl;
  bool claimForFamily;
  List detail;
  MedicalTypeModel(
      {this.code, this.name, this.iconUrl, this.claimForFamily, this.detail});
}
