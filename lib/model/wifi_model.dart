class WifiModel {
  String wifiCode;
  String wifiCompanyGroup;
  String wifiCompanyRegion;
  String wifiCompanyCode;
  String wifiLocationCode;
  String wifiName;
  String wifiMacAddr;
  String wifiLatitude;
  String wifiLongitude;
  String wifiIpType;
  String wifiIp4Public;
  bool isActive;

  WifiModel(
      {this.wifiCode,
      this.wifiCompanyGroup,
      this.wifiCompanyRegion,
      this.wifiCompanyCode,
      this.wifiLocationCode,
      this.wifiName,
      this.wifiMacAddr,
      this.wifiLatitude,
      this.wifiLongitude,
      this.wifiIpType,
      this.wifiIp4Public,
      this.isActive});

  factory WifiModel.fromJson(Map<String, dynamic> json) {
    return WifiModel(
        wifiCode: json['wifi_code'],
        wifiCompanyGroup: json['wifi_company_group'],
        wifiCompanyRegion: json['wifi_company_region'],
        wifiCompanyCode: json['wifi_company_code'],
        wifiLocationCode: json['wifi_location_code'],
        wifiName: json['wifi_name'],
        wifiMacAddr: json['wifi_mac_addr'],
        wifiLatitude: json['wifi_latitude'],
        wifiLongitude: json['wifi_longitude'],
        wifiIpType: json['wifi_ip_type'],
        wifiIp4Public: json['wifi_ipv4_public'],
        isActive: json['is_active'] == 1 ? true : false);
  }

  Map<String, dynamic> toDb() => {
        'wifi_code': wifiCode,
        'wifi_company_group': wifiCompanyGroup,
        'wifi_company_region': wifiCompanyRegion,
        'wifi_company_code': wifiCompanyCode,
        'wifi_location_code': wifiLocationCode,
        'wifi_name': wifiName,
        'wifi_mac_addr': wifiMacAddr,
        'wifi_latitude': wifiLatitude,
        'wifi_longitude': wifiLongitude,
        'wifi_ip_type': wifiIpType,
        'wifi_ipv4_public': wifiIp4Public,
        'is_active': isActive ? 1 : 0
      };

  factory WifiModel.fromDb(Map<String, dynamic> json) {
    return WifiModel(
        wifiCode: json['wifi_code'],
        wifiCompanyGroup: json['wifi_company_group'],
        wifiCompanyRegion: json['wifi_company_region'],
        wifiCompanyCode: json['wifi_company_code'],
        wifiLocationCode: json['wifi_location_code'],
        wifiName: json['wifi_name'],
        wifiMacAddr: json['wifi_mac_addr'],
        wifiLatitude: json['wifi_latitude'],
        wifiLongitude: json['wifi_longitude'],
        wifiIpType: json['wifi_ip_type'],
        wifiIp4Public: json['wifi_ipv4_public'],
        isActive: json['is_active'] == 1 ? true : false);
  }
}
