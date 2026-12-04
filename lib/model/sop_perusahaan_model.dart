class SOPDataModel {
  String kategori;
  List<DetailSOP> detailSOP;

  SOPDataModel({this.kategori, this.detailSOP});

  factory SOPDataModel.fromJson(Map<String, dynamic> json) {
    List detail = json['data'] ?? [];
    return SOPDataModel(
        kategori: json['kategori'],
        detailSOP: detail.isNotEmpty
            ? (detail.map((x) => DetailSOP.fromJson(x))).toList()
            : []);
  }
}

class DetailSOP {
  String kodeSOP;
  String namaSOP;
  String keterangan;
  DateTime createdAt;
  String creatorName;

  DetailSOP(
      {this.kodeSOP,
      this.namaSOP,
      this.keterangan,
      this.createdAt,
      this.creatorName});

  factory DetailSOP.fromJson(Map<String, dynamic> json) {
    return DetailSOP(
        kodeSOP: json['kode_sop'],
        namaSOP: json['nama_sop'],
        keterangan: json['keterangan'],
        createdAt: DateTime.parse(json['created_at']),
        creatorName: json['creator_name']);
  }
}
