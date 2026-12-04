import 'dart:io';

import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:future_progress_dialog/future_progress_dialog.dart';
import 'dart:convert';
import 'package:mobile_employee_self_service/bloc/news_bloc.dart';
import 'package:mobile_employee_self_service/color_asset.dart';
import 'package:mobile_employee_self_service/helper/global.dart';
import 'package:mobile_employee_self_service/model/news_model.dart';
import 'package:mobile_employee_self_service/widget/button.dart';
import 'package:mobile_employee_self_service/widget/custom_app_bar.dart';
import 'package:mobile_employee_self_service/widget/image_galery.dart';
import 'package:image_picker/image_picker.dart';

class NewsPost extends StatefulWidget {
  // ignore: use_key_in_widget_constructors
  const NewsPost({this.news, this.bloc});
  final NewsModel news;
  final NewsBloc bloc;
  @override
  _NewsPostState createState() => _NewsPostState();
}

class _NewsPostState extends State<NewsPost> {
  TextEditingController newsController = TextEditingController();
  TextEditingController titleController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  List<String> base64 = [];

  @override
  void initState() {
    super.initState();

    // edit
    // if (widget.news != null) {
    //   selectedcategory =
    //       category.where((e) => e.id == widget.news.categoryId).first;
    //   titleController.text = widget.news.title;
    //   newsController.text = widget.news.detail;
    //   base64 = widget.news.photo;
    // }
  }

  Future takeImage() async {
    // ignore: deprecated_member_use
    var image = await _picker.getImage(
        source: ImageSource.camera,
        maxHeight: 780,
        maxWidth: 780,
        imageQuality: 100);
    if (image != null) {
      setState(() {
        // if (base64.length < 3) {
        List<int> imageBytes = File(image.path).readAsBytesSync();
        base64.add(base64Encode(imageBytes));
        // }
      });
    }
  }

  Future getImage() async {
    // ignore: deprecated_member_use
    var image = await _picker.getImage(
        source: ImageSource.gallery,
        maxHeight: 780,
        maxWidth: 780,
        imageQuality: 100);
    if (image != null) {
      setState(() {
        // if (base64.length < 3) {
        List<int> imageBytes = File(image.path).readAsBytesSync();
        base64.add(base64Encode(imageBytes));
        // }
      });
    }
  }

  Future saveNews() async {
    NewsModel model = NewsModel();
    model.posterNik = appData.user.nik;
    model.posterName = appData.user.nama;
    model.posterJobTitle = appData.user.currentJob.kodeTingkatJabatan;
    model.newsTitle = titleController.text;
    model.newsDetail = newsController.text;
    model.postedAt = DateTime.now();
    model.photo = base64;

    try {
      // if keyboard acrive then close keyboard
      FocusScopeNode currentFocus = FocusScope.of(context);
      if (!currentFocus.hasPrimaryFocus) {
        currentFocus.unfocus();
      }

      AwesomeDialog(
        context: context,
        dialogType: DialogType.WARNING,
        animType: AnimType.BOTTOMSLIDE,
        title: 'Konfirmasi',
        desc: 'Yakin ingin posting berita ?',
        btnOkColor: kPrimaryColor,
        btnCancelOnPress: () {},
        btnOkOnPress: () async {
          bool successSave = await showDialog(
            context: context,
            builder: (context) =>
                FutureProgressDialog(widget.bloc.saveNews(model)),
          );

          if (successSave) {
            setState(() {
              Navigator.pop(context);
            });
          }
        },
      ).show();
    } catch (e) {
      Fluttertoast.showToast(msg: 'Error Save News');
    }
  }

  // Future<bool> editPost() async {
  //   String token = gc.local.getString(keyTokenLogin) ?? '';
  //   int userID = gc.local.getInt(keyUserId) ?? 0;
  //   News news = News();
  //   news.id = widget.news.id;
  //   news.categoryId = selectedcategory.id;
  //   news.title = titleController.text;
  //   news.detail = newsController.text;
  //   news.bioid = gc.local.getInt(keyBioId) ?? 0;
  //   news.jobTitleCode = gc.userDataLocal['job_title_code'];
  //   news.createdBy = widget.news.createdBy;
  //   news.namePoster =gc.userDataLocal['name'];
  //   news.photo = base64;
  //   news.updatedBy = userID;
  //   var data = json.encode(news.toJsonEdit());
  //   print(data);
  //   try {
  //     var response = await http.post(gc.baseUrl + 'edit_news?api_token=$token',
  //         headers: {"Content-type": "application/json"}, body: data);
  //     var res = jsonDecode(response.body);
  //     await Api().getOnlineNews();
  //     gc.updateDataTransaction();
  //     // await gc.updateNewsLocal(news);
  //     print(res);
  //     return true;
  //   } catch (e) {
  //     print(e);
  //     return false;
  //   }
  // }

  Widget newsWidget(String photo) => Container(
        padding: const EdgeInsets.fromLTRB(0, 0, 5, 0),
        alignment: Alignment.topLeft,
        // ignore: avoid_unnecessary_containers
        child: Container(
          child: Card(
            elevation: 1,
            // ignore: sized_box_for_whitespace
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              child:
                  Center(child: Image(image: MemoryImage(base64Decode(photo)))),
            ),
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
            const CustomAppBar(title: 'Posting Berita'),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.all(15),
                decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.all(Radius.circular(10))),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  removeBottom: true,
                  child: ListView(
                    children: [
                      TextField(
                        controller: titleController,
                        keyboardType: TextInputType.text,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(
                              borderSide: BorderSide(color: Colors.teal)),
                          focusedBorder: OutlineInputBorder(
                            borderSide:
                                BorderSide(color: Colors.orange, width: 1),
                          ),
                          focusColor: Colors.black,
                          labelText: 'Judul',
                          labelStyle: TextStyle(color: Colors.grey),
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),

                      // ignore: sized_box_for_whitespace
                      Container(
                        height: MediaQuery.of(context).size.height * 0.15,
                        child: TextField(
                          controller: newsController,
                          maxLines: 8,
                          keyboardType: TextInputType.multiline,
                          decoration: const InputDecoration(
                            border: OutlineInputBorder(
                                borderSide: BorderSide(color: Colors.teal)),
                            focusedBorder: OutlineInputBorder(
                              borderSide:
                                  BorderSide(color: Colors.orange, width: 1),
                            ),
                            focusColor: Colors.black,
                            labelText: 'Input Berita',
                            labelStyle: TextStyle(color: Colors.grey),
                          ),
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Container(
                        decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey),
                            borderRadius: BorderRadius.circular(5)),
                        child: ExpansionTile(
                          initiallyExpanded: true,
                          title: Text(
                            'Pilih Gambar (Opsional)',
                            style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13 * appData.fontValue()),
                          ),
                          leading: const Icon(Icons.image),
                          children: [
                            ImageGallery(
                                entry: true,
                                height: MediaQuery.of(context).orientation ==
                                        Orientation.portrait
                                    ? MediaQuery.of(context).size.height * 0.35
                                    : MediaQuery.of(context).size.width * 0.35,
                                cameraCallBack: takeImage,
                                imageCallBack: getImage,
                                lsImage: base64),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              margin: const EdgeInsets.only(bottom: 30, top: 20),
              width: MediaQuery.of(context).size.width * 0.4,
              height: 50,
              child: button(
                  text: 'POSTING',
                  textColor: Colors.white,
                  fontSize: 18,
                  color: kPrimaryColor,
                  btnCallback: () {
                    saveNews();
                  }),
            ),
          ],
        ),
      ),
    );
  }
}
