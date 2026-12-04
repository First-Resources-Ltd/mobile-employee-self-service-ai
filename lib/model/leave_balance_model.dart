class LeaveBalanceModel {
  String nik;
  int remainingLeave;
  int pinjamCuti;
  int potongGaji;
  int usedLeave;
  int onGoing;

  LeaveBalanceModel(
      {this.nik,
      this.remainingLeave,
      this.pinjamCuti,
      this.potongGaji,
      this.usedLeave,
      this.onGoing});

  factory LeaveBalanceModel.fromJson(Map<String, dynamic> json) {
    return LeaveBalanceModel(
        nik: json['nik'],
        remainingLeave: json['remaining_leave'],
        pinjamCuti: json['pinjam_cuti'],
        potongGaji: json['potong_gaji'],
        usedLeave: json['used_leave'],
        onGoing: json['on_going']);
  }
}

class LeaveBalanceYearModel {
  String year;
  int totalLeave;
  int remainingLeave;
  int hangus;
  List<LeaveDeduction> leaveDeductionDetail;

  LeaveBalanceYearModel(
      {this.year,
      this.totalLeave,
      this.remainingLeave,
      this.hangus,
      this.leaveDeductionDetail});

  factory LeaveBalanceYearModel.fromJson(Map<String, dynamic> json) {
    List leaveDeduction = json['leaves_deduction_detail'] ?? [];

    return LeaveBalanceYearModel(
      year: json['tahun'].toString(),
      totalLeave: json['start_balances'],
      remainingLeave: json['remaining_leave'],
      hangus: json['hangus'],
      leaveDeductionDetail: leaveDeduction.isNotEmpty
          ? (leaveDeduction.map((x) => LeaveDeduction.fromJson(x))).toList()
          : [],
    );
  }
  int get totalLeaveDed {
    int total = 0;
    for (var x in leaveDeductionDetail) {
      total += x.leaveDeduction;
    }
    return total;
  }
}

class LeaveDeduction {
  String leaveCode;
  String leaveName;
  int leaveDeduction;
  DateTime requestedAt;

  LeaveDeduction(
      {this.leaveCode, this.leaveName, this.leaveDeduction, this.requestedAt});

  factory LeaveDeduction.fromJson(Map<String, dynamic> json) {
    return LeaveDeduction(
        leaveCode: json['leaves_code'],
        leaveName: json['leaves_name'],
        leaveDeduction: json['leaves_deduction'],
        requestedAt: DateTime.parse(json['requested_at']));
  }
}
