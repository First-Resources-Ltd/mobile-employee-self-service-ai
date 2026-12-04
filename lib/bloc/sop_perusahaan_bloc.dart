// ignore_for_file: unused_import

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fluttertoast/fluttertoast.dart';
import 'package:mobile_employee_self_service/model/leave_type_model.dart';
import 'package:mobile_employee_self_service/model/news_model.dart';
import 'package:mobile_employee_self_service/model/sop_perusahaan_model.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:path_provider/path_provider.dart';
import 'package:rxdart/rxdart.dart';

class SOPPerusahaanBloc {
  final Repository _repository = Repository();
  List<SOPDataModel> lsSOPPerusahaan = [];

  final lsSOPPerusahaanFetcher = BehaviorSubject<List<SOPDataModel>>();
  final fileSOPFetcher = BehaviorSubject<File>();

  Stream<List<SOPDataModel>> get lsSOPPerusahaanStream =>
      lsSOPPerusahaanFetcher.stream;
  Stream<File> get fileSOPStream => fileSOPFetcher.stream;

  Future getSOPPerusahaan() async {
    try {
      lsSOPPerusahaan = await _repository.getSOPPerusahaan();
      lsSOPPerusahaanFetcher.sink.add(lsSOPPerusahaan);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil SOP Perusahaan');
      return null;
    }
  }

  Future getSOPPerusahaanByCode(String code) async {
    try {
      String base64 = await _repository.getSOPPerusahaanByCode(code);
      File filePdf = await base64ToFIle(base64);
      fileSOPFetcher.sink.add(filePdf);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil SOP Perusahaan');
      return null;
    }
  }

  Future<File> base64ToFIle(String pdf) async {
    Uint8List bytes = base64.decode(pdf);
    const fileName = 'sop';
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes);

    return file;
  }

  Future<List<DetailSOP>> searchSOP(String keyword) async {
    List<DetailSOP> sop = await _repository.searchSOP(keyword);
    return sop;
  }

  dispose() {
    if (lsSOPPerusahaanFetcher.isClosed != false) {
      lsSOPPerusahaanFetcher.close();
    }
  }
}
