import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:mobile_employee_self_service/helper/global.dart';

class UserModel {
  int id;
  String nik;
  String username;
  String email;
  String nama;
  String ktp;
  String jenisKelamin;
  String currentPass;
  bool active;
  bool changePassword;
  String photo;
  String superior01;
  String superior02;
  bool isAccessRegion;
  CurrentJob currentJob;

  UserModel(
      {this.id,
      this.username,
      this.nik,
      this.email,
      this.nama,
      this.ktp,
      this.jenisKelamin,
      this.photo,
      this.currentPass,
      this.active,
      this.changePassword,
      this.superior01,
      this.superior02,
      this.isAccessRegion,
      this.currentJob});

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      username: json['username'],
      nik: json['nik'],
      email: json['email'],
      ktp: json['ktp'],
      jenisKelamin: json['jenis_kelamin'],
      nama: json['nama'],
      currentPass: json['current_pass'],
      active: json['active'] == 1 ? true : false,
      changePassword: json['change_password'] == 1 ? true : false,
      photo: json['photo'],
      superior01: json['superior_01'],
      superior02: json['superior_02'],
      isAccessRegion: json['is_access_region'],
      currentJob: json['current_job'] == null
          ? null
          : CurrentJob.fromJson(json['current_job']),
    );
  }

  Map<String, dynamic> toDb() => {
        'id': id,
        'username': username,
        'nik': nik,
        'email': email,
        'nama': nama,
        'ktp': ktp,
        'jenis_kelamin': jenisKelamin,
        'photo': photo,
        'superior_01': superior01,
        'superior_02': superior02,
        'current_pass': currentPass,
        'active': active ? 1 : 0,
        'change_password': changePassword ? 1 : 0,
        'is_access_region': isAccessRegion ? 1 : 0
      };

  factory UserModel.fromDb(Map<String, dynamic> json) {
    return UserModel(
        id: json['id'],
        username: json['username'],
        nik: json['nik'],
        email: json['email'],
        nama: json['nama'],
        ktp: json['ktp'],
        jenisKelamin: json['jenis_kelamin'],
        currentPass: json['current_pass'],
        active: json['active'] == 1 ? true : false,
        changePassword: json['change_password'] == 1 ? true : false,
        photo: json['photo'],
        superior01: json['superior_01'],
        superior02: json['superior_02'],
        isAccessRegion: json['is_access_region'] == 1 ? true : false);
  }

  String get photoUrl {
    String url = '$baseUrl/get_photo/$nik?api_token=${appData.token}';
    return url;
  }
}

class CurrentJob {
  int id;
  String nik;
  String kodePerusahaan;
  String namaPerusahaan;
  String groupOrganisasi;
  String kodeOrganisasi;
  String namaOrganisasi;
  String kodeJabatan;
  String namaJabatan;
  String kodeTingkatJabatan;
  String namaTingkatJabatan;
  String kodeStatusKaryawan;
  String namaStatusKaryawan;
  String kodeLokasi;
  String namaLokasi;
  String namaDetailLokasi;
  String cityCode;
  String kodeWilayah;

  CurrentJob(
      {this.id,
      this.nik,
      this.kodePerusahaan,
      this.namaPerusahaan,
      this.groupOrganisasi,
      this.kodeOrganisasi,
      this.kodeJabatan,
      this.namaJabatan,
      this.kodeTingkatJabatan,
      this.namaTingkatJabatan,
      this.kodeStatusKaryawan,
      this.namaStatusKaryawan,
      this.namaOrganisasi,
      this.kodeLokasi,
      this.namaLokasi,
      this.namaDetailLokasi,
      this.cityCode,
      this.kodeWilayah});

  factory CurrentJob.fromJson(Map<String, dynamic> json) {
    return CurrentJob(
        id: json['id'],
        nik: json['nik'],
        kodePerusahaan: json['kode_perusahaan'],
        namaPerusahaan: json['nama_perusahaan'],
        groupOrganisasi: json['group_organisasi'],
        kodeOrganisasi: json['kode_organisasi'],
        namaOrganisasi: json['nama_organisasi'],
        kodeJabatan: json['kode_jabatan'],
        namaJabatan: json['nama_jabatan'],
        kodeTingkatJabatan: json['kode_tingkat_jabatan'],
        namaTingkatJabatan: json['nama_tingkat_jabatan'],
        kodeStatusKaryawan: json['kode_status_karyawan'],
        namaStatusKaryawan: json['nama_status_karyawan'],
        kodeLokasi: json['kode_lokasi'],
        namaLokasi: json['nama_lokasi'],
        namaDetailLokasi: json['nama_detail_lokasi'],
        cityCode: json['city_code'],
        kodeWilayah: json['kode_wilayah_perusahaan']);
  }

  Map<String, dynamic> toDb() => {
        'id': id,
        'nik': nik,
        'kode_perusahaan': kodePerusahaan,
        'nama_perusahaan': namaPerusahaan,
        'group_organisasi': groupOrganisasi,
        'kode_organisasi': kodeOrganisasi,
        'nama_organisasi': namaOrganisasi,
        'kode_jabatan': kodeJabatan,
        'nama_jabatan': namaJabatan,
        'kode_tingkat_jabatan': kodeTingkatJabatan,
        'nama_tingkat_jabatan': namaTingkatJabatan,
        'kode_status_karyawan': kodeStatusKaryawan,
        'nama_status_karyawan': namaStatusKaryawan,
        'kode_lokasi': kodeLokasi,
        'nama_lokasi': namaLokasi,
        'nama_detail_lokasi': namaDetailLokasi,
        'city_code': cityCode,
        'kode_wilayah': kodeWilayah
      };

  factory CurrentJob.fromDb(Map<String, dynamic> json) {
    return CurrentJob(
        id: json['id'],
        nik: json['nik'],
        kodePerusahaan: json['kode_perusahaan'],
        namaPerusahaan: json['nama_perusahaan'],
        groupOrganisasi: json['group_organisasi'],
        kodeOrganisasi: json['kode_organisasi'],
        namaOrganisasi: json['nama_organisasi'],
        kodeJabatan: json['kode_jabatan'],
        namaJabatan: json['nama_jabatan'],
        kodeTingkatJabatan: json['kode_tingkat_jabatan'],
        namaTingkatJabatan: json['nama_tingkat_jabatan'],
        kodeStatusKaryawan: json['kode_status_karyawan'],
        namaStatusKaryawan: json['nama_status_karyawan'],
        kodeLokasi: json['kode_lokasi'],
        namaLokasi: json['nama_lokasi'],
        namaDetailLokasi: json['nama_detail_lokasi'],
        cityCode: json['city_code'],
        kodeWilayah: json['kode_wilayah']);
  }
}
