class HotelModel {
  String hotelCode;
  String hotelName;
  String cityCode;

  HotelModel({this.hotelCode, this.hotelName, this.cityCode});

  factory HotelModel.fromJson(Map<String, dynamic> json) {
    return HotelModel(
        hotelCode: json['hotel_code'],
        hotelName: json['hotel_name'],
        cityCode: json['city_code']);
  }
}
