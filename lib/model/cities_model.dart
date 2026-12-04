class CitiesModel {
  String cityCode;
  String cityName;
  String countryCode;
  String countryName;

  CitiesModel(
      {this.cityCode, this.cityName, this.countryCode, this.countryName});

  factory CitiesModel.fromJson(Map<String, dynamic> json) {
    return CitiesModel(
        cityCode: json['city_code'],
        cityName: json['city_name'],
        countryCode: json['country_code'],
        countryName: json['country_name']);
  }
}
