// ignore_for_file: avoid_print, unused_import

import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/io_client.dart';
import 'package:mobile_employee_self_service/helper/app_setting.dart';
import 'package:http/http.dart' as http;
import 'package:mobile_employee_self_service/helper/client_api.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/medical_claim_model.dart';

class MedicalClaimController {
  final ioc = HttpClient();
  Dio api = ClientApi().dio;
  Future<List<MedicalClaimModel>> getMedicalClaim() async {
    try {
      final responseApi =
          await api.get('/employee_medical_nik/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => MedicalClaimModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<AvailableMedical> getAvilableMedicalClaim() async {
    try {
      final responseApi =
          await api.get('/get_available_medical/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      if (result['success']) {
        final AvailableMedical medical =
            AvailableMedical.fromJson(result['data']);
        return medical;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<FamilyModel>> getFamily() async {
    try {
      final responseApi =
          await api.get('/family_medical_claim/${appData.user.nik}');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => FamilyModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<HubunganKeluarga>> getHubunganKeluarga() async {
    try {
      final responseApi = await api.get('/hubungan_keluarga');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => HubunganKeluarga.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<List<DocumentModel>> getDocumentByCode(String medicalCode) async {
    try {
      final responseApi = await api.get('/get_document_by_code/$medicalCode');
      final result = json.decode(responseApi.data);
      List l = result['data'];
      return l.map((x) => DocumentModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<MedicalClaimModel> saveMedicalClaim(
      MedicalClaimModel medicalClaimModel) async {
    try {
      var dataEncode = json.encode(medicalClaimModel);
      final responseApi = await api.post('/save_medical',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final MedicalClaimModel medicalClaim =
            MedicalClaimModel.fromJson(result['data']);
        return medicalClaim;
      } else {
        appData.message = result['message'];
        return null;
      }
    } catch (e) {
      return throw Exception("Failed");
    }
  }

  Future<MedicalClaimModel> addAttachmentMedical(
      MedicalClaimModel medicalClaimModel) async {
    try {
      var dataEncode = json.encode(medicalClaimModel.toJsonEdit());
      final responseApi = await api.post('/edit_attachment_medical',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      final MedicalClaimModel medicalClaim =
          MedicalClaimModel.fromJson(result['data']);
      return medicalClaim;
    } catch (e) {
      return throw Exception("Failed");
    }
  }

  Future<MedicalClaimModel> approveMedical(
      MedicalClaimModel medicalClaimModel) async {
    try {
      var dataEncode = json.encode(medicalClaimModel.toJsonApprove());
      final responseApi = await api.post('/approve_medical',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final MedicalClaimModel medical =
            MedicalClaimModel.fromJson(result['data']);
        return medical;
      } else {
        appData.message = result['message'];
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<MedicalClaimModel> rejectMedical(
      MedicalClaimModel medicalClaimModel) async {
    try {
      var dataEncode = json.encode(medicalClaimModel.toJsonReject());
      final responseApi = await api.post('/reject_medical',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success'] != null) {
        final MedicalClaimModel medical =
            MedicalClaimModel.fromJson(result['data']);
        return medical;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<MedicalClaimModel> cancelMedicalClaim(MedicalClaimModel data) async {
    try {
      var dataEncode = json.encode(data.toJsonCancel());
      final responseApi = await api.post('/cancel_medical_claim',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      final MedicalClaimModel medical =
          MedicalClaimModel.fromJson(result['data']);
      return medical;
    } catch (e) {
      print(e);
      return null;
    }
  }

  Future<PlafonMedical> getRemainingplafonByCode(
      String medicalType, DateTime medicalDate) async {
    try {
      Map<String, dynamic> jsonData;
      jsonData = <String, dynamic>{
        'requester_nik': appData.user.nik,
        'medical_type_code': medicalType,
        'kode_tingkat_jabatan': appData.user.currentJob.kodeTingkatJabatan,
        'medical_date': medicalDate.toString()
      };
      var dataEncode = json.encode(jsonData);
      print(dataEncode);
      final responseApi = await api.post('/get_plafon_by_code',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);
      if (result['data'] == null) {
        return PlafonMedical();
      }
      final PlafonMedical plafonMedical =
          PlafonMedical.fromJson(result['data']);

      return plafonMedical;
    } catch (e) {
      return null;
    }
  }

  Future<List<MedicalClaimModel>> getMedicalNeedApprove(String nik) async {
    try {
      final responseApi = await api.get('/get_medical_approval/$nik');
      final result = json.decode(responseApi.data);

      List l = result['data'];
      return l.map((x) => MedicalClaimModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<MedicalClaimModel>> getApproveRejectMedicalHistory(
      String nik) async {
    try {
      final responseApi = await api.get('/approve_reject_medical_history/$nik');
      final result = json.decode(responseApi.data);

      List l = result['data'];
      return l.map((x) => MedicalClaimModel.fromJson(x)).toList();
    } catch (e) {
      print(e);
      return [];
    }
  }

  Future<List<MedicalPlafonModel>> getMedicalPlafonByMonth(
      String medicalTypeCode) async {
    Map<String, dynamic> jsonData;
    jsonData = <String, dynamic>{
      "requester_nik": appData.user.nik,
      "medical_type_code": medicalTypeCode
    };
    var dataEncode = json.encode(jsonData);

    final responseApi = await api.post('/get_plafon_by_month',
        data: dataEncode, options: Options(contentType: "application/json"));
    final result = json.decode(responseApi.data);

    List l = result['data'];
    return l.map((x) => MedicalPlafonModel.fromJson(x)).toList();
  }

  Future<RemainingPlafonModel> getUsedRemainingPlafon(
      String medicalTypeCode) async {
    Map<String, dynamic> jsonData;
    jsonData = <String, dynamic>{
      "nik": appData.user.nik,
      "medical_type_code": medicalTypeCode
    };

    try {
      var dataEncode = json.encode(jsonData);

      final responseApi = await api.post('/get_used_remain_plafon',
          data: dataEncode, options: Options(contentType: "application/json"));
      final result = json.decode(responseApi.data);

      if (result['success']) {
        final RemainingPlafonModel plafonMedical =
            RemainingPlafonModel.fromJson(result['data']);
        return plafonMedical;
      } else {
        return null;
      }
    } catch (e) {
      print(e);
      return null;
    }
  }
}
