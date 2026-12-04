class CountryModel {
  String countryCode;
  String countryName;

  CountryModel({this.countryCode, this.countryName});

  factory CountryModel.fromJson(Map<String, dynamic> json) {
    return CountryModel(
        countryCode: json['country_code'], countryName: json['country_name']);
  }
}
