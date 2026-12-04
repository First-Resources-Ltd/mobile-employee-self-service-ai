// ignore_for_file: unused_import

import 'package:fluttertoast/fluttertoast.dart';
import 'package:mobile_employee_self_service/helper/client_db.dart';
import 'package:mobile_employee_self_service/model/leave_type_model.dart';
import 'package:mobile_employee_self_service/model/news_model.dart';
import 'package:mobile_employee_self_service/model/trans_leave_model.dart';
import 'package:mobile_employee_self_service/service/repository.dart';
import 'package:rxdart/rxdart.dart';

class NewsBloc {
  final Repository _repository = Repository();
  List<NewsModel> lsNews = [];
  List<NewsModel> lsNewsLocal = [];
  int unReadNews = 0;
  final _db = ClientDb();

  final lsNewsFetcher = BehaviorSubject<List<NewsModel>>();
  final lsNewsLocalFetcher = BehaviorSubject<List<NewsModel>>();
  final unreadNewsFetcher = BehaviorSubject<int>();

  Stream<List<NewsModel>> get lsNewsStream => lsNewsFetcher.stream;
  Stream<List<NewsModel>> get lsNewsLocalStream => lsNewsLocalFetcher.stream;
  Stream<int> get unReadNewsStream => unreadNewsFetcher.stream;

  Future getNews() async {
    try {
      lsNews = await _repository.getNews();
      lsNewsLocal = await _repository.getNewsLocal();
      lsNewsFetcher.sink.add(lsNews);
      lsNewsLocalFetcher.sink.add(lsNewsLocal);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil berita');
      return null;
    }
  }

  Future readNews(NewsModel news) async {
    await _db.insert('News', news.toDb());
    if (unReadNews > 0) {
      unReadNews -= 1;
      unreadNewsFetcher.sink.add(unReadNews);
    }
  }

  Future compareNewsServerToLocal() async {
    try {
      List<NewsModel> lsNewsServer = await _repository.getNews();
      lsNewsLocal = await _repository.getNewsLocal();

      for (var newsServer in lsNewsServer) {
        NewsModel news = lsNewsLocal.firstWhere((e) => e.id == newsServer.id,
            orElse: () => null);
        if (news == null) {
          unReadNews += 1;
        }
      }
      unreadNewsFetcher.sink.add(unReadNews);
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal mengambil berita');
      return null;
    }
  }

  Future<bool> saveNews(NewsModel data) async {
    try {
      NewsModel newsModel = await _repository.saveNews(data);
      if (newsModel != null) {
        lsNews.add(newsModel);
        lsNewsFetcher.sink.add(lsNews);
      }
      return true;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal simpan berita');
      return false;
    }
  }

  Future<bool> removeNews(NewsModel data) async {
    try {
      bool remove = await _repository.deleteNews(data);
      if (remove) {
        NewsModel news =
            lsNews.firstWhere((e) => e.id == data.id, orElse: () => null);
        if (news != null) {
          lsNews.removeWhere((x) => x.id == news.id);
          lsNewsFetcher.sink.add(lsNews);
          return true;
        } else {
          Fluttertoast.showToast(msg: 'Gagal, berita tidak ditemukan');
          return false;
        }
      }
      return remove;
    } catch (e) {
      Fluttertoast.showToast(msg: 'Gagal hapus berita');
      return false;
    }
  }

  Future<bool> isPostNews() async {
    bool res = await _repository.isPostNews();
    return res;
  }

  dispose() {
    if (lsNewsFetcher.isClosed != false) lsNewsFetcher.close();
  }
}
