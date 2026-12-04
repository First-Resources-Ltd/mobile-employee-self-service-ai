import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/news_model.dart';
import 'package:mobile_employee_self_service/widget/carousel.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/custom_text_style.dart';

class NewsDetail extends StatefulWidget {
  // ignore: use_key_in_widget_constructors
  const NewsDetail({this.news});
  final NewsModel news;
  @override
  _NewsDetailState createState() => _NewsDetailState();
}

class _NewsDetailState extends State<NewsDetail> {
  Widget newsWidget(String photo) => Container(
        padding: const EdgeInsets.fromLTRB(0, 0, 5, 0),
        alignment: Alignment.topLeft,
        child: Container(
          decoration: BoxDecoration(
            image: DecorationImage(image: MemoryImage(base64Decode(photo))),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Material(
      child: Container(
        height: MediaQuery.of(context).size.height,
        decoration: lightDecoration,
        child: Column(
          children: [
            const CustomAppBar(title: 'Berita'),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.fromLTRB(15, 0, 15, 15),
                decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(10))),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,
                  child: ListView(
                    children: [
                      Container(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          widget.news.newsTitle,
                          style: TextStyle(
                              fontSize: 25 * appData.fontValue(),
                              fontWeight: FontWeight.w600,
                              color: Colors.black),
                        ),
                      ),
                      ListTile(
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                              border: Border.all(
                                  color: Colors.black87, width: 0.25),
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(40))),
                          child: ClipRRect(
                              borderRadius:
                                  const BorderRadius.all(Radius.circular(40)),
                              child: widget.news.createdByPhoto == null ||
                                      widget.news.createdByPhoto == ''
                                  ? const Icon(
                                      Icons.person,
                                      color: Colors.blue,
                                      size: 25,
                                    )
                                  : Image.memory(base64Decode(
                                      widget.news.createdByPhoto))),
                        ),
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.news.posterName,
                              style: TextStyle(
                                  fontSize: 15 * appData.fontValue(),
                                  fontWeight: FontWeight.bold),
                            ),
                            // ignore: sized_box_for_whitespace, avoid_unnecessary_containers
                            Container(
                              // width: Get.width - 85,
                              child: Text(
                                DateFormat("MMMM dd , yyyy HH:mm")
                                    .format(widget.news.postedAt.toLocal()),
                                style: TextStyle(
                                    fontSize: 12 * appData.fontValue(),
                                    color: Colors.black54),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      widget.news.photo.isNotEmpty
                          // ignore: sized_box_for_whitespace
                          ? Container(
                              height: MediaQuery.of(context).orientation ==
                                      Orientation.portrait
                                  ? MediaQuery.of(context).size.height * 0.3
                                  : MediaQuery.of(context).size.width * 0.3,
                              child: Carousel(
                                images: widget.news.photo,
                                child: newsWidget,
                              ),
                            )
                          : Container(),
                      Container(
                          padding: const EdgeInsets.all(10),
                          alignment: Alignment.centerLeft,
                          child: customTextStyle(widget.news.newsDetail,
                              cutString: false)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
