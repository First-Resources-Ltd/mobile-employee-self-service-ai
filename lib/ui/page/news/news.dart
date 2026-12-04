import 'dart:convert';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/bloc/news_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/news_model.dart';
import 'package:mobile_employee_self_service/ui/page/news/news_detail.dart';
import 'package:mobile_employee_self_service/ui/page/news/news_post.dart';
import 'package:mobile_employee_self_service/widget/carousel.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/custom_text_style.dart';

class News extends StatefulWidget {
  const News({Key key, this.bloc}) : super(key: key);
  final NewsBloc bloc;
  @override
  _NewsState createState() => _NewsState();
}

class _NewsState extends State<News> {
  bool isPostNews = false;

  @override
  void initState() {
    widget.bloc.getNews();
    getIsPostNews();
    super.initState();
  }

  getIsPostNews() async {
    isPostNews = await widget.bloc.isPostNews();
    setState(() {});
  }

  // ignore: avoid_unnecessary_containers, sized_box_for_whitespace

  Widget newsWidget(String photo) => Container(
        padding: const EdgeInsets.fromLTRB(0, 0, 5, 15),
        alignment: Alignment.topLeft,
        // ignore: avoid_unnecessary_containers
        child: Container(
          decoration: BoxDecoration(
            image: DecorationImage(
                image: MemoryImage(
                  base64Decode(photo),
                ),
                fit: BoxFit.fill),
          ),
        ),
      );

  Widget listFeed(NewsModel newsModel, bool unRead) => Container(
        margin: const EdgeInsets.only(left: 15, right: 15, bottom: 10),
        padding: const EdgeInsets.all(5),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.all(Radius.circular(10)),
        ),
        child: Column(
          children: [
            // Container(color: Colors.brown[50], height: 10, margin: bottom(5)),
            ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.black87, width: 0.25),
                      borderRadius:
                          const BorderRadius.all(Radius.circular(40))),
                  child: const ClipRRect(
                      borderRadius: BorderRadius.all(Radius.circular(40)),
                      child: Icon(
                        Icons.person,
                        color: Colors.blue,
                        size: 25,
                      )),
                ),
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      newsModel.posterName,
                      style: TextStyle(
                          fontSize: 18 * appData.fontValue(),
                          fontWeight: FontWeight.bold),
                    ),
                    // ignore: sized_box_for_whitespace
                    Container(
                      width: MediaQuery.of(context).size.width * 0.9,
                      child: Text(
                        DateFormat("MMMM dd , yyyy HH:mm")
                            .format(newsModel.postedAt),
                        style: TextStyle(
                            fontSize: 12 * appData.fontValue(),
                            color: Colors.black54),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                trailing: newsModel.posterNik == appData.user.nik
                    ? IconButton(
                        icon: const Icon(
                          Icons.more_vert,
                          color: Colors.black,
                        ),
                        onPressed: () {
                          actionNews(newsModel);
                        },
                      )
                    : const Text('')),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              alignment: Alignment.centerLeft,
              child: Text(
                newsModel.newsTitle,
                style: TextStyle(
                    fontSize: 15 * appData.fontValue(),
                    fontWeight: FontWeight.w600,
                    color: Colors.black),
              ),
            ),
            const SizedBox(
              height: 5,
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              alignment: Alignment.centerLeft,
              child: customTextStyle(newsModel.newsDetail),
            ),
            const SizedBox(
              height: 2,
            ),
            InkWell(
              onTap: () {
                widget.bloc.readNews(newsModel);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => NewsDetail(news: newsModel)),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                alignment: Alignment.centerLeft,
                // ignore: prefer_const_constructors
                child: Text('selengkapnya',
                    style: TextStyle(
                      fontSize: 14 * appData.fontValue(),
                      fontWeight: FontWeight.w400,
                      color: Colors.blue,
                      fontStyle: FontStyle.italic,
                      decoration: TextDecoration.underline,
                    )),
              ),
            ),
            const SizedBox(
              height: 5,
            ),
            // ignore: sized_box_for_whitespace
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              height: MediaQuery.of(context).orientation == Orientation.portrait
                  ? MediaQuery.of(context).size.height * 0.3
                  : MediaQuery.of(context).size.width * 0.3,
              child: Carousel(
                images: newsModel.photo,
                child: newsWidget,
              ),
            ),
          ],
        ),
      );

  Widget lsNewsFeed(List<NewsModel> lsNews, List<NewsModel> lsNewsLocal) =>
      MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: lsNews.length,
          itemBuilder: (BuildContext context, int index) {
            bool unRead = false;
            NewsModel news = lsNewsLocal.firstWhere(
                (e) => e.id == lsNews[index].id,
                orElse: () => null);
            if (news == null) {
              unRead = true;
            }
            return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 500),
                child: SlideAnimation(
                    verticalOffset: 44.0,
                    child: ScaleAnimation(
                        child: listFeed(lsNews[index], unRead))));
          },
        ),
      );

  actionNews(NewsModel news) {
    showModalBottomSheet(
        context: context,
        backgroundColor: Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(15.0), topRight: Radius.circular(15.0)),
        ),
        builder: (context) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: Text(
                  'Hapus Berita',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13 * appData.fontValue()),
                ),
                onTap: () async {
                  await AwesomeDialog(
                    context: context,
                    dialogType: DialogType.INFO,
                    animType: AnimType.BOTTOMSLIDE,
                    title: 'Konfirmasi',
                    desc: 'Ingin hapus berita ini ?',
                    btnCancelOnPress: () {},
                    btnOkColor: kPrimaryColor,
                    btnOkOnPress: () async {
                      bool successEdit = await showDialog(
                        context: context,
                        builder: (context) =>
                            FutureProgressDialog(widget.bloc.removeNews(news)),
                      );

                      if (successEdit) {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.SUCCES,
                          animType: AnimType.BOTTOMSLIDE,
                          title: 'Informasi',
                          desc: 'Sukses hapus berita',
                          btnOkColor: kPrimaryColor,
                          btnOkOnPress: () {
                            Navigator.pop(context);
                          },
                        ).show();
                      } else {
                        AwesomeDialog(
                          context: context,
                          dialogType: DialogType.ERROR,
                          animType: AnimType.BOTTOMSLIDE,
                          title: 'Informasi',
                          desc: 'Gagal hapus berita',
                          btnOkColor: kPrimaryColor,
                          btnOkOnPress: () {},
                        ).show();
                      }
                    },
                  ).show();
                },
              ),
            ],
          );
        });
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: lightDecoration,
        child: Column(
          children: [
            CustomAppBar(
              title: 'Berita',
              iconButton: isPostNews
                  ? IconButton(
                      onPressed: () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => NewsPost(
                                      bloc: widget.bloc,
                                    )));
                      },
                      icon: const Icon(
                        Icons.add_circle,
                        color: Colors.white,
                      ))
                  : const IconButton(
                      icon: Icon(
                        Icons.abc,
                        color: Colors.transparent,
                      ),
                      onPressed: null,
                    ),
            ),
            Expanded(
              child: StreamBuilder(
                stream: widget.bloc.lsNewsStream,
                builder:
                    (BuildContext context, AsyncSnapshot snapshotNewsServer) {
                  if (!snapshotNewsServer.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return StreamBuilder<List<NewsModel>>(
                      stream: widget.bloc.lsNewsLocalStream,
                      builder: (context, snapshotNewsLocal) {
                        if (!snapshotNewsLocal.hasData) {
                          return Container(
                            child: lsNewsFeed(snapshotNewsServer.data, []),
                          );
                        }
                        if (snapshotNewsLocal.data == null) {
                          return Container(
                            child: lsNewsFeed(snapshotNewsServer.data, []),
                          );
                        }
                        return Container(
                          child: lsNewsFeed(
                              snapshotNewsServer.data, snapshotNewsLocal.data),
                        );
                      });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
