class LocationModel {
  String locationCode;
  String locationName;
  String cityCode;

  LocationModel({this.locationCode, this.locationName, this.cityCode});

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
        locationCode: json['kode_lokasi'],
        locationName: json['nama_lokasi'],
        cityCode: json['city_code']);
  }
}
