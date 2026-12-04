class LeaveTypeModel {
  String leaveCode;
  String leaveName;

  LeaveTypeModel({this.leaveCode, this.leaveName});

  factory LeaveTypeModel.fromJson(Map<String, dynamic> json) {
    return LeaveTypeModel(
        leaveCode: json['leaves_code'], leaveName: json['leaves_name']);
  }
}

class CustomType {
  String leaveCode;
  String leaveName;
  int limit;

  CustomType({this.leaveCode, this.leaveName, this.limit});
}
